class_name TTParallel extends TTNode

var _waiting_on : int

func error_check() -> void:
    assert_some_children()

func initialize() -> void:
    var cs := children()
    _waiting_on = cs.size()
    for c in cs:
        c.done.connect(_on_done, CONNECT_ONE_SHOT)
        c.do_initialize()

func tick(dt : float) -> void:
    for c in children():
        if c.state == State.RUNNING:
            c.do_tick(dt)

func _on_done(_elapsed : float):
    _waiting_on -= 1
    if _waiting_on <= 0:
        finish()

