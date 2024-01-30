class_name TTMoveRelative extends TimelineTree


@export var group_to_move : String = ""
@export var relative_destination : Vector3 = Vector3.ZERO
@export var use_local_transform : bool = false
@export var duration : float = 0
@export_group("Tween")
@export var transition_type : Tween.TransitionType = Tween.TRANS_LINEAR
@export var ease_type : Tween.EaseType = Tween.EASE_IN_OUT

var _tweens : Array[Tween]

func when_started():
    assert_no_children()
    var targets = get_tree().get_nodes_in_group(group_to_move)
    for target : Node3D in targets:
        var t = target.create_tween()
        t.set_trans(transition_type)
        t.set_ease(ease_type)
        var dest : Vector3
        var tf = target.global_transform
        if relative_destination:
            dest = tf.translated_local(relative_destination).origin
        else:
            dest = tf.translated(relative_destination).origin
        t.tween_property(target, "position", dest, duration)
        _tweens.append(t)

func when_running(_delta : float):
    for t in _tweens:
        if t.is_running():
            return
    finish()

func when_finished():
    for t in _tweens:
        t.stop()
    _tweens.clear()
