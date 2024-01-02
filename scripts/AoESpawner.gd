extends Timer

var angle = PI/2
var counter = 0

@onready var explosion = preload("res://scenes/Explosion.tscn")
@onready var effect = preload("res://scenes/RoundEffectZone.tscn")
@export var radius = 14


func spawn_at(pos):
	var aoe = explosion.instantiate()
	aoe.radius = radius * 0.5
	aoe.position = pos
	var eff = effect.instantiate()

	add_child(aoe)
	add_child(eff)
	
func _on_timeout():
	counter += 1
	if counter % 5 != 0:
		var pos = Vector2.from_angle(angle) * radius * 0.7
		spawn_at(Vector3(pos.x, 0, pos.y))
		spawn_at(-Vector3(pos.x, 0, pos.y))
		angle += PI/4
	else:
		spawn_at(Vector3.ZERO)
	
