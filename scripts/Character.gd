extends Node3D

enum Role { DPS, Tank, Healer }

@export var role : Role
# Measured in-game 6.12 yalms / sec using Asylum to measure distance
@export var speed : float = 6.12
# TODO: Measure sprint speed

@onready var model = $CharacterArmature/Skeleton3D/Character
@onready var animation : AnimationTree = $AnimationTree
const ANIM_DELTA = 0.2
const TURN_DELTA = 0.15
const MOVE_DELTA = 0.2

var move_dir : Vector2 = Vector2.ZERO
# All movement is rotated by this angle, used for camera steering on the player
var move_angle : float = 0

var turn_from : float = 0
var turn_to : float = 0
var turn_angle : float = 0
var turn_timer : float = 1.0

var velocity : Vector2 = Vector2.ZERO

var alive = true

func _ready():
	var mat : Material = model.get_active_material(0)
	match role:
		Role.DPS:
			mat.set_albedo(Color.BROWN)
		Role.Tank:
			mat.set_albedo(Color.DODGER_BLUE)
		Role.Healer:
			mat.set_albedo(Color.FOREST_GREEN)


func move(dir : Vector2, angle : float = 0):
	if dir != Vector2.ZERO:
		move_angle = angle
		var was_stopped = velocity == Vector2.ZERO
		move_dir = dir.normalized()
		var new_angle = atan2(-move_dir.y, move_dir.x) - PI/2
		if new_angle != turn_to:
			if was_stopped:
				turn_from = turn_angle
				turn_to = new_angle
				turn_timer = 0
			else:
				turn_to = new_angle
				turn_angle = new_angle
				turn_timer = 1
	else:
		move_dir = Vector2.ZERO

func strafe(_dir : Vector2, _angle : float = 0):
	# TODO
	pass


func die():
	if alive:
		alive = false
		animation.set("parameters/DeathSeek/seek_request", 0.0)
	

func _process(delta):
	if not alive:
		return
		
	if turn_timer < 1.0:
		turn_timer += delta * 4
		if turn_timer >= 1.0:
			turn_angle = turn_to
		else:
			turn_angle = lerp_angle(turn_from, turn_to, ease(turn_timer, -2))
	
	


var move_tween : float = 0
func _physics_process(delta):
	if not alive:
		animation.set("parameters/DeathBlend/blend_amount", 1.0)
		return

	if move_dir:
		var real_dir = (move_dir * delta * speed).rotated(-move_angle)
		velocity = lerp(velocity, real_dir, MOVE_DELTA)
		position.x += velocity.x
		position.z += velocity.y
		move_tween = lerp(move_tween, 1.0, ANIM_DELTA)
	else:
		if velocity.length() < 0.025:
			velocity = Vector2.ZERO
		else:
			velocity = lerp(velocity, Vector2.ZERO, MOVE_DELTA)
		
		move_tween = lerp(move_tween, 0.0, ANIM_DELTA)
	animation.set("parameters/MoveBlend/blend_amount", move_tween)
	model.rotation.y = lerp_angle(model.rotation.y, turn_angle + move_angle, TURN_DELTA)
		
	
	
	
