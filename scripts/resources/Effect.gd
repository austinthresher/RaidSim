extends Resource
class_name Effect

@export var snapshot_delay : float = 0.2

func apply(_target : Node3D, _source : Node3D):
    pass

func wait_for_snapshot(target : Node):
    await target.get_tree().create_timer(snapshot_delay).timeout
