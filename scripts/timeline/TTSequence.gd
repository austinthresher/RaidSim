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

func when_running(delta : float):
    if _child_queue.is_empty():
        finish()
        return
    if _delay_timer > 0:
        _delay_timer -= delta
        return
    var active = _child_queue.front()
    match active.state:
        State.IDLE:
            active.start()
        State.RUNNING:
            active.when_running(delta)
        State.FINISHED:
            _child_queue.pop_front()
            _delay_timer = delay_between_steps

