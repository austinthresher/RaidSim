extends Area3D
class_name EffectZone

@export var effects : Array[Effect] = []

func apply(c : Node3D):
	if not is_instance_valid(c):
		return
	for e in effects:
		e.apply(c, get_parent())
