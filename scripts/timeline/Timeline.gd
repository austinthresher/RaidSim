class_name Timeline extends Node

## Initializes and ticks all TTNode children

## When true, calls tick() during _physics_process() instead of _process()
@export var physics_process_tick : bool = false

func _ready():
    for c in get_children():
        if c is TTNode and c.state == TTNode.State.IDLE:
            c.do_initialize()

func _update(delta : float):
    for c in get_children():
        if c is TTNode and c.state == TTNode.State.RUNNING:
            c.tick(delta)

func _process(delta : float):
    if not physics_process_tick:
        _update(delta)

func _physics_process(delta : float):
    if physics_process_tick:
        _update(delta)
