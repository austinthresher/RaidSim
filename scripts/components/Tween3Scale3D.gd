class_name Tween3Scale3D extends Tween3

@export var initial_scale_multiplier : Vector3 = Vector3.ONE

@export var first_target_scale : Vector3 = Vector3.ONE
@export var second_target_scale : Vector3 = Vector3.ONE
@export var third_target_scale : Vector3 = Vector3.ONE

func _ready():
    self.scale *= initial_scale_multiplier
    setup_tweens(
            "scale",
            first_target_scale,
            second_target_scale,
            third_target_scale
        )

