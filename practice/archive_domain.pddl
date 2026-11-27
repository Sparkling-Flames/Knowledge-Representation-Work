(define (domain archive)
  (:requirements :strips)
  (:predicates (at ?room) (link ?from ?to) (film-at ?room)
               (switch-at ?room) (powered) (sealed) (power-cut)
               (controller ?unit) (station ?room) (unlocked ?room))

  ; The security controller releases a station interlock when the robot docks.
  (:action release
    :parameters (?unit ?room)
    :precondition (and (controller ?unit) (station ?room) (at ?room))
    :effect (unlocked ?room))

  (:action move
    :parameters (?from ?to)
    :precondition (and (at ?from) (link ?from ?to))
    :effect (and (not (at ?from)) (at ?to)))

  (:action seal
    :parameters (?room)
    :precondition (and (at ?room) (film-at ?room) (unlocked ?room))
    :effect (and (sealed) (not (film-at ?room))))

  (:action cut-power
    :parameters (?room)
    :precondition (and (at ?room) (switch-at ?room) (powered) (unlocked ?room))
    :effect (and (power-cut) (not (powered)))))
