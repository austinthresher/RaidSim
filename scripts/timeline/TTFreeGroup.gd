class_name TTFreeGroup extends TTNode

@export var group_name : String

func error_check() -> void:
    assert_no_children()

func tick(_dt : float) -> void:
    for n in get_tree().get_nodes_in_group(group_name):
        n.queue_free()
    finish()
