class_name TimelineSequence extends Node

var finished : bool:
    get: return _is_finished()

func _is_finished():
    for c in get_children():
        if not c.finished: return false
    return true

func _ready():
    set_process(false)

func _process(_delta):
    for c in get_children():
        if c.finished: continue
        c.set_process(true)
        break
