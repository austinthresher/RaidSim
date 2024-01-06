extends Node3D

class_name CruiseChaserLC

var slash_target : Character = null
var dash_target : Character = null
var moving : bool = false
var dir : Vector3 = Vector3.ZERO
@onready var model : Node3D = $CharacterArmature
@onready var animation : AnimationPlayer = $AnimationPlayer

const LimitSlash = preload("res://scenes/LimitSlash.tscn")

func _ready():
	animation.play("Idle")
	if slash_target:
		rotation.y = slash_target.facing_angle()
		global_position = slash_target.global_position - Vector3.FORWARD.rotated(Vector3.UP, rotation.y) * 2
		slash()

func slash():
	await get_tree().create_timer(1.0).timeout
	animation.play("Sword_Slash", -1, 1.5)
	var ls = LimitSlash.instantiate()
	ls.global_position = global_position
	ls.rotation.y = rotation.y
	get_tree().root.add_child(ls)
	

func dash():
	dir = (Character.target_living(dash_target).global_position - global_position).normalized()
	transform = transform.looking_at(Character.target_living(dash_target).global_position)
	await get_tree().create_timer(0.1).timeout
	$DashEffect.visible = true
	moving = true
	rotation.x = -PI/5

var t : float = 0
func _process(delta):
	t += delta * 5
	if moving:
		position += dir * delta * 50
	model.position.y = sin(t) * 0.2
	if t > 3 * 5 and moving:
		queue_free()

# Just for animating the end of limit cut
func _physics_process(_delta):
	position.y = lerp(position.y, 0.0, 0.1)

func _on_animation_player_animation_finished(anim_name):
	if anim_name == "Sword_Slash":
		animation.play("Idle")
		await get_tree().create_timer(0.15).timeout
		dash()
