class_name TTDelay extends TimelineTree

@export var duration : float
var _remaining : float = 0

func when_started():
    assert_no_children()
    _remaining = duration

func when_running(delta : float):
    if _remaining > 0:
        _remaining -= delta
    else:
        finish()
