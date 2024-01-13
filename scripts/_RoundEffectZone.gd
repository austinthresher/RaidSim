extends EffectZone

@export var radius : float = 0

@onready var shape : CollisionShape3D = $CollisionShape3D

func _ready():
	shape.shape.radius = radius

var timer = 1
func _physics_process(_delta):
	if timer:
		timer -= 1
	else:
		queue_free()

func _on_area_entered(area):
	apply(area.get_parent())
