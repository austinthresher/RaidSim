class_name TTSpawnAtNode extends TTNode

@export var scene : PackedScene
@export var group : String = ""

## Leave empty to spawn at an absolute location
@export var location : Node3D
@export var offset : Vector3 = Vector3.ZERO

func error_check() -> void:
    assert_no_children()

func tick(_dt : float) -> void:
    var s
    if location == null:
        s = Scene.instantiate_at(scene, offset)
    elif location is DirectionalLocation:
        s = Scene.instantiate_with_transform(scene, location.global_transform.translated_local(offset))
    else:
        s = Scene.instantiate_at(scene, location.global_position + offset)
    if not group.is_empty():
        s.add_to_group(group)
    finish()
