class_name AnimatedVisual extends ColorChange

# Play the animation with a non-linear timescale making re-use a lot easier
# This will definitely break at 0 and might break for negatives
@export var animation_transition_type : Tween.TransitionType = Tween.TRANS_LINEAR
@export var animation_ease_type : Tween.EaseType = Tween.EASE_IN_OUT
@export var free_after_animation := false

@onready var animation_player : AnimationPlayer = find_child("AnimationPlayer")

var animation_duration : float = 1.0

func _ready():
    super()
    if is_instance_valid(animation_player):
        var animations = animation_player.get_animation_list()
        if not animations.is_empty() and animations[0] != "RESET":
            animation_player.animation_finished.connect(_on_animation_finished)
            animation_duration = animation_player.get_animation(animations[0]).length
            animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
            animation_player.play(animations[0])

func _process(delta : float):
    super(delta)
    if is_instance_valid(animation_player):
        var tweened_time = Tween.interpolate_value(
                0.0,
                animation_duration,
                progress,
                duration,
                animation_transition_type,
                animation_ease_type
            )
        var advance_by = tweened_time - animation_player.current_animation_position
        animation_player.advance(advance_by)

func _on_animation_finished(_anim_name):
    if free_after_animation:
        queue_free()
