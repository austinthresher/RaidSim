class_name TTRepeat extends TTNode

@export var repetitions : int = 1
var _repeat_count : int

func error_check() -> void:
    assert_one_child()

func initialize() -> void:
    _repeat_count = 0
    get_children()[0].done.connect(_on_done)

func _on_done(elapsed : float):
    _repeat_count += 1
    if _repeat_count >= repetitions:
        get_children()[0].done.disconnect(_on_done)
        finish(elapsed)

func tick(dt : float) -> void:
    var c := get_children()[0] as TTNode
    if c.state == State.IDLE:
        c.do_initialize()
    c.do_tick(dt)
