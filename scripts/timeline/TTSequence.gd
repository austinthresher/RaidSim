class_name TTSequence extends TTNode

var _child_queue : Array[TTNode]
var _remaining_dt : float = 0.0
var _current_dt : float = 0.0
# Assumes children will not be added or removed at runtime

func error_check() -> void:
    assert_some_children()

func initialize() -> void:
    _child_queue = children()
    for c in _child_queue:
        c.done.connect(_child_finished, CONNECT_ONE_SHOT)

func tick(dt : float) -> void:
    assert(_child_queue, name + " shouldn't have an empty queue")
    var active : TTNode = _child_queue.front() as TTNode
    if active.state == State.IDLE:
        active.do_initialize()
    assert(active.state == State.RUNNING, name + " not sure how state != RUNNING")
    _current_dt = dt
    _remaining_dt = dt
    active.do_tick(dt)

# This should only get called by the active.tick() immediately above this line
func _child_finished(elapsed : float):
    _child_queue.pop_front()
    _remaining_dt -= elapsed
    if _child_queue:
        var active : TTNode = _child_queue.front() as TTNode
        active.do_initialize()
        active.do_tick(_remaining_dt)
    else:
        finish(_current_dt)
