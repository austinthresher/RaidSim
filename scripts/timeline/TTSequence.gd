class_name TTSequence extends TimelineTree

## Delay time, in seconds, after each step of the sequence
@export var delay_between_steps : float = 0.0
@export var random_order : bool = false

var _child_queue : Array[Node]
var _delay_timer : float = 0.0

func when_started():
    _child_queue = get_children().duplicate()
    if random_order:
        _child_queue.shuffle()
    for c in _child_queue:
        c.reset()

func when_running(delta : float):
    if _child_queue.is_empty():
        finish()
        return
    if _delay_timer > 0:
        _delay_timer -= delta
        return
    var active = _child_queue.front()
    if active.state == State.IDLE:
        active.start()
    if active.state == State.FINISHED:
        active.force_finished()
        _delay_timer = delay_between_steps
        _child_queue.pop_front()
        when_running(0)

