class_name Director extends Node

signal before_spawn()

const player_scene = preload("res://scenes/gameplay/PlayerCharacter.tscn")
const bot_scene = preload("res://scenes/gameplay/BotCharacter.tscn")
const player_input = preload("res://scenes/gameplay/PlayerInput.tscn")


@export var bot_spectate_mode: bool = false
@export var solo_instance: bool = false
@export var bot_ai_script: GDScript = null
@export var duty_level: int = 1
@export var arena_radius: float = 24.0

@onready var hud = get_tree().root.find_child("HUD", true, false)
@onready var spawn_points  := [
    %PlayerSpawn,
    %PlayerSpawn,
    %PlayerSpawn,
    %PlayerSpawn,
    %PlayerSpawn,
    %PlayerSpawn,
    %PlayerSpawn,
    %PlayerSpawn,
    %PlayerSpawn
]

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

func try_spawn_point(n : Node):
    return n if n != null else %PlayerSpawn

func find_role_spawns():
    spawn_points[0] = try_spawn_point(get_node_or_null("%PlayerSpawn1"))
    spawn_points[1] = try_spawn_point(get_node_or_null("%PlayerSpawn2"))
    spawn_points[2] = try_spawn_point(get_node_or_null("%PlayerSpawn3"))
    spawn_points[3] = try_spawn_point(get_node_or_null("%PlayerSpawn4"))
    spawn_points[4] = try_spawn_point(get_node_or_null("%PlayerSpawn5"))
    spawn_points[5] = try_spawn_point(get_node_or_null("%PlayerSpawn6"))
    spawn_points[6] = try_spawn_point(get_node_or_null("%PlayerSpawn7"))
    spawn_points[7] = try_spawn_point(get_node_or_null("%PlayerSpawn8"))

func spawn_bot():
    var b = bot_scene.instantiate()
    if bot_ai_script:
        b.add_child(bot_ai_script.new())
    return b

func spawn_players():
    find_role_spawns()
    var p : Character
    if bot_spectate_mode or Scene.bot_spectate_mode:
        if bot_spectate_mode:
            Scene.bot_spectate_mode = true
        p = spawn_bot()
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
    p.add_to_group("local_player")
    p.add_to_group("players")
    if hud:
        p.status_added.connect(hud.on_status_added)
        p.status_removed.connect(hud.on_status_removed)
        p.damage_taken.connect(hud.on_damage_taken)
    add_child(p)
    p.global_position = about(spawn_points[role_idx].global_position)
    p.initialize(names[role_idx], XIV.JOB_MODELS[role_idx], roles[role_idx], groups[role_idx])
    if solo_instance:
        return
    role_assignment.shuffle()
    for n in role_assignment:
        var b = spawn_bot()
        b.add_to_group("players")
        add_child(b)
        b.global_position = about(spawn_points[n].global_position)
        b.initialize(names[n], XIV.JOB_MODELS[n], roles[n], groups[n])

func turn_players():
    if get_node_or_null("%PlayerLookAt"):
        for p : Entity in get_tree().get_nodes_in_group("players"):
            p.turn_towards(%PlayerLookAt.global_position)
    var pi = Scene.first_in("player_input")
    if pi:
        pi.recenter_camera.call_deferred()

func any_players_alive():
    for p in get_tree().get_nodes_in_group("players"):
        if p.alive: return true
    return false

func restart():
    set_process(false)
    Events.notify("fade_and_restart")

func _ready():
    Game.duty_level = duty_level
    Game.current_target = null
    Game.arena_radius = arena_radius
    before_spawn.emit()
    spawn_players.call_deferred()
    await Scene.one_frame()
    turn_players()

func _process(_delta):
    if not any_players_alive():
        restart()
        return
