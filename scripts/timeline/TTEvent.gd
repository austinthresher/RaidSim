class_name TTEvent extends TimelineTree

@export var event_name : String

func when_started():
    Events.notify(event_name)
    finish()
