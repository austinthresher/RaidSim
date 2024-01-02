extends Node2D

@export var radius = 300
@export var lifetime = 0.5
@export var flash = 0.25

const alpha = 0.9
var t = 0

func _draw():
	var red_fade = 1.0 - min(1.0, t / lifetime)
	var white_fade = 1.0 - min(1.0, t / flash)
	var grow = sqrt(1.0 - red_fade)
	draw_circle(Vector2.ZERO, radius * ease(grow, -5), Color(Color.RED, red_fade * alpha))
	draw_circle(Vector2.ZERO, radius * ease(grow, 0.1), Color(Color.RED, red_fade * red_fade * alpha))
	draw_circle(Vector2.ZERO, radius, Color(Color.ROSY_BROWN, white_fade * alpha))

func _process(delta):
	if t >= lifetime:
		queue_free()
	else:
		t += delta
		queue_redraw()
