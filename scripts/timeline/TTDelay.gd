class_name TTDelay extends TimelineTree

@export var duration : float
var _remaining : float = 0

func started():
    _remaining = duration

func running(delta : float):
    if _remaining > 0:
        _remaining -= delta
    else:
        finish()
