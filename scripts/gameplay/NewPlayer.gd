extends Node3D

const MOVE_DELTA = 0.25

@onready var model: PlayerModel = %PlayerModel

@export var move_speed: float = 6.0

var target_velocity: Vector2 = Vector2.ZERO
var velocity: Vector2 = Vector2.ZERO
var forward: Vector2 = Vector2.UP

func _physics_process(delta: float) -> void:
    target_velocity = Input.get_vector("move_left", "move_right", "move_up", "move_down")
    velocity = velocity.lerp(target_velocity, MOVE_DELTA)
    position.x += velocity.x * move_speed * delta
    position.z += velocity.y * move_speed * delta
    model.animate(forward, velocity, "normal")
