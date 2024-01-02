extends "res://scripts/EffectZone.gd"

@export var inner_radius : float = 0
@export var outer_radius : float = 3
@export var arc : float = 360

func in_zone(other : Node3D):
	print("inherited!")
