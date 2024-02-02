class_name AnimatedVisual extends Node3D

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
@export var time_gradient : Gradient
@export var blend_mode : BaseMaterial3D.BlendMode = BaseMaterial3D.BlendMode.BLEND_MODE_MIX
@export var cull_mode : BaseMaterial3D.CullMode = BaseMaterial3D.CullMode.CULL_BACK
## Set to a non-zero number to override existing render priorities
@export var render_priority : int = 0

@onready var animation_player : AnimationPlayer = find_child("AnimationPlayer")
# Default to 1.0s if there is no animation player or valid animation,
# making duration_scale be the duration in these cases
var duration : float = 1.0
var progress : float = 0.0
var materials : Array = []
var stopped : bool = false
func _ready():
    if is_instance_valid(animation_player):
        var animations = animation_player.get_animation_list()
        if not animations.is_empty() and animations[0] != "RESET":
            duration = animation_player.get_animation(animations[0]).length
            animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
            animation_player.play(animations[0])
    for c in get_children():
        if c is Node3D:
            _setup_tweens(c)

func _setup_tweens(c : Node3D):
    if not c is MeshInstance3D:
        for cc in c.get_children():
            _setup_tweens(cc)
        return
    var m : StandardMaterial3D = c.get_active_material(0)
    if m == null:
        m = flat_material.duplicate()
        c.set_surface_override_material(0, m)
        m.resource_local_to_scene = true
    if time_gradient != null:
        if not m in materials:
            m.albedo_color = time_gradient.sample(0.0)
            m.blend_mode = blend_mode
            m.cull_mode = cull_mode
            materials.append(m)
            if m.next_pass and not m.next_pass in materials:
                materials.append(m.next_pass)

func _process(delta : float):
    if not stopped:
        progress += delta
    if is_instance_valid(animation_player):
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
    var c : float = progress / (duration * duration_scale)
    for m in materials:
        m.albedo_color = time_gradient.sample(c)
    if c >= 1.0:
        _completed.call_deferred()

func _completed():
    stopped = true
    if free_at_end:
        queue_free()
