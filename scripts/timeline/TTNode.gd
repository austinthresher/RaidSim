class_name TTNode extends Node

signal started()
signal done(consumed_time : float)

enum State { IDLE, RUNNING, FINISHED }

var _state : State = State.IDLE
var state : State:
    get: return _state

var _consumed_time : float = 0.0
var _finish_ok : bool = false

# Generally you won't override the do_X functions. Override the plain ones,
# they'll be called by the do_X functions with the correct setup / etc.

func do_initialize() -> void:
    assert(state == State.IDLE, "do_initialized() called while not idle")
    initialize()
    state = State.RUNNING
    started.emit()

func do_tick(dt : float) -> void:
    assert(state == State.RUNNING, "do_tick() called while not running")
    _finish_ok = true
    tick(dt)
    _finish_ok = false
    if state == State.FINISHED:
        do_finished()

# Redundant right now, but may need to insert stuff here later
func do_finished() -> void:
    finished()
    done.emit(_consumed_time)
    _consumed_time = 0.0
    state = State.IDLE

func finish(elapsed_time : float = 0.0) -> void:
    assert(_finish_ok, "finish() called outside tick()")
    assert(state == State.RUNNING, "finished() called while not running")
    _consumed_time = elapsed_time
    _state = State.FINISHED
    pass

## Returns all children that are TTNodes.
func children() -> Array[TTNode]:
    return get_children().filter(func(x): return x is TTNode)

# Easier error handling for derived types. Child here only refers to TTNodes
func assert_no_children() -> void:
    assert(children().is_empty(), name + " cannot have TTNodes as children")

func assert_one_child() -> void:
    assert(children().size() == 1, name + " must have exactly one TTNode as a child")

func assert_some_children() -> void:
    assert(not children().is_empty(), name + " must have at least one TTNode as a child")

# Override these to give subclasses their desired behavior
func initialize() -> void:
    pass

func tick(_dt : float) -> void:
    pass

func finished() -> void:
    pass
