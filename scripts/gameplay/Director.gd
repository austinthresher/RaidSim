extends Node

signal fade_and_restart()

const player_scene = preload("res://scenes/gameplay/PlayerCharacter.tscn")
const bot_scene = preload("res://scenes/gameplay/BotCharacter.tscn")
const player_input = preload("res://scenes/gameplay/PlayerInput.tscn")

@export var bot_instead_of_player : bool = false

@onready var spawn_point : Marker3D = $"../Arena/PlayerSpawn"

func about(pos : Vector3, dist : float = 1.0):
    return Vector3(pos.x + randf_range(-dist, dist), pos.y, pos.z + randf_range(-dist, dist))

var names = [
    "Tank 1",
    "Tank 2",
    "Healer 1",
    "Healer 2",
    "Melee 1",
    "Melee 2",
    "Ranged 1",
    "Ranged 2"
]

func _ready():
    var p : Character
    if bot_instead_of_player or Scene.bot_instead_of_player:
        if bot_instead_of_player:
            Scene.bot_instead_of_player = true
        p = bot_scene.instantiate()
        var pi = player_input.instantiate()
        pi.spectator_mode = true
        p.add_child(pi)
    else:
        p = player_scene.instantiate()
    var jobs : Array = p.Job.values().slice(0, 8)
    jobs.shuffle()
    p.position = about(spawn_point.position)
    p.add_to_group("local_player")
    p.add_to_group("players")
    p.job = jobs.pop_back()
    p.name = names[p.job]
    p.status_added.connect(%HUD.on_status_added)
    p.status_removed.connect(%HUD.on_status_removed)
    add_child(p)
    for n in range(7):
        var b = bot_scene.instantiate()
        b.position = about(spawn_point.position)
        b.add_to_group("players")
        b.job = jobs.pop_back()
        b.set_name(names[b.job])
        add_child(b)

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
