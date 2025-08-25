extends Node

var main = null

var show_debug : bool = true
var bot_spectate_mode : bool = false
var randomize : bool = true
var player_role : Game.Role = Game.Role.MELEE
var player_group : Game.Group = Game.Group.G1
var selected_mech : int = 0


func get_scene_root() -> Node:
    # Autoloads are always before the Scene root, so the Scene root is last
    if main == null:
        var root := get_tree().root
        main = root.get_child(root.get_child_count()-1)
    return main

func get_autoloads() -> Array:
    var als : Array = []
    var root := get_tree().root
    for c in root.get_child_count()-1:
        als.append(root.get_child(c))
    return als

func add(n : Node) -> Node:
    get_scene_root().add_child(n)
    return n

func instantiate_with_transform(s : PackedScene, global_transform : Transform3D) -> Node3D:
    var n = add(s.instantiate())
    n.global_transform = global_transform
    return n

func add_at(n : Node3D, global_position : Vector3):
    add(n).global_position = global_position
    return n

func instantiate_at(s : PackedScene, global_position : Vector3) -> Node3D:
    return add_at(s.instantiate(), global_position)

func restart():
    main = null
    Events.reset()
    get_tree().reload_current_scene.call_deferred()

func change_to_file(path : String):
    main = null
    Events.reset()
    get_tree().change_scene_to_file.call_deferred(path)

func delay(duration : float):
    await get_tree().create_timer(duration).timeout

func for_frames(frame_count : int):
    #const ft = preload("res://scripts/components/FrameTimer.gd")
    var t := FrameTimer.new()
    #var t = ft.new()
    add.call_deferred(t)
    t.start(frame_count)
    await t.timeout
    t.queue_free()

func one_frame():
    await for_frames(1)

func nodes_in(group_name : StringName) -> Array[Node]:
    return get_tree().get_nodes_in_group(group_name)

func first_in(group_name : StringName) -> Node:
    return get_tree().get_first_node_in_group(group_name)
