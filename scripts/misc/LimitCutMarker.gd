class_name LimitCutMarker extends Node3D
@export var number : int = 1

const nums = [
    preload("res://scenes/markers/limitcut/Limit1.tscn"),
    preload("res://scenes/markers/limitcut/Limit2.tscn"),
    preload("res://scenes/markers/limitcut/Limit3.tscn"),
    preload("res://scenes/markers/limitcut/Limit4.tscn"),
    preload("res://scenes/markers/limitcut/Limit5.tscn"),
    preload("res://scenes/markers/limitcut/Limit6.tscn"),
    preload("res://scenes/markers/limitcut/Limit7.tscn"),
    preload("res://scenes/markers/limitcut/Limit8.tscn")]

func _ready():
    $DotHolder.add_child(nums[number-1].instantiate())
