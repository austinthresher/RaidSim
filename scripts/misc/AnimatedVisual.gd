extends Node3D

const flat_material = preload("res://assets/materials/FlatUnshaded.tres")


# Play the animation with a non-linear timescale making re-use a lot easier
@export_group("Animation")
# This will definitely break at 0 and might break for negatives
@export var duration_scale : float = 1.0
@export var animation_transition_type : Tween.TransitionType = Tween.TRANS_LINEAR
@export var animation_ease_type : Tween.EaseType = Tween.EASE_IN_OUT
@export var free_at_end : bool = true

@export_group("Material")
@export var initial_color : Color = Color.TRANSPARENT
@export var first_color : Color = Color.WHITE
@export var second_color : Color = Color.WHITE
@export var final_color : Color = Color.TRANSPARENT
@export var blend_mode : BaseMaterial3D.BlendMode = BaseMaterial3D.BlendMode.BLEND_MODE_MIX
@export var cull_mode : BaseMaterial3D.CullMode = BaseMaterial3D.CullMode.CULL_BACK
## Set to a non-zero number to override existing render priorities
@export var render_priority : int = 0

@onready var animation_player : AnimationPlayer = find_child("AnimationPlayer")
# Default to 1.0s if there is no animation player or valid animation,
# making duration_scale be the duration in these cases
var duration : float = 1.0
var progress : float = 0.0

func _ready():
    if is_instance_valid(animation_player):
        var animations = animation_player.get_animation_list()
        if not animations.is_empty() and animations[0] != "RESET":
            duration = animation_player.get_animation(animations[0]).length
            animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
            animation_player.play(animations[0])
            if free_at_end:
                animation_player.animation_finished.connect(_completed)
    elif free_at_end:
        call_deferred("_delayed_completed")

    for c in get_children():
        if c is MeshInstance3D:
            var m : StandardMaterial3D = c.get_active_material(0)
            if m == null:
                m = flat_material
                c.set_surface_override_material(0, m)
            m.resource_local_to_scene = true
            m.albedo_color = initial_color
            m.blend_mode = blend_mode
            m.cull_mode = cull_mode
            if render_priority != 0:
                m.render_priority = render_priority
            var t = create_tween()
            t.tween_property(m, "albedo_color", first_color, duration * 0.33 * duration_scale)
            t.tween_property(m, "albedo_color", second_color, duration * 0.33 * duration_scale)
            t.tween_property(m, "albedo_color", final_color, duration * 0.33 * duration_scale)

func _process(delta : float):
    if is_instance_valid(animation_player):
        progress += delta
        var tweened_time = Tween.interpolate_value(
                0.0,
                duration,
                progress,
                duration*duration_scale,
                animation_transition_type,
                animation_ease_type
            )
        var advance_by = tweened_time - animation_player.current_animation_position
        animation_player.advance(advance_by)

func _delayed_completed():
    await get_tree().create_timer(duration_scale).timeout
    _completed("")

func _completed(_anim_name : String):
    queue_free()
