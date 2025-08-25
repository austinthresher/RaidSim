class_name Tween3Position3D extends Tween3

@export var first_target_position : Vector3 = Vector3.ONE
@export var second_target_position : Vector3 = Vector3.ONE
@export var third_target_position : Vector3 = Vector3.ONE

func _ready():
    setup_tweens(
            "position",
            first_target_position,
            second_target_position,
            third_target_position
        )
