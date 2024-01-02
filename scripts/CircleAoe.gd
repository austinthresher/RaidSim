extends Area2D

@onready var radius = $Mask.shape.radius
var t : float = 0

func _process(delta):
	t += delta
	

func _draw():
	draw_circle(Vector2.ZERO, radius, Color(Color.ORANGE, 0.7))
	#draw_circle(Vector2.ZERO, 200, Color(Color.ORANGE))
