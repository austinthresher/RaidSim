extends Node

const player_scene = preload("res://scenes/Player.tscn")
const bot_scene = preload("res://scenes/Bot.tscn")
@onready var spawn_point : Marker3D = $"../Arena/PlayerSpawn"
@onready var screen_fade : CanvasModulate = $"../ScreenFade/Color"

func about(pos : Vector3, range : float = 1.0):
	return Vector3(pos.x + randf_range(-range, range), pos.y, pos.z + randf_range(-range, range))

func _ready():
	var p = player_scene.instantiate()
	var jobs : Array = p.Job.values().slice(0, 8)
	jobs.shuffle()
	p.position = about(spawn_point.position)
	p.add_to_group("players")
	p.job = jobs.pop_back()
	add_child(p)
	for n in range(7):
		var b = bot_scene.instantiate()
		b.set_name("Bot" + str(n+1))
		b.position = about(spawn_point.position)
		b.add_to_group("players")
		b.job = jobs.pop_back()
		add_child(b)

func any_players_alive():
	for p in get_tree().get_nodes_in_group("players"):
		if p.alive:
			return true
	return false

func restart():
	set_process(false)
	await get_tree().create_timer(1.0).timeout
	var tween = get_tree().create_tween()
	tween.tween_property(screen_fade, "color", Color.BLACK, 0.25)
	tween.tween_callback(func(): get_tree().reload_current_scene())

func _process(delta):
	if not any_players_alive():
		restart()
		return
	#for n in get_tree().get_nodes_in_group("free"):
		#n.free()
