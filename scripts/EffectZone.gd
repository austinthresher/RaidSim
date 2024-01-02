extends Node3D
@export var effects : Array[String] = []

# Overridden by subclassses
func in_zone(other : Node3D):
	return false

#func apply_effect()

func _ready():
	in_zone(self)
