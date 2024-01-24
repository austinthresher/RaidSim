class_name TTParallel extends TimelineTree

func when_running(_delta : float):
    var still_going : bool = false
    for c in get_children():
        match c.state:
            State.IDLE:
                c.start()
            State.RUNNING:
                still_going = true
            State.FINISHED:
                pass
        if not still_going:
            finish()
