class_name TTSequence extends TTNode

var _child_queue : Array[TTNode]
var _current_dt : float = 0.0
# Assumes children will not be added or removed at runtime

func initialize() -> void:
    assert_some_children()
    _child_queue = children()
    for c in _child_queue:
        c.done.connect(_child_finished, CONNECT_ONE_SHOT)


func tick(dt : float) -> void:
    if _child_queue.is_empty():
        finish()
    var active : TTNode = _child_queue.front() as TTNode
    if active.state == State.IDLE:
        active.do_initialize()
    assert(active.state == State.RUNNING, "not sure how state != RUNNING")
    _current_dt = dt
    active.tick(dt)

# This should only get called by the active.tick() immediately above this line
func _child_finished(elapsed : float):
    _child_queue.pop_front()
    _current_dt -= elapsed
    if _child_queue:
        var active : TTNode = _child_queue.front() as TTNode
        active.do_initialize()
        active.tick(_current_dt)

## Delay time, in seconds, after each step of the sequence
#@export var delay_between_steps : float = 0.0
#@export var random_order : bool = false

#var _child_queue : Array[Node]
#var _delay_timer : float = 0.0
#
#func when_started():
    #_child_queue = get_children().duplicate()
    #if random_order:
        #_child_queue.shuffle()
    #for c in _child_queue:
        #c.reset()
#
#func when_running(delta : float):
    #if _child_queue.is_empty():
        #finish()
        #return
    #if _delay_timer > 0:
        #_delay_timer -= delta
        #return
    #var active = _child_queue.front()
    #if active.state == State.IDLE:
        #active.start()
    #if active.state == State.FINISHED:
        #active.force_finished()
        #_delay_timer = delay_between_steps
        #_child_queue.pop_front()
        #when_running(0)
#
