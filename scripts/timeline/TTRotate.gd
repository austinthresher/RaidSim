class_name TTRotate extends TimelineTree

@export var group_to_rotate : String = ""
## Degrees
@export_range(-360, 360) var rotate_by : float = 0.0
@export_enum("X", "Y", "Z") var axis : int = 1
@export var use_local_transform : bool = false
@export var duration : float = 0
@export_group("Tween")
@export var transition_type : Tween.TransitionType = Tween.TRANS_LINEAR
@export var ease_type : Tween.EaseType = Tween.EASE_IN_OUT

const _axis_vectors : Array[Vector3] = [
    Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)
]

var _tweens : Array[Tween]

func when_started():
    var targets = get_tree().get_nodes_in_group(group_to_rotate)
    for target : Node3D in targets:
        var t = target.create_tween()
        t.set_trans(transition_type)
        t.set_ease(ease_type)
        var dest : Vector3 = _axis_vectors[axis] * deg_to_rad(rotate_by)
        t.tween_property(target, "rotation", target.rotation + dest, duration)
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
