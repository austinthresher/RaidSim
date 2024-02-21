class_name PlayerModel extends Node3D

const ANIM_DELTA := 0.2
const TURN_DELTA := 0.15
const WALK_ANIM_SCALE := 1.25
const SPRINT_ANIM_SCALE := 1.75

var move_tween: float = 0.0
var prev_state: String = "normal"

@onready var skel: Skeleton3D = %Skeleton3D
@onready var body: int = skel.find_bone("Torso")
@onready var hips: int = skel.find_bone("Hips")
@onready var anim_tree: AnimationTree = $AnimationTree
@onready var anim_player: AnimationPlayer = $AnimationPlayer

func set_leg_angle(radians: float) -> void:
    var hip_pose = skel.get_bone_global_pose_no_override(hips)
    var hip_target = hip_pose.rotated(Vector3.UP, radians)
    skel.set_bone_global_pose_override(hips, hip_pose.interpolate_with(hip_target, move_tween), 1.0, true)
    var body_pose = skel.get_bone_global_pose_no_override(body)
    var body_target = body_pose.rotated(Vector3.UP, radians)
    skel.set_bone_global_pose_override(body, body_pose.interpolate_with(body_target, move_tween), 1.0, true)

## Current state values: normal, sprint, knockback, dead
func animate(forward: Vector2, velocity: Vector2, state: String):
    if state != "sprint":
        skel.rotation.x = lerp(skel.rotation.x, 0.0, TURN_DELTA)

    match state:
        "dead":
            if prev_state != "dead":
                anim_tree.set("parameters/DeathSeek/seek_request", 0.0)
            set_leg_angle(0.0)
            anim_tree.set("parameters/KnockbackBlend/blend_amount", 0.0)
            anim_tree.set("parameters/DeathBlend/blend_amount", 1.0)
        "knockback":
            set_leg_angle(0.0)
            anim_tree.set("parameters/KnockbackBlend/blend_amount", min(1.0, velocity.length() / 1.0))
        "normal", "sprint":
            if velocity.length() > 0.1:
                set_leg_angle(velocity.angle_to(forward))
                move_tween = lerp(move_tween, 1.0, ANIM_DELTA)
                if state == "sprint":
                    anim_tree.set("parameters/TimeScale/scale", SPRINT_ANIM_SCALE)
                    skel.rotation.x = lerp(skel.rotation.x, 0.2, TURN_DELTA)
                else:
                    anim_tree.set("parameters/TimeScale/scale", WALK_ANIM_SCALE)
            else:
                move_tween = lerp(move_tween, 0.0, ANIM_DELTA)
                set_leg_angle(0.0)

            anim_tree.set("parameters/MoveBlend/blend_amount", move_tween)

    prev_state = state

