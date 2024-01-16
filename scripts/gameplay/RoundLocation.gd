class_name RoundLocation extends Node3D

@onready var radius : float = scale.x * 0.5

const _scale : float = 0.75

# Pick 8 locations inside this area so that bots don't stand on each other
@onready var slots : Array[Vector3] = [
    Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(0)) * radius * _scale,
    Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(45)) * radius * _scale,
    Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(90)) * radius * _scale,
    Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(135)) * radius * _scale,
    Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(180)) * radius * _scale,
    Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(225)) * radius * _scale,
    Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(270)) * radius * _scale,
    Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(315)) * radius * _scale
]

