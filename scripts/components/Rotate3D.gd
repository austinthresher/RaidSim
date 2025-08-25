class_name Rotate3D
extends Node

@onready var target : Node3D = get_parent()

@export var rotation_speed : Vector3 = Vector3(0, 1.0, 0)

func _process(delta):
    target.rotation_degrees += rotation_speed * delta
