class_name TTMoveRelative extends TTDurationNode

@export var group_to_move : String = ""
@export var relative_destination : Vector3 = Vector3.ZERO
@export var use_local_transform : bool = false
@export_group("Tween")
@export var transition_type : Tween.TransitionType = Tween.TRANS_LINEAR
@export var ease_type : Tween.EaseType = Tween.EASE_IN_OUT

var _targets := []

func error_check() -> void:
    assert_no_children()

func initialize() -> void:
    var targets = get_tree().get_nodes_in_group(group_to_move)
    for target : Node3D in targets:
        var dest : Vector3
        var tf := target.global_transform
        if relative_destination:
            dest = tf.translated_local(relative_destination).origin
        else:
            dest = tf.translated(relative_destination).origin
        _targets.append([target, tf.origin, dest])

func tick(dt : float) -> void:
    for t in _targets:
        var node = t[0]
        var start = t[1]
        var dest = t[2]
        if not is_instance_valid(node):
            continue
        node.global_position = Tween.interpolate_value(
                start, dest-start, progress, 1.0, transition_type, ease_type)
    advance(dt)

func finished() -> void:
    for t in _targets:
        if is_instance_valid(t[0]):
            t[0].global_position = t[2]
    _targets.clear()
