class_name TTSpawnOnGroup extends TTNode

@export var scene : PackedScene
@export var add_to_group : String = ""
@export var target_group : String = ""

func error_check() -> void:
    assert_no_children()

func tick(_dt : float) -> void:
    for n in Scene.nodes_in(target_group):
        if n as Node3D:
            var s := Scene.instantiate_at(scene, (n as Node3D).global_position)
            s.add_to_group(add_to_group)
    finish()
