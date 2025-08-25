class_name TTDelay extends TTDurationNode

func error_check():
    assert_no_children()

func tick(dt : float):
    advance(dt)
