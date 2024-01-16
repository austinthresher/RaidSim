class_name TimelineRoot extends Node

func _ready():
    call_deferred("start_timeline")

func start_timeline():
    for c in get_children():
        c.set_process(true)
