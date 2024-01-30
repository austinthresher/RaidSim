class_name TTParallel extends TimelineTree

func when_running(_delta : float):
    var still_going : int = 0
    for c in get_children():
        match c.state:
            State.IDLE:
                c.start()
                still_going += 1
            State.RUNNING:
                still_going += 1
            State.FINISHED:
                continue
    if still_going == 0:
        finish()
