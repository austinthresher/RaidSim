class_name TTRepeat extends TimelineTree

@export var repetitions : int = 1
var _repeat_count : int

func when_started():
    assert(get_child_count() == 1, "TTRepeat can only have one child node")
    _repeat_count = 0

func when_running(delta : float):
    var c = get_children()[0]
    match c.state:
        State.IDLE:
            c.start()
        State.RUNNING:
            c.when_running(delta)
        State.FINISHED:
            _repeat_count += 1
            if _repeat_count >= repetitions:
                finish()
            else:
                c.restart()

