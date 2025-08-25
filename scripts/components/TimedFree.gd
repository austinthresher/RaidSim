class_name TimedFree
extends Node


@export var duration : float = 1.0
@onready var target : Node = get_parent()
@onready var timer : SceneTreeTimer = get_tree().create_timer(duration)

var time_left : float:
    get:
        return timer.time_left

func _ready():
    await timer.timeout
    if is_instance_valid(target) and target.is_inside_tree():
        target.queue_free()

func _get_configuration_warnings():
    if target == null:
        return ["A target needs to be selected"]
    return []
