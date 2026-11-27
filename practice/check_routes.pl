:- ensure_loaded(archive).
:- begin_tests(archive).

test(planned_terminal_actions) :-
    start, route(Default), assertion(last(Default, seal(r6))),
    right, film, route(Replanned), assertion(last(Replanned, 'cut-power'(r1))),
    robot(Here), plan_trip(Here, sealed, Impossible), assertion(Impossible == unreachable).

test(controller_interlock) :-
    start, route(Plan), assertion(append(_, [release(console,r6),seal(r6)], Plan)),
    assertion(\+ execute_step(6, sealed, [seal(r6)])),
    left, left, right, assertion(unlocked(6)), assertion(result(playing)),
    right, assertion(result(sealed)),
    start, assertion(\+ unlocked(_)),
    right, film, left, reel, assertion(unlocked(1)), assertion(result(playing)).

test(patrol_starts) :-
    start(patrol), robot(Initial), assertion(memberchk(Initial,[3,4])),
    forall(member(Position,[3,4]),
           ( open_archive(Position), reel, right, film, left, mount, left, project,
             assertion(result(won)) )).

test(win) :-
    start, reel, right, film, left, mount, left, project,
    assertion(result(won)), assertion(turn(7)).

test(power_cut) :-
    start, right, film, left, reel, mount,
    assertion(result(power_cut)), assertion(turn(5)),
    left, assertion(player(5)), assertion(turn(5)).

test(restart_and_invalid_action) :-
    start, reel, start, project, look,
    assertion(turn(0)), assertion(bag([])), assertion(robot(3)).

test(seal_then_restart) :-
    start, left, left, right, right,
    assertion(result(sealed)), assertion(turn(4)),
    start, assertion(result(playing)), assertion(robot(3)), assertion(turn(0)).

% Block the next planned step after a successful search. Then reopen it
% and verify the robot can resume without replaying the obsolete plan.
test(blocked_route) :-
    start,
    setup_call_cleanup(
        retract(user:corridor(3, 4)),
        ( reel, assertion(robot(3)), assertion(turn(1)),
          assertion(bag([reel])), assertion(route(unreachable)) ),
        assertz(user:corridor(3, 4))),
    right, assertion(robot(4)), assertion(turn(2)).

:- end_tests(archive).
