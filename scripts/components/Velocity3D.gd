class_name Velocity3D extends Node

@onready var target : Node3D = get_parent()

# Relative to the object's transform
@export var velocity : Vector3 = Vector3.FORWARD
@export var acceleration : Vector3 = Vector3.ZERO

func _process(delta):
    target.position += target.basis.get_rotation_quaternion() * velocity * delta
    velocity += acceleration * delta

func _get_configuration_warnings():
    if target == null:
        return ["A target needs to be selected"]
    return []
