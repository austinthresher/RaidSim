class_name TTLogMessage extends TimelineTree

@export var message : String

func when_started():
    assert_no_children()
    Events.log(message)
    finish()
