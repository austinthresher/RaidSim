extends Node

var main = null

var show_debug : bool = false
var bot_instead_of_player = false

func add(n : Node) -> Node:
	# Autoloads are always before the Scene root, so the Scene root is last
	if main == null:
		var root : Node = get_tree().root
		main = root.get_child(root.get_child_count()-1)
	main.add_child(n)
	return n

func instantiate_at(s : PackedScene, global_position : Vector3) -> Node3D:
	var n = add(s.instantiate())
	n.global_position = global_position
	return n

func restart():
	main = null
	Events.reset()
	get_tree().reload_current_scene()
