extends Node

var show_snapshots : bool = false
var mouse_sensitivity = 0.0025
var stick_sensitivity = 0.075

var show_gamepad_hints : bool = false

func _input(event: InputEvent):
    if event is InputEventKey:
        show_gamepad_hints = false
    elif event is InputEventJoypadButton:
        show_gamepad_hints = true
    elif event is InputEventJoypadMotion and abs(event.axis_value) > 0.5:
        show_gamepad_hints = true
