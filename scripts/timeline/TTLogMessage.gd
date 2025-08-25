class_name TTLogMessage extends TTNode

@export var message : String

func error_check() -> void:
    assert_no_children()

func tick(_dt : float) -> void:
    Events.log(message)
    finish()
