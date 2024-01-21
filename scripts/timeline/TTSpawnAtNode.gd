class_name TTSpawnAtNode extends TimelineTree

@export var location : Node3D
@export var scene : PackedScene

func started():
    var s = Scene.instantiate_at(scene, location.global_position)
    if location is DirectionalLocation:
        s.global_rotation = location.global_rotation
    finish()
