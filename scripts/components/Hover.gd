class_name Hover extends Node3D

@export var amount: float = 0.25
@export var speed: float = 2.0
@onready var y = position.y

var t := randf() * PI * 2
func _process(dt: float):
    t += dt
    position.y = y + sin(t*2) * 0.25
