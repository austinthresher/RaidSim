class_name BotLowLevelController extends Node3D

@onready var bot : Character = get_parent()

var move_dir : Vector2 = Vector2.ZERO

const smooth_dist : float = 1.0
const speed_scale : float = 1.0 / 60.0

var close_enough : float:
    get: return max(speed_scale * bot.get_speed() * 3, bot.velocity.length() * 3)

func moving() -> bool:
    return move_dir != Vector2.ZERO

func _direct_move(dest : Vector3):
    var dir = -global_transform.looking_at(dest).basis.z
    var dist = global_position.distance_to(dest)
    if dist < 1.0:
        dir *= dist
    move_dir = Vector2(dir.x, dir.z)

func _smooth_move(dest : Vector3):
    var true_dir = global_transform.looking_at(dest).basis.get_rotation_quaternion()
    var ahead = global_basis.get_rotation_quaternion()
    var dir = ahead.slerp(true_dir, 0.9) * Vector3.FORWARD
    move_dir = Vector2(dir.x, dir.z)

func _face_dir(target : Transform3D):
    var dir = -target.basis.z
    if bot.forward.dot(dir) < 0.95:
        move_dir = Vector2(dir.x, dir.z) * 0.1

func behavior_idle():
    move_dir = Vector2.ZERO

func behavior_spread(amount : float):
    var dir : Vector3 = Vector3.ZERO
    for p in get_tree().get_nodes_in_group("players"):
        var diff = global_position - p.global_position
        var s = 1.0 - min(diff.length() / amount, 1.0)
        dir += diff * s
    dir = dir.normalized()
    if dir.length() > 0.1:
        move_dir = Vector2(dir.x, dir.z)
    else:
        move_dir = Vector2.ZERO

func behavior_move_absolute(where : Vector3, prec : float=close_enough):
    var dist : float = global_position.distance_to(where)
    if dist > prec:
        _direct_move(where)
    else:
        move_dir = Vector2.ZERO

func behavior_move_and_face(target : Transform3D):
    behavior_move_absolute(target.translated_local(Vector3.BACK*0.5).origin, close_enough)
    if move_dir == Vector2.ZERO:
        _face_dir(target)
    # Already facing the right way, just nudge into position
    if move_dir == Vector2.ZERO and global_position.distance_to(target.origin) > close_enough:
        var dir = -target.basis.z
        move_dir = Vector2(dir.x, dir.z) * 0.1

func behavior_follow_node(what : Node3D):
    ## TODO: Decide if something else would be a better default here
    if not is_instance_valid(what):
        behavior_idle()
        return
    if what is RoundLocation:
        behavior_move_absolute(what.slots[bot.thmr_prio].global_position, close_enough)
    elif what is DirectionalLocation:
        behavior_move_and_face(what.global_transform)
    else:
        var prec = what.get("precision")
        behavior_move_absolute(Util.pos(what), prec if prec != null else close_enough)

func _physics_process(_delta):
    var wallcheck = Vector2(global_position.x, global_position.z)
    if (wallcheck+move_dir*0.1).length() >= Game.arena_radius - 0.25:
        move_dir = move_dir.slide(-wallcheck.normalized()) * 0.5 - wallcheck.normalized()*0.1
        move_dir = move_dir.normalized()
    bot.move(move_dir)
