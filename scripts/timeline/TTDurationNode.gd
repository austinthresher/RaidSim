class_name TTDurationNode extends TTNode

@export var duration : float = 0.0

var _remaining : float = 0.0
var remaining : float:
    get:
        return _remaining

var progress : float:
    get:
        return 1.0 - _remaining / duration

# So child classes don't need to call super() in initialize()
func do_initialize() -> void:
    _remaining = duration
    super()

## Advance time and automatically finishes when duration expires
func advance(dt : float) -> void:
    if _remaining <= dt:
        finish(_remaining)
        _remaining = 0.0
    else:
        _remaining -= dt
