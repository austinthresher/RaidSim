class_name TTRepeat extends TimelineTree

@export var repetitions : int = 1
var _repeat_count : int

func when_started():
    assert_one_child()
    _repeat_count = 0

func when_running(_delta : float):
    var c = get_children()[0]
    match c.state:
        State.IDLE:
            c.start()
        State.RUNNING:
            pass
        State.FINISHED:
            _repeat_count += 1
            if _repeat_count >= repetitions:
                finish()
            else:
                c.start()
