class_name Tween3 extends Node3D

@export_group("First Tween")
@export var first_duration : float = 0.0
@export var first_transition_type : Tween.TransitionType = Tween.TRANS_LINEAR
@export var first_ease_type : Tween.EaseType = Tween.EASE_IN

@export_group("Second Tween")
@export var second_duration : float = 0.0
@export var second_transition_type : Tween.TransitionType = Tween.TRANS_LINEAR
@export var second_ease_type : Tween.EaseType = Tween.EASE_IN_OUT

@export_group("Third Tween")
@export var third_duration : float = 0.0
@export var third_transition_type : Tween.TransitionType = Tween.TRANS_LINEAR
@export var third_ease_type : Tween.EaseType = Tween.EASE_OUT

@onready var tween = create_tween()

func _add_tween(prop, target, duration, trans_type, ease_type):
    tween.tween_property(
            self,
            prop,
            target,
            duration
        ).set_trans(trans_type).set_ease(ease_type)

func setup_tweens(prop, first_target, second_target, third_target):
    if first_duration > 0.0:
        _add_tween(
            prop,
            first_target,
            first_duration,
            first_transition_type,
            first_ease_type)
    if second_duration > 0.0:
        _add_tween(
            prop,
            second_target,
            second_duration,
            second_transition_type,
            second_ease_type)
    if third_duration > 0.0:
        _add_tween(
            prop,
            third_target,
            third_duration,
            third_transition_type,
            third_ease_type)

