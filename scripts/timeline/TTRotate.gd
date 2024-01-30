class_name TTRotate extends TimelineTree

@export var group_to_rotate : String = ""
## Degrees
@export_range(-360, 360) var rotate_by : float = 0.0
@export_enum("X", "Y", "Z") var axis : int = 1
@export var duration : float = 0
@export_group("Tween")
@export var transition_type : Tween.TransitionType = Tween.TRANS_LINEAR
@export var ease_type : Tween.EaseType = Tween.EASE_IN_OUT
@export var block_until_finished : bool = true

const _axis_vectors : Array[Vector3] = [
    Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)
]

var _tweens : Array[Tween]
var _remaining : float = 0

func when_started():
    assert_no_children()
    var targets = get_tree().get_nodes_in_group(group_to_rotate)
    for target : Node3D in targets:
        var dest : Vector3 = _axis_vectors[axis] * deg_to_rad(rotate_by)
        if duration > 0.0:
            var t = target.create_tween()
            t.set_trans(transition_type)
            t.set_ease(ease_type)
            t.tween_property(target, "rotation", target.rotation + dest, duration)
            _tweens.append(t)
        else:
            target.rotation = dest
    if duration <= 0.0 or not block_until_finished:
        finish()
    else:
        _remaining = duration

func when_running(delta : float):
    _remaining -= delta
    if _remaining <= 0:
        finish()

func when_finished():
    _tweens.clear()
