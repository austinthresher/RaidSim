class_name TimelineTree extends Node

enum State { IDLE, RUNNING, FINISHED }
var _state : State = State.IDLE
var state : State:
    get: return _state

func _ready():
    for c in get_children():
        c.set_process(false)

func _process(delta):
    match state:
        State.IDLE:
            _state = State.RUNNING
            started()
        State.RUNNING:
            running(delta)
        State.FINISHED:
            finished()
            set_process(false)

## To be called when the node has completed.
## Not to be confused with finished(), which is meant to be overriden.
## This is separate so that multiple calls to finish() still only call
## finished() once.
func finish():
    _state = State.FINISHED

## Just for clarity
func start():
    set_process(true)

func restart():
    _state = State.IDLE
    start()

func started():
    pass

func running(_delta : float):
    pass

func finished():
    pass
