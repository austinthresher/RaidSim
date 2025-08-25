class_name TTPlayAnimation extends TTNode

@export var group_to_animate : String = ""
@export var animation_name : String = ""
@export var loop_mode : Animation.LoopMode = Animation.LOOP_NONE
@export var custom_blend : float = -1.0
@export var custom_speed : float = 1.0
@export var from_end : bool = false

func error_check() -> void:
    assert_no_children()

func tick(_dt : float) -> void:
    var targets = get_tree().get_nodes_in_group(group_to_animate)
    for target : Node3D in targets:
        var a = target.find_child("AnimationPlayer", true, false)
        if a is AnimationPlayer and a.has_animation(animation_name):
            a.get_animation(animation_name).loop_mode = loop_mode
            a.play(animation_name, custom_blend, custom_speed, from_end)
        finish()
