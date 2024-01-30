extends Node

signal fade_and_restart()

const player_scene = preload("res://scenes/gameplay/PlayerCharacter.tscn")
const bot_scene = preload("res://scenes/gameplay/BotCharacter.tscn")
const player_input = preload("res://scenes/gameplay/PlayerInput.tscn")

@export var bot_spectate_mode : bool = false
@export var solo_instance : bool = false

@onready var spawn_point : Marker3D = %PlayerSpawn

func about(pos : Vector3, dist : float = 1.0):
    return Vector3(pos.x + randf_range(-dist, dist), pos.y, pos.z + randf_range(-dist, dist))

var names : Array[String] = [
    "Tank 1", "Tank 2", "Healer 1", "Healer 2",
    "Melee 1", "Melee 2", "Ranged 1", "Ranged 2"
]

var roles : Array[XIV.Role] = [
    XIV.Role.TANK, XIV.Role.TANK, XIV.Role.HEALER, XIV.Role.HEALER,
    XIV.Role.MELEE, XIV.Role.MELEE, XIV.Role.RANGED, XIV.Role.RANGED
]
var groups : Array[XIV.Group] = [
    XIV.Group.G1, XIV.Group.G2, XIV.Group.G1, XIV.Group.G2,
    XIV.Group.G1, XIV.Group.G2, XIV.Group.G1, XIV.Group.G2
]

func _ready():
    var p : Character
    if bot_spectate_mode or Scene.bot_spectate_mode:
        if bot_spectate_mode:
            Scene.bot_spectate_mode = true
        p = bot_scene.instantiate()
        var pi = player_input.instantiate()
        pi.spectator_mode = true
        p.add_child(pi)
    else:
        p = player_scene.instantiate()
    var role_assignment : Array = range(8)
    var role_idx = randi_range(0, 7)
    if not Scene.randomize:
        role_idx = int(Scene.player_role) * 2 + int(Scene.player_group)
    role_assignment.remove_at(role_idx)
    p.position = about(spawn_point.position)
    p.add_to_group("local_player")
    p.add_to_group("players")
    p.status_added.connect(%HUD.on_status_added)
    p.status_removed.connect(%HUD.on_status_removed)
    add_child(p)
    p.initialize(names[role_idx], XIV.JOB_MODELS[role_idx], roles[role_idx], groups[role_idx])
    if solo_instance:
        return
    role_assignment.shuffle()
    for n in role_assignment:
        var b = bot_scene.instantiate()
        b.position = about(spawn_point.position)
        b.add_to_group("players")
        add_child(b)
        b.initialize(names[n], XIV.JOB_MODELS[n], roles[n], groups[n])

func any_players_alive():
    for p in get_tree().get_nodes_in_group("players"):
        if p.alive: return true
    return false

func restart():
    set_process(false)
    fade_and_restart.emit()

func _process(_delta):
    if not any_players_alive():
        restart()
        return
