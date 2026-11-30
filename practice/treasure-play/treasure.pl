:- encoding(utf8).
:- use_module(treasure_planner).
:- use_module(trace_log).
:- use_module(library(random)).
:- dynamic game/1, trace_stream/1.

room(main, '正门', 13, 18).
room(hall, '大厅', 13, 41).
room(vault, '藏宝室', 38, 41).
room(stairs, '楼梯', 62, 41).
room(side, '侧门', 62, 18).
room(tunnel, '地道', 38, 64).
room(store, '储藏室', 62, 64).
room(gallery, '回廊', 38, 18).
room(sanctum, '祭坛', 13, 64).
room(archive, '档案室', 87, 18).
room(armory, '兵器库', 87, 41).
room(cistern, '蓄水室', 87, 64).
room(crypt, '墓室', 13, 87).
room(well, '回音井', 38, 87).
room(mechanism, '机关室', 62, 87).
room(shaft, '竖井', 87, 87).

path_between(main, hall).
path_between(hall, vault).
path_between(vault, stairs).
path_between(stairs, side).
path_between(vault, tunnel).
path_between(tunnel, store).
path_between(hall, gallery).
path_between(gallery, sanctum).
path_between(stairs, armory).
path_between(armory, archive).
path_between(store, cistern).
path_between(sanctum, crypt).
path_between(crypt, well).
path_between(tunnel, well).
path_between(well, mechanism).
path_between(mechanism, shaft).
path_between(shaft, cistern).

one_way(gallery, stairs).
one_way(tunnel, stairs).
one_way(hall, tunnel).
one_way(cistern, armory).
one_way(store, mechanism).
one_way(mechanism, armory).

connected(A, B) :- path_between(A, B) ; path_between(B, A) ; one_way(A, B).
exit_room(main).
exit_room(side).

start :- start(1, fixed).
start(Count) :- start(Count, standard).
start(Count, Mode) :-
    ( integer(Count), between(1, 4, Count), memberchk(Mode, [standard, fixed, random]) ->
        catch(begin_game(Count, Mode), Error, show_error(Error))
    ; writeln('用 start. 或 start(玩家人数). 开局，人数为 1 到 4。') ).

begin_game(Count, Mode) :-
    numlist(1, Count, Ids),
    findall(Id-hall, member(Id, Ids), Players),
    ( Mode == fixed -> Thief = store
    ; random_member(Thief, [armory, cistern, shaft]) ),
    ( Mode == random -> random_member(Exit, [main, side]) ; Exit = main ),
    Initial = state{turn:0, active:1, count:Count, players:Players,
                    thief:Thief, treasure:ground(vault), result:playing,
                    gate_ready:false, deadline:0, exit:Exit, goal:escape(Exit), plan:[]},
    compute_plan(Initial, Initial.goal, State0),
    reset_trace,
    save_game(State0),
    help,
    emit(State0, start, '开局', '已调用 Pyperplan 生成开局计划。'),
    look.

help :-
    writeln('目标：先拿宝藏，持宝者到正门或侧门即可获胜。'),
    writeln('小偷先抢宝；玩家先拿到时，小偷转为追捕持宝者。'),
    writeln('start. 固定储藏室开局；start(1, standard). 随机出生。望风者在小偷撤离口接应，得宝后为其开门。'),
    writeln('拿宝后，接下来六轮内必须到达出口；交宝不重置时限。'),
    writeln('队员依次行动，全部队员行动完一次后，对手共执行一个计划动作。'),
    writeln('go(房间). 移动｜take. 拿宝｜pass(玩家编号). 交给同室队友｜wait. 等待'),
    writeln('look. 地图与状态｜help. 命令｜start. 单人｜start(2). 多人｜halt. 退出').

look :-
    ( game(S) ->
        format('第 ~d 回合 | 玩家位置 ~w | 小偷 ~w | 宝藏 ~w | 结果 ~w~n',
               [S.turn, S.players, S.thief, S.treasure, S.result]),
        ( S.result == playing ->
            memberchk(S.active-Here, S.players), findall(To, connected(Here, To), Exits),
            format('轮到玩家 ~d（~w），相邻房间：~w。小偷撤离口：~w。~n',
                   [S.active, Here, Exits, S.exit])
        ; S.result == won -> writeln('成功带宝撤离，玩家获胜！')
        ; S.goal == sealed -> writeln('出口已封闭，全队未能撤离。')
        ; writeln('小偷得手，玩家失败。') ),
        ( S.deadline > 0, S.result == playing -> remaining_rounds(S, Left), format('距封门还剩 ~d 轮。~n', [Left]) ; true ),
        findall(Label,
                ( room(Id, Name, _, _), format(string(Label), '~w ~w', [Id, Name]) ),
                Rooms),
        atomics_to_string(Rooms, ' | ', MapKey), writeln(MapKey)
    ; writeln('先输入 start. 开局。') ).

go(To) :- play(go(To)).
take :- play(take).
pass(Id) :- play(pass(Id)).
wait :- play(wait).

play(Action) :-
    ( game(S), S.result == playing ->
        catch(play_round(Action, S), Error, show_error(Error))
    ; writeln('请用 start. 或 start(人数). 开始新一局。') ).

play_round(Action, S) :-
    ( apply_player(Action, S, Changed) ->
        Turn is S.turn + 1,
        player_outcome(Changed.put(turn, Turn), PlayerState),
        ( PlayerState.result == playing ->
            ( S.active =:= S.count -> thief_turn(PlayerState, Events, AfterThief)
            ; Events = [], AfterThief = PlayerState ),
            ( AfterThief.result == playing ->
                Next is S.active mod S.count + 1, Final = AfterThief.put(active, Next)
            ; Final = AfterThief )
        ; Events = [], Final = PlayerState ),
        save_game(Final),
        format(string(Label), '玩家 ~d：~w', [S.active, Action]),
        emit(PlayerState, player, Label, ''),
        forall(member(event(Snapshot, Phase, Text, Reason), Events), emit(Snapshot, Phase, Text, Reason)),
        look
    ; writeln('该动作当前无法执行。回合未推进。') ).

apply_player(go(To), S, Updated) :-
    atom(To),
    memberchk(S.active-Here, S.players), connected(Here, To),
    selectchk(S.active-Here, S.players, S.active-To, Players),
    Updated = S.put(players, Players).
apply_player(take, S, Updated) :-
    S.treasure = ground(Here), memberchk(S.active-Here, S.players),
    Deadline is (S.turn // S.count + 1 + 6) * S.count,
    Updated = S.put(_{treasure:player(S.active), deadline:Deadline}).
apply_player(pass(Id), S, S.put(treasure, player(Id))) :-
    integer(Id), Id =\= S.active, S.treasure = player(S.active),
    memberchk(S.active-Here, S.players), memberchk(Id-Here, S.players).
apply_player(wait, S, S).

remaining_rounds(S, Left) :-
    Left is min(6, max(0, (S.deadline - S.turn + S.count - 1) // S.count)).

player_outcome(S, Updated) :-
    ( S.treasure = player(Id), memberchk(Id-Here, S.players), exit_room(Here) ->
        Updated = S.put(_{result:won, goal:ended, plan:[]})
    ; S.deadline > 0, S.turn >= S.deadline ->
        Updated = S.put(_{result:lost, goal:sealed, plan:[]})
    ; Updated = S ).

thief_turn(S, Events, Final) :-
    current_goal(S, Goal),
    ( S.goal == Goal, S.plan = [Action|Rest], apply_thief(Action, S, Changed) ->
        action_event(Action, Changed, Rest, Events, Final)
    ; replan_reason(S, Goal, Reason), compute_plan(S, Goal, Planned),
      Events = [event(Planned, plan, '重新规划', Reason)|Steps],
      ( Planned.plan = [Next|Tail], apply_thief(Next, Planned, Changed) ->
            action_event(Next, Changed, Tail, Steps, Final)
      ; Planned.plan == unreachable ->
            Final = Planned, Steps = [event(Final, thief, '小偷等待', '当前局面无解。')]
      ; throw(error(invalid_new_plan(Planned.plan), _)) ) ).

current_goal(S, chase(Id, Room)) :-
    S.treasure = player(Id), !, memberchk(Id-Room, S.players).
current_goal(S, escape(S.exit)).

replan_reason(S, Goal, Reason) :-
    ( S.goal == Goal -> Reason = '旧计划无解、为空或下一步已经失效。'
    ; S.goal = escape(_) -> Reason = '宝藏被拿走了，小偷转身追人。'
    ; Reason = '小偷重新锁定了持宝人的位置。' ).

compute_plan(S, Goal, S.put(_{goal:Goal, plan:Plan})) :-
    findall(Room, room(Room, _, _, _), Rooms),
    findall(Fact, planning_fact(S, Goal, Fact), Facts),
    goal_predicate(Goal, Predicate),
    solve(Rooms, Facts, Predicate, Plan).

goal_predicate(escape(_), escaped).
goal_predicate(chase(_, _), captured).
planning_fact(S, _, at(S.thief)).
planning_fact(S, _, 'lookout-at'(S.exit)).
planning_fact(S, _, 'gate-ready'(S.exit)) :- S.gate_ready == true.
planning_fact(S, _, 'exit-at'(S.exit)).
planning_fact(_, _, link(From, To)) :- connected(From, To).
planning_fact(S, _, 'treasure-at'(Room)) :- S.treasure = ground(Room).
planning_fact(S, _, 'thief-has') :- S.treasure == thief.
planning_fact(_, chase(_, Room), 'target-at'(Room)).

apply_thief(move(From, To), S, S.put(thief, To)) :-
    From == S.thief, connected(From, To).
apply_thief(steal(Room), S, S.put(treasure, thief)) :-
    Room == S.thief, S.treasure == ground(Room).
apply_thief(unlock(Room), S, S.put(gate_ready,true)) :-
    Room == S.exit, S.treasure == thief, S.gate_ready == false.
apply_thief(escape(Room), S, S.put(result, lost)) :-
    Room == S.thief, Room == S.exit, S.treasure == thief, S.gate_ready == true.
apply_thief(capture(Room), S, S.put(result, lost)) :-
    Room == S.thief, S.treasure = player(Id), memberchk(Id-Room, S.players).

action_event(Action, Changed, Rest, [event(Final, thief, Text, '')], Final) :-
    Final = Changed.put(plan, Rest),
    ( Action = unlock(Room) -> format(string(Text), '望风者在 ~w 为小偷解锁撤离门', [Room])
    ; format(string(Text), '小偷：~w', [Action]) ).

save_game(State) :- transaction((retractall(game(_)), assertz(game(State)))).
show_error(Error) :- print_message(error, Error), writeln('本次操作未完成，请检查上面的错误。').

reset_trace :-
    ( retract(trace_stream(Old)) -> close_trace(Old) ; true ),
    source_file(reset_trace, Source), file_directory_name(Source, Here),
    directory_file_path(Here, 'trace.ndjson', Path),
    findall(_{id:Id, name:Name, x:X, y:Y}, room(Id, Name, X, Y), Rooms),
    findall([A,B], path_between(A, B), Links),
    findall([From,To], one_way(From, To), OneWay),
    open_trace(Path, _{rooms:Rooms, links:Links, oneWay:OneWay}, Stream),
    assertz(trace_stream(Stream)).

emit(S, Phase, Text, Reason) :-
    format('~w~n', [Text]),
    ( Reason == '' -> true ; format('  ~w~n', [Reason]) ),
    findall(_{id:Id, room:Room}, member(Id-Room, S.players), Players),
    ( S.treasure = player(Carrier) -> Focus = Carrier ; Focus = S.active ),
    memberchk(Focus-Position, S.players),
    treasure_display(S.treasure, Location, Bag),
    goal_display(S.goal, Goal),
    ( S.plan == unreachable -> Plan = [] ; maplist(term_string, S.plan, Plan) ),
    trace_stream(Stream),
    ( S.treasure = player(Holder) -> CarrierId = Holder ; CarrierId = null ),
    ( S.deadline > 0 -> remaining_rounds(S, Left) ; Left = null ),
    record_snapshot(Stream, _{turn:S.turn, phase:Phase, action:Text,
        lookout:S.exit, gateReady:S.gate_ready, roundsLeft:Left, player:Position, thief:S.thief, treasure:Location, inventory:Bag,
        players:Players, active:S.active, carrier:CarrierId, result:S.result,
        goal:Goal, plan:Plan, reason:Reason}).

treasure_display(player(_), player, ['宝藏']).
treasure_display(ground(Room), Room, []).
treasure_display(thief, thief, []).
goal_display(ended, '追捕结束').
goal_display(sealed, '出口已封闭').
goal_display(escape(Room), Goal) :- format(string(Goal), '抢宝后经 ~w 撤离', [Room]).
goal_display(chase(Id, Room), Goal) :- format(string(Goal), '追捕玩家 ~d（~w）', [Id, Room]).
