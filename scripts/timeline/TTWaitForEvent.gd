class_name TTWaitForEvent extends TTNode

@export var event_name : String

var _event_happened : bool = false

func error_check() -> void:
    assert_no_children()

func _ready():
    Events.event_signal.connect(_on_event)

func _on_event(ev_name : String, _data : Dictionary):
    if ev_name == event_name:
        _event_happened = true

func tick(_dt : float) -> void:
    if _event_happened:
        finish()

func finished() -> void:
    _event_happened = false
