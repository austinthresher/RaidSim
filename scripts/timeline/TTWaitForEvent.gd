class_name TTWaitForEvent extends TimelineTree

@export var event_name : String

var _event_happened : bool = false

func _ready():
    super()
    Events.event_signal.connect(_on_event)
    assert_no_children()

func _on_event(ev_name : String, _data : Dictionary):
    if ev_name == event_name:
        _event_happened = true

func when_running(_delta : float):
    if _event_happened:
        finish()

func when_finished():
    _event_happened = false
