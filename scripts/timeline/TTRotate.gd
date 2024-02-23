class_name TTRotate extends TTDurationNode

@export var group_to_rotate : String = ""
## Degrees
@export_range(-360, 360) var rotate_by : float = 0.0
@export_enum("X", "Y", "Z") var axis : int = 1
@export_group("Tween")
@export var transition_type : Tween.TransitionType = Tween.TRANS_LINEAR
@export var ease_type : Tween.EaseType = Tween.EASE_IN_OUT

const _axis_vectors : Array[Vector3] = [
    Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)
]

var _targets := []

func error_check() -> void:
    assert_no_children()

func initialize() -> void:
    var nodes = get_tree().get_nodes_in_group(group_to_rotate)
    for target : Node3D in nodes:
        var dest := _axis_vectors[axis] * deg_to_rad(rotate_by)
        _targets.append([target, target.rotation, target.rotation+dest])

func tick(dt : float) -> void:
    for t in _targets:
        var node = t[0]
        var start = t[1]
        var dest = t[2]
        node.rotation = Tween.interpolate_value(
                start, dest-start, progress, 1.0, transition_type, ease_type)
    advance(dt)

func finished() -> void:
    for t in _targets:
        t[0].rotation = t[2]
    _targets.clear()
