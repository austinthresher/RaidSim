class_name TTEvent extends TTNode

@export var event_name : String

func error_check() -> void:
    assert_no_children()

func tick(_dt : float) -> void:
    Events.notify(event_name)
    finish()
