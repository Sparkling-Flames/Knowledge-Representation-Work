(define (domain treasure-ruins)
  (:requirements :strips)
  (:predicates (at ?room) (link ?from ?to) (treasure-at ?room)
               (thief-has) (target-at ?room) (exit-at ?room)
               (escaped) (captured))

  (:action move
    :parameters (?from ?to)
    :precondition (and (at ?from) (link ?from ?to))
    :effect (and (not (at ?from)) (at ?to)))

  (:action steal
    :parameters (?room)
    :precondition (and (at ?room) (treasure-at ?room))
    :effect (and (not (treasure-at ?room)) (thief-has)))

  (:action escape
    :parameters (?room)
    :precondition (and (at ?room) (thief-has) (exit-at ?room))
    :effect (escaped))

  (:action capture
    :parameters (?room)
    :precondition (and (at ?room) (target-at ?room))
    :effect (captured)))
