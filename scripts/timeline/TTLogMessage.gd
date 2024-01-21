class_name TTLogMessage extends TimelineTree

@export var message : String

func started():
    Events.log(message)
    finish()
