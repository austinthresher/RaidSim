extends Node3D

class_name CruiseChaserLC

var slash_target : Character = null
var dash_target : Character = null
var moving : bool = false
@onready var model : Node3D = $CharacterArmature
@onready var animation : AnimationPlayer = $AnimationPlayer

const LimitSlash = preload("res://scenes/tea/LimitSlash.tscn")
const LimitDash = preload("res://scenes/tea/LimitDash.tscn")

func _ready():
    call_deferred("start")

func start():
    animation.play("Idle_Sword")
    if slash_target:
        Events.mechanic("tea_lc_cc_appear")
        rotation.y = slash_target.facing_angle()
        global_position = slash_target.global_position - Vector3.FORWARD.rotated(Vector3.UP, rotation.y) * 2
        slash()
    else:
        find_child("TimedFree").queue_free()

func slash():
    await get_tree().create_timer(1.0).timeout
    animation.play("Sword_Slash", -1, 1.5)
    transform = transform.looking_at(Character.target_living_position(slash_target))
    Scene.instantiate_at(LimitSlash, global_position).rotation.y = rotation.y
    Events.mechanic("tea_lc_cc_slash")
    await get_tree().create_timer(1.325).timeout
    animation.play("Idle_Sword")
    dash()

func dash():
    transform = transform.looking_at(Character.target_living_position(dash_target))
    await get_tree().create_timer(0.1).timeout
    transform = transform.looking_at(Character.target_living_position(dash_target))
    var d = Scene.add(LimitDash.instantiate())
    d.global_transform = global_transform
    $DashEffect.visible = true
    moving = true
    Events.mechanic("tea_lc_cc_dash")
    rotation.x = -PI/5

var t : float = 0
func _process(delta):
    t += delta * 5
    if moving:
        var dir = -basis.z
        dir.y = 0
        position += dir.normalized() * delta * 50
    model.position.y = 1 + sin(t) * 0.2

# Just for animating the end of limit cut
func _physics_process(_delta):
    position.y = lerp(position.y, 0.0, 0.1)
