:- module(treasure_planner, [solve/4]).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).

% Goal is a validated PDDL predicate name. Facts contain only engine atoms.
solve(Rooms, Facts, Goal, Plan) :-
    source_file(treasure_planner:solve(_, _, _, _), Source),
    file_directory_name(Source, Here),
    directory_file_path(Here, 'treasure-domain.pddl', Domain),
    planner_executable(Here, Executable),
    tmp_file_stream(text, Problem, Stream),
    atom_concat(Problem, '.soln', Solution),
    setup_call_cleanup(true,
        ( setup_call_cleanup(true, write_problem(Stream, Rooms, Facts, Goal), close(Stream)),
          run(Executable, Domain, Problem, Solution, Plan) ),
        ( delete_file(Problem),
          ( exists_file(Solution) -> delete_file(Solution) ; true ) )).

planner_executable(Here, Executable) :-
    ( getenv('PYPERPLAN_EXE', Value), Value \== '' -> Executable = Value
    ; ( current_prolog_flag(windows, true) -> Bin = 'Scripts/pyperplan.exe'
      ; Bin = 'bin/pyperplan' ),
      directory_file_path(Here, '../../.venv', Venv),
      directory_file_path(Venv, Bin, Local),
      ( exists_file(Local) -> Executable = Local ; Executable = path(pyperplan) ) ).

write_problem(Stream, Rooms, Facts, Goal) :-
    format(Stream, '(define (problem treasure-round) (:domain treasure-ruins)~n(:objects', []),
    forall(member(Room, Rooms), format(Stream, ' ~w', [Room])),
    format(Stream, ')~n(:init~n', []),
    forall(member(Fact, Facts), write_fact(Stream, Fact)),
    format(Stream, ')~n(:goal (~w)))~n', [Goal]).

write_fact(Stream, Fact) :-
    Fact =.. [Name|Arguments],
    format(Stream, '(~w', [Name]),
    forall(member(Argument, Arguments), format(Stream, ' ~w', [Argument])),
    format(Stream, ')~n', []).

run(Executable, Domain, Problem, Solution, Plan) :-
    setup_call_cleanup(
        process_create(Executable, [Domain, Problem],
                       [stdout(null), stderr(pipe(Errors)), process(Pid)]),
        read_string(Errors, _, Diagnosis),
        ( close(Errors), process_wait(Pid, Status) )),
    ( Status \== exit(0) -> throw(error(pyperplan_failed(Status, Diagnosis), _))
    ; exists_file(Solution) -> read_solution(Solution, Plan)
    ; Plan = unreachable ).

read_solution(Solution, Plan) :-
    read_file_to_string(Solution, Content, [encoding(utf8)]),
    split_string(Content, "\n", "\r\t ", Lines),
    exclude(=(""), Lines, Actions),
    maplist(read_action, Actions, Plan).

read_action(Line, Term) :-
    ( sub_string(Line, 0, 1, _, "("), sub_string(Line, _, 1, 0, ")"),
      sub_string(Line, 1, _, 1, Body),
      split_string(Body, " \t", " \t", Parts), Parts = [_|_] ->
        maplist(atom_string, Atoms, Parts), Term =.. Atoms
    ; throw(error(invalid_plan_line(Line), _)) ).
