extends Timer

var angle = PI/2
var counter = 0

@onready var explosion = preload("res://scenes/LimitCutExplosion.tscn")
@export var radius = 14


func spawn_at(pos):
	var aoe = explosion.instantiate()
	aoe.position = pos
	add_child(aoe)
	
func _on_timeout():
	counter += 1
	if counter % 5 != 0:
		var pos = Vector2.from_angle(angle) * radius * 0.7
		spawn_at(Vector3(pos.x, 0, pos.y))
		spawn_at(-Vector3(pos.x, 0, pos.y))
		angle += PI/4
	else:
		spawn_at(Vector3.ZERO)
	


func _on_initial_start_timeout():
	start()
