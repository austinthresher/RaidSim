class_name TTRandomChoice extends TimelineTree

var _choice : Node
func when_started():
    _choice = get_children().pick_random()

func when_running(delta : float):
    match _choice.state:
        State.IDLE:
            _choice.start()
        State.RUNNING:
            _choice.when_running(delta)
        State.FINISHED:
            finish()
