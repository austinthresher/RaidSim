extends Node3D

class_name Character

signal died()
signal status_added(status : StatusInstance)
signal status_removed(status : StatusInstance)

static func target_living(c : Character) -> Character:
    if c.alive:
        return c
    var ps = c.get_tree().get_nodes_in_group("players");
    ps.shuffle()
    for p in ps:
        if p.alive:
            return p
    return c

static func target_living_position(c : Character) -> Vector3:
    if is_instance_valid(c) and c is Character:
        return target_living(c).global_position
    return Vector3.ZERO

enum Job { T1, T2, H1, H2, M1, M2, R1, R2, RANDOM }
var nameplate_colors = [
    Colors.nameplate_tank, Colors.nameplate_tank,
    Colors.nameplate_healer, Colors.nameplate_healer,
    Colors.nameplate_dps, Colors.nameplate_dps,
    Colors.nameplate_dps, Colors.nameplate_dps]
var nameplate_outlines = [
    Colors.nameplate_tank_outline, Colors.nameplate_tank_outline,
    Colors.nameplate_healer_outline, Colors.nameplate_healer_outline,
    Colors.nameplate_dps_outline, Colors.nameplate_dps_outline,
    Colors.nameplate_dps_outline, Colors.nameplate_dps_outline]


const job_models = [
    preload("res://scenes/jobs/JobWAR.tscn"),
    preload("res://scenes/jobs/JobDRK.tscn"),
    preload("res://scenes/jobs/JobAST.tscn"),
    preload("res://scenes/jobs/JobSGE.tscn"),
    preload("res://scenes/jobs/JobMNK.tscn"),
    preload("res://scenes/jobs/JobNIN.tscn"),
    preload("res://scenes/jobs/JobMCH.tscn"),
    preload("res://scenes/jobs/JobBLM.tscn")]

@export var job : Job = Job.RANDOM
# Measured in-game 6.12 yalms / sec using Asylum to measure distance
const walk_speed : float = 6.12
const sprint_speed : float = 8 # TODO: Measure sprint speed
const walk_anim_scale : float = 1.25
const sprint_anim_scale : float = 1.75

var sprinting : bool = false

var speed : float:
    get: return sprint_speed if sprinting else walk_speed

# TODO: Make a modular ability system instead of hard-coding these
const SPRINT_RECAST : float = 60.0
const ARMS_LENGTH_RECAST : float = 120.0
var sprint_cooldown : float = 0.0
var arms_length_cooldown : float = 0.0

@onready var nameplate : Label3D = %Nameplate
var model : MeshInstance3D
var animation : AnimationTree 
const ANIM_DELTA = 0.2
const TURN_DELTA = 0.15
const MOVE_DELTA = 0.25

var move_dir : Vector2 = Vector2.ZERO
# All movement is rotated by this angle, used for camera steering on the player
var move_angle : float = 0

var turn_from : float = 0
var turn_to : float = 0
var turn_angle : float = 0
var turn_timer : float = 1.0
var move_tween : float = 0

## Used to simulate analog movement / slowing down near a point
var move_scale : float = 1.0
var velocity : Vector2 = Vector2.ZERO

var alive = true

var knockback_velocity : Vector2 = Vector2.ZERO
var knockback_timer : float = 0.0
var knockback_resist : bool = false

var statuses : Array[StatusInstance]

const sprint_status = preload("res://assets/resources/statuses/SprintStatus.tres")
const arms_length_status = preload("res://assets/resources/statuses/ArmsLengthStatus.tres")

var forward : Vector3:
    get:
        if model == null: return Vector3.ZERO
        return model.global_basis.z.normalized()

@onready var visual_effects : Node3D = %VisualEffects

func _ready():
    while job == Job.RANDOM:
        job = Job.values().pick_random()
    var m = job_models[job].instantiate()
    model = m.find_child("Body")
    animation = m.find_child("AnimationTree")
    nameplate.text = str(name)
    nameplate.modulate = nameplate_colors[job]
    nameplate.outline_modulate = nameplate_outlines[job]
    add_child(m)

func use_sprint():
    if sprint_cooldown == 0.0 and alive:
        sprint_cooldown = SPRINT_RECAST
        add_status(sprint_status)

func use_arms_length():
    if arms_length_cooldown == 0.0 and alive:
        arms_length_cooldown = ARMS_LENGTH_RECAST
        add_status(arms_length_status)

func find_status(unique_name : StringName):
    for s in statuses:
        if s.status.unique_name == unique_name:
            return s
    return null

func has_status(unique_name : StringName) -> bool:
    return find_status(unique_name) != null

## Instantiates a [StatusInstance] of [Status] and adds it to [member Character.statuses]
func add_status(status : Status, even_if_dead : bool = false):
    if not alive and not even_if_dead: return
    var si : StatusInstance = StatusInstance.create(status)
    # This doesn't feel like it belongs here, but it needs access to _add_status_instance
    if si.status.multiple_behavior == Status.MultipleBehavior.ADD:		
        _add_status_instance(si)
    elif si.status.multiple_behavior == Status.MultipleBehavior.STACK:
        var s = find_status(si.status.unique_name)
        if s:
            s.stacks += 1
            s.remaining = si.remaining
            s.added()
            status_added.emit(s)
        else:
            _add_status_instance(si)
    elif si.status.multiple_behavior == Status.MultipleBehavior.OVERWRITE:
        var s = find_status(si.status.unique_name)
        if s: remove_status_instance(s)
        _add_status_instance(si)
    elif si.status.multiple_behavior == Status.MultipleBehavior.IGNORE:
        if find_status(si.status.unique_name) == null:
            _add_status_instance(si)

func _add_status_instance(si : StatusInstance):
    si.character = self
    si.added()
    if si.visual_effect != null: add_visual_effect(si.visual_effect)
    if alive:
        status_added.emit(si)
    statuses.append(si)

## Removes a specific [StatusInstance]
func remove_status_instance(si : StatusInstance, show_notification : bool = true):
    var idx : int = statuses.find(si)
    if idx != -1:
        statuses[idx].removed()
        if show_notification:
            status_removed.emit(statuses[idx])
        statuses.remove_at(idx)

func add_visual_effect(eff : Node3D):
    visual_effects.add_child(eff)

func facing_angle() -> float:
    return turn_angle + move_angle

func in_knockback() -> bool:
    return not (knockback_timer == 0 and knockback_velocity == Vector2.ZERO)

func instant_turn(angle : float):
    if alive and not in_knockback():
        move_angle = angle
        turn_to = 0
        turn_angle = 0
        turn_timer = 1.0
        model.rotation.y = angle

func move(dir : Vector2, angle : float = 0):
    move_scale = sqrt(dir.length())
    if move_scale > 0.1:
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

func knockback(kb_velocity : Vector2, kb_duration : float, can_resist : bool = true):
    if not knockback_resist or not can_resist:
        knockback_velocity = kb_velocity
        knockback_timer = kb_duration
    
func die(cause : String = ""):
    if alive:
        alive = false
        died.emit()
        Events.event("death", {"who": self})
        animation.set("parameters/DeathSeek/seek_request", 0.0)
        nameplate.modulate = Colors.nameplate_dead
        nameplate.outline_modulate = Colors.nameplate_dead_outline
        if not cause.is_empty():
            Events.log(name + " is defeated by " + cause + ".")
        else:
            Events.log(name + " is defeated.")
    
func _process(delta):
    if not alive: return
    if turn_timer < 1.0:
        turn_timer += delta * 4
        if turn_timer >= 1.0:
            turn_angle = turn_to
        else:
            turn_angle = lerp_angle(turn_from, turn_to, ease(turn_timer, -2))

func _update_statuses(delta : float):
    for s in statuses:
        s.update(delta)
        if s.should_remove or not alive: # TODO: Statuses that persist after death
            call_deferred("remove_status_instance", s, alive)

func _update_cooldowns(delta : float):
    if sprint_cooldown > 0.0: sprint_cooldown -= delta
    else: sprint_cooldown = 0.0
    if arms_length_cooldown > 0.0: arms_length_cooldown -= delta
    else: arms_length_cooldown = 0.0

func _physics_process(delta : float):
    _update_statuses(delta)
    _update_cooldowns(delta)
    
    if move_dir == Vector2.ZERO or not sprinting or not alive:
        model.rotation.x = lerp(model.rotation.x, 0.0, TURN_DELTA)
    
    if not alive:
        animation.set("parameters/KnockbackBlend/blend_amount", 0.0)
        animation.set("parameters/DeathBlend/blend_amount", 1.0)
        return

    if in_knockback():
        if knockback_timer > 0:
            knockback_timer -= delta
        else:
            knockback_timer = 0
            knockback_velocity *= 0.8
            if knockback_velocity.length() <= 0.1:
                knockback_velocity = Vector2.ZERO
        position.x += knockback_velocity.x * delta
        position.z += knockback_velocity.y * delta
        animation.set("parameters/KnockbackBlend/blend_amount", min(1.0, knockback_velocity.length() / 1.0))
    else:
        if move_dir:
            var real_dir = (move_dir * delta * speed).rotated(-move_angle)
            if sprinting:
                animation.set("parameters/TimeScale/scale", sprint_anim_scale)
                model.rotation.x = lerp(model.rotation.x, 0.2, TURN_DELTA)
            else:
                animation.set("parameters/TimeScale/scale", walk_anim_scale)
            velocity = lerp(velocity, real_dir, MOVE_DELTA)
            position.x += velocity.x * move_scale
            position.z += velocity.y * move_scale
            move_tween = lerp(move_tween, 1.0, ANIM_DELTA)
        else:
            if velocity.length() < 0.025:
                velocity = Vector2.ZERO
            else:
                velocity = lerp(velocity, Vector2.ZERO, MOVE_DELTA)
            move_tween = lerp(move_tween, 0.0, ANIM_DELTA)
        
        animation.set("parameters/MoveBlend/blend_amount", move_tween)
        model.rotation.y = lerp_angle(model.rotation.y, facing_angle(), TURN_DELTA)
