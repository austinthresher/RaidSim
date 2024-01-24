extends Node

var main = null

var show_debug : bool = false
var bot_spectate_mode : bool = false
var randomize : bool = false
var player_role : XIV.Role = XIV.Role.MELEE
var player_group : XIV.Group = XIV.Group.G1
var selected_mech : int = 0

var _running : bool = false
var running : bool:
    get:
        return _running

func _ready():
    _running = true

func add(n : Node) -> Node:
    # Autoloads are always before the Scene root, so the Scene root is last
    if main == null:
        var root : Node = get_tree().root
        main = root.get_child(root.get_child_count()-1)
    main.add_child(n)
    return n

func instantiate_with_transform(s : PackedScene, global_transform : Transform3D) -> Node3D:
    var n = add(s.instantiate())
    n.global_transform = global_transform
    return n

func instantiate_at(s : PackedScene, global_position : Vector3) -> Node3D:
    var n = add(s.instantiate())
    n.global_position = global_position
    return n

func restart():
    main = null
    _running = false
    Events.reset()
    get_tree().reload_current_scene()
