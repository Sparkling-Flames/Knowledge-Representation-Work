:- module(trace_log, [open_trace/3, record_snapshot/2, close_trace/1]).
:- use_module(library(http/json)).

% Open a new local trace and write one map record. The caller owns the stream.
open_trace(Path, Map, Stream) :-
    open(Path, write, Stream, [encoding(utf8)]),
    catch(write_record(Stream, Map.put(type, map)), Error,
          (close(Stream), throw(Error))).

% The caller supplies a snapshot of the actual engine state after an action.
record_snapshot(Stream, Snapshot) :-
    write_record(Stream, Snapshot.put(type, snapshot)).

close_trace(Stream) :- close(Stream).

write_record(Stream, Record) :-
    with_mutex(treasure_trace_log,
        ( json_write_dict(Stream, Record, [width(0)]),
          nl(Stream),
          flush_output(Stream) )).
