## Timer that counts frames (physics_process() or process()) instead of seconds.
## Follows the same API as [Timer] where it makes sense to do so.
class_name FrameTimer extends Node

signal timeout()

@export var process_callback := Timer.TIMER_PROCESS_PHYSICS
func set_timer_process_callback(value) -> void: process_callback = value
func get_timer_process_callback(): return process_callback

## In ticks (process or physics_process calls) instead of seconds.
## NOT affected by [member Engine.time_scale]
@export var wait_time := 1
func set_wait_time(value : int) -> void: wait_time = value
func get_wait_time() -> int: return wait_time

@export var one_shot := false
func set_one_shot(value : bool) -> void: one_shot = value
func is_one_shot() -> bool: return one_shot

@export var autostart := false
func set_autostart(value : bool) -> void: autostart = value
func has_autostart() -> bool: return autostart

var paused := false
func set_paused(value : bool) -> void: paused = value
func is_paused() -> bool: return paused

var _stopped := true
func is_stopped() -> bool:
    return _stopped

var _remaining : int
var time_left : int: get=get_time_left
func get_time_left() -> int:
    return _remaining

func _tick():
    if paused or _stopped:
        return
    _remaining -= 1
    if _remaining <= 0:
        timeout.emit()
        if one_shot:
            stop()
        else:
            start()

func start(frame_count : int = -1):
    if frame_count > 0:
        wait_time = frame_count
    _remaining = wait_time
    _stopped = false

func stop() -> void:
    _stopped = true

func _enter_tree():
    if autostart:
        start()
    autostart = false

func _process(_dt : float):
    if process_callback == Timer.TIMER_PROCESS_IDLE:
        _tick()

func _physics_process(_dt : float):
    if process_callback == Timer.TIMER_PROCESS_PHYSICS:
        _tick()
