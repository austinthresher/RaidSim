class_name TTRandomChoice extends TTNode

var _choice : TTNode

func error_check() -> void:
    assert_some_children()

func initialize() -> void:
    _choice = children().pick_random()
    _choice.done.connect(_on_done, CONNECT_ONE_SHOT)
    _choice.do_initialize()

func _on_done(elapsed : float):
    finish(elapsed)

func tick(dt : float) -> void:
    _choice.do_tick(dt)
