extends Node

@onready var player_scene = preload("res://scenes/Player.tscn")
@onready var spawn_point : Marker3D = $"../Arena/PlayerSpawn"
@onready var screen_fade : CanvasModulate = $"../ScreenFade/Color"

# Called when the node enters the scene tree for the first time.
func _ready():
	var p = player_scene.instantiate()
	p.position = spawn_point.position
	p.add_to_group("players")
	add_child(p)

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
