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
            when_started()
        State.RUNNING:
            when_running(delta)
        State.FINISHED:
            when_finished()
            set_process(false)

## To be called by child classes when the node has completed.
func finish():
    _state = State.FINISHED

## Just for clarity
func start():
    set_process(true)

func restart():
    _state = State.IDLE
    start()

func when_started():
    pass

func when_running(_delta : float):
    pass

func when_finished():
    pass
