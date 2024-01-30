class_name TimelineTree extends Node

enum State { IDLE, RUNNING, FINISHED }
var _state : State = State.IDLE
var state : State:
    get: return _state

func _ready():
    for c in get_children():
        c.set_physics_process(false)

func _physics_process(delta):
    match state:
        State.IDLE:
            _state = State.RUNNING
            Events.log_debug(name + " start")
            when_started()
        State.RUNNING:
            when_running(delta)
        State.FINISHED:
            Events.log_debug(name + " finish")
            when_finished()
            set_physics_process(false)

func force_finished():
    finish()
    _physics_process(0)

## To be called by child classes when the node has completed.
func finish():
    _state = State.FINISHED

func start():
    set_physics_process(true)
    _state = State.IDLE
    _physics_process(0)

func reset():
    _state = State.IDLE
    set_physics_process(false)

func when_started():
    pass

func when_running(_delta : float):
    pass

func when_finished():
    pass

func assert_no_children():
    assert(get_child_count() == 0, str(name) + " should not have any child nodes")

func assert_one_child():
    assert(get_child_count() == 1, str(name) + " should have exactly one child node")
