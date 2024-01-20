extends Node3D

@onready var c1 = $Scale1/Circle1
@onready var c2 = $Scale2/Circle2
@onready var c3 = $Scale3/Circle3

@onready var s1 = $Scale1
@onready var s2 = $Scale2
@onready var s3 = $Scale3

@export var radius : float = 7.5
@export var lifetime = 0.75
@export var flash = 0.25
@export var hitstun = 4.0 / 60.0
const alpha = 0.9
var hitstun_t = 0
var t = 0

func _process(delta):
    hitstun_t += delta * 0.75
    if hitstun_t > hitstun:
        t = hitstun_t - hitstun
    if t >= lifetime:
        queue_free()

    var red_fade = 1.0 - min(1.0, t / lifetime)
    var white_fade = 1.0 - min(1.0, t / flash)
    var grow = sqrt(1.0 - red_fade)
    var m1 = c1.get_active_material(0)
    var m2 = c2.get_active_material(0)
    var m3 = c3.get_active_material(0)

    m1.set_albedo(Color(Color.RED, red_fade * alpha))
    s1.scale.x = radius * ease(grow, -5) * 1.1
    s1.scale.y = 50 * (1.0 - ease(grow, 2.5))
    s1.scale.z = s1.scale.x

    m2.set_albedo(Color(Color.RED, red_fade * red_fade * alpha))
    s2.scale.x = radius * ease(grow, 0.1)
    s2.scale.y = s2.scale.x
    s2.scale.z = s2.scale.x

    s3.scale.x = radius
    s3.scale.y = s3.scale.x
    s3.scale.z = s3.scale.x
    var hit_col = Color.ORANGE.lerp(Color.WHITE, white_fade*white_fade)
    m3.set_albedo(Color(hit_col, white_fade * alpha))
