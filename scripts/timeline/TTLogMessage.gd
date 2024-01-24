class_name TTLogMessage extends TimelineTree

@export var message : String

func when_started():
    Events.log(message)
    finish()
