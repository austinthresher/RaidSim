extends Area3D
class_name EffectZone

@export var effects : Array[Dictionary] = []

func apply(c : Node3D):
	if c.has_method("zone_effect"):
		for e in effects:
			c.zone_effect(e, self)
