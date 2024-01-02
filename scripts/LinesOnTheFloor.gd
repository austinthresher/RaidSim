@tool
extends Node2D



@export var radius = 600
@export var thickness = 2

var cardinals = [
	Vector2.from_angle(0),
	Vector2.from_angle(PI/4),
	Vector2.from_angle(PI/2),
	Vector2.from_angle(3 * PI/4),
	Vector2.from_angle(PI),
	Vector2.from_angle(5 * PI/4),
	Vector2.from_angle(3 * PI/2),
	Vector2.from_angle(7 * PI/4)
	]

func draw_outlined_circle(pos : Vector2, r : float, col : Color, out_col : Color, thick : float = thickness):
	draw_circle(pos, r+thick, out_col)
	draw_circle(pos, r, col)


func _draw():
	var col = Color.TAN.darkened(0.3)
	var line = col.darkened(0.75)
	var strip = col.lerp(Color.CHOCOLATE, 0.5).darkened(0.25)
	draw_outlined_circle(Vector2.ZERO, radius, col, line)
	draw_outlined_circle(Vector2.ZERO, radius * 0.81, strip, line)
	draw_outlined_circle(Vector2.ZERO, radius * 0.62, col, line)
	for d in cardinals:
		draw_line(Vector2.ZERO, d * radius * 0.62, line, thickness)
		draw_outlined_circle(d * radius * 0.25, radius * 0.03, col, line)
	draw_outlined_circle(Vector2.ZERO, radius * 0.12, col, line)
	for a in range(32):
		draw_outlined_circle(Vector2.from_angle(a / 16.0 * PI) * radius * 0.7, radius * 0.02, Color.BURLYWOOD, col)
