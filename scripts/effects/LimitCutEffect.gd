extends Node3D
class_name LimitCutEffect
@export var number : int = 1

const nums = [
	preload("res://scenes/effects/limitcut/Limit1.tscn"),
	preload("res://scenes/effects/limitcut/Limit2.tscn"),
	preload("res://scenes/effects/limitcut/Limit3.tscn"),
	preload("res://scenes/effects/limitcut/Limit4.tscn"),
	preload("res://scenes/effects/limitcut/Limit5.tscn"),
	preload("res://scenes/effects/limitcut/Limit6.tscn"),
	preload("res://scenes/effects/limitcut/Limit7.tscn"),
	preload("res://scenes/effects/limitcut/Limit8.tscn")]

func _ready():
	$DotHolder.add_child(nums[number-1].instantiate())

func _process(delta):
	pass
