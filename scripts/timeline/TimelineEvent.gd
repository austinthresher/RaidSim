class_name TimelineEvent extends Node

signal event(event_name : String)

## The amount of time, in seconds, to wait to trigger [code]event[/code] once
## active.
@export var pre_delay : float = 0

## Argument to the [code]event[/code] signal emitted when
## [member TimelineEvent.pre_delay] has elapsed.
@export var event_name : String = ""

@onready var remaining : float = pre_delay
var _finished : bool = false
var finished : bool:
    get: return _finished

func _ready():
    set_process(false)

func _process(delta):
    if not finished:
        remaining -= delta
        if remaining <= 0:
            if event_name.is_empty():
                push_warning(name, " has empty event_name")
            if event.get_connections().is_empty():
                push_warning(name, " has no signal connections")
            event.emit(event_name)
            _finished = true
            set_process(false)

