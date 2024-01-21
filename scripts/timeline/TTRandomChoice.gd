class_name TTRandomChoice extends TimelineTree

var _choice : Node
func started():
    _choice = get_children().pick_random()

func running(delta : float):
    match _choice.state:
        State.IDLE:
            _choice.start()
        State.RUNNING:
            _choice.running(delta)
        State.FINISHED:
            finish()
