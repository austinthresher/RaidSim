class_name Tween3Rotation3D extends Tween3

@export var first_target_rotation_degrees : Vector3 = Vector3.ZERO
@export var second_target_rotation_degrees : Vector3 = Vector3.ZERO
@export var third_target_rotation_degrees : Vector3 = Vector3.ZERO

func _ready():
    setup_tweens(
            "rotation_degrees",
            first_target_rotation_degrees,
            second_target_rotation_degrees,
            third_target_rotation_degrees
        )

