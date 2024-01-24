class_name TTSpawnAtNode extends TimelineTree

@export var scene : PackedScene
@export var group : String = ""
@export var location : Node3D
@export var offset : Vector3 = Vector3.ZERO


func when_started():
    var s
    if location is DirectionalLocation:
        s = Scene.instantiate_with_transform(scene, location.global_transform.translated_local(offset))
    else:
        s = Scene.instantiate_at(scene, location.global_position + offset)
    if not group.is_empty():
        s.add_to_group(group)
    finish()
