:- encoding(utf8).
:- use_module('../pyperplan_runner').
:- dynamic player/1, robot/1, bag/1, turn/1, result/1, route/1.
:- dynamic corridor/2.
:- dynamic unlocked/1.

% Rooms run from the control panel (1) to the film vault (6).
room(1, '总闸室').
room(2, '通道甲').
room(3, '通道乙').
room(4, '放映室').
room(5, '修复室').
room(6, '库房').

corridor(1, 2).
corridor(2, 3).
corridor(3, 4).
corridor(4, 5).
corridor(5, 6).

connected(A, B) :- corridor(A, B) ; corridor(B, A).

% Each search gets a fresh problem path, so an earlier .soln cannot be reused.
plan_trip(From, Goal, Plan) :-
    source_file(plan_trip(_, _, _), Source),
    file_directory_name(Source, Practice),
    directory_file_path(Practice, 'archive_domain.pddl', Domain),
    ( current_prolog_flag(windows, true) -> Bin = '../.venv/Scripts/pyperplan.exe'
    ; Bin = '../.venv/bin/pyperplan' ),
    directory_file_path(Practice, Bin, Planner),
    tmp_file_stream(text, Problem, Stream),
    atom_concat(Problem, '.soln', Solution),
    setup_call_cleanup(true,
        ( setup_call_cleanup(true, write_trip(Stream, From, Goal), close(Stream)),
          % With Pyperplan 2.1 and a fresh path, exit 0 without a .soln
          % means the search finished without a solution.
          catch(run_pyperplan_soln(Planner, Domain, Problem, Plan),
                error(pyperplan_failed(0), _), Plan = unreachable) ),
        ( delete_file(Problem),
          ( exists_file(Solution) -> delete_file(Solution) ; true ) )).

write_trip(S, From, Goal) :-
    format(S, '(define (problem archive-turn) (:domain archive)~n', []),
    format(S, '(:objects console r1 r2 r3 r4 r5 r6)~n(:init (at r~d) (powered) (switch-at r1)~n', [From]),
    writeln(S, '(controller console) (station r1) (station r6)'),
    forall(unlocked(R), format(S, '(unlocked r~d)~n', [R])),
    ( player_has_film -> true ; writeln(S, '(film-at r6)') ),
    forall(connected(A, B), format(S, '(link r~d r~d)~n', [A,B])),
    format(S, ') (:goal (~w)))~n', [Goal]).

start :- open_archive(3).
start(patrol) :- random_between(3, 4, Initial), open_archive(Initial).

open_archive(Initial) :-
    transaction(reset_world(Initial)),
    writeln('闭馆前，把库房的胶片带回修复室装盘，再去放映室放映。'),
    writeln('归档机正在前往库房封存胶片。你一取走胶片，它就会折返断电。'),
    writeln('归档机抵达设备后，值班中控会解除联锁；下一次机器行动即可封存或断电。'),
    help, look.

reset_world(Initial) :-
    retractall(unlocked(_)),
    retractall(player(_)), retractall(robot(_)), retractall(bag(_)),
    retractall(turn(_)), retractall(result(_)), retractall(route(_)),
    assertz(player(5)), assertz(robot(Initial)), assertz(bag([])),
    assertz(turn(0)), assertz(result(playing)),
    plan_trip(Initial, sealed, Plan), assertz(route(Plan)).

help :-
    writeln('left. / right. 左右移动    reel. 取片盘    film. 取胶片'),
    writeln('mount. 装盘    project. 放映    look. 查看    start. 重开    halt. 退出'),
    writeln('start(patrol). 开始巡逻局：归档机会从通道乙或放映室出发。'),
    writeln('总闸室 — 通道甲 — 通道乙 — 放映室 — 修复室（片盘）— 库房（胶片）').

look :-
    turn(N), player(P), robot(B), room(P, Here), room(B, There), bag(Items),
    format('第 ~d 回合结束 | 你在~w | 归档机在~w | 背包 ~w~n', [N, Here, There, Items]).

left :- play(walk(-1)).
right :- play(walk(1)).
reel :- play(take(reel, 5)).
film :- play(take(film, 6)).
mount :- play(mount).
project :- play(project).

play(Action) :-
    ( result(playing) ->
        ( transaction(one_turn(Action)) -> look
        ; writeln('现在无法执行这个动作；回合未推进。') )
    ; writeln('输入 start. 开始新游戏。') ).

one_turn(Action) :-
    player_action(Action),
    retract(turn(N)), Next is N+1, assertz(turn(Next)),
    ( result(playing) -> robot_action ; true ).

player_action(walk(Delta)) :-
    player(Here), Next is Here+Delta, connected(Here, Next),
    retract(player(Here)), assertz(player(Next)).
player_action(take(Item, Place)) :-
    player(Place), bag(Items), \+ memberchk(Item, Items), \+ memberchk(loaded, Items),
    ( Item == film ->
        retract(route(_)), assertz(route(obsolete)),
        writeln('你拿走了胶片。归档机改去总闸室断电。')
    ; true ),
    retract(bag(Items)), assertz(bag([Item|Items])).
player_action(mount) :-
    player(5), bag(Items), memberchk(film, Items), memberchk(reel, Items),
    retract(bag(Items)), assertz(bag([loaded])), writeln('胶片已装盘。').
player_action(project) :-
    player(4), bag([loaded]), finish(won, '放映机亮起，胶片成功放映。你赢了！').

player_has_film :-
    bag(Items),
    ( memberchk(film, Items) ; memberchk(loaded, Items) ).

robot_action :-
    ( player_has_film -> follow_route('power-cut') ; follow_route(sealed) ).

follow_route(Goal) :-
    robot(Here), route(Plan),
    ( execute_step(Here, Goal, Plan) -> true
    ; plan_trip(Here, Goal, Fresh),
      retract(route(_)), assertz(route(Fresh)),
      ( Fresh == unreachable -> writeln('归档机找不到通路，本回合停在原地。')
      ; execute_step(Here, Goal, Fresh) ) ).

execute_step(6, sealed, [seal(r6)]) :- unlocked(6), finish(sealed, '归档机封存了胶片。游戏结束。').
execute_step(1, 'power-cut', ['cut-power'(r1)]) :- unlocked(1), finish(power_cut, '归档机拉下总闸，放映设备断电。游戏结束。').
execute_step(Here, _, [release(console, Station)|Rest]) :-
    release_station(Here, Station), retract(route(_)), assertz(route(Rest)).
execute_step(Here, _, [move(From, To)|Rest]) :-
    atom_concat(r, Here, From),
    connected(Here, Next), atom_concat(r, Next, To),
    retract(robot(Here)), assertz(robot(Next)), retract(route(_)),
    % The console has its own action this turn, after the robot has docked.
    ( Rest = [release(console, Station)|Tail], release_station(Next, Station)
    -> assertz(route(Tail)) ; assertz(route(Rest)) ).

release_station(Here, Station) :-
    memberchk(Here, [1,6]), atom_concat(r, Here, Station),
    \+ unlocked(Here), assertz(unlocked(Here)), room(Here, Name),
    format('值班中控确认归档机到达~w，已解除设备联锁。~n', [Name]).

finish(Outcome, Message) :-
    retract(result(playing)), assertz(result(Outcome)), writeln(Message).
