class_name Entity extends Node3D

signal hp_changed(old, new)
signal damage_taken(amt, source)
signal died()
signal entity_setup(entity_name : String, style : Nameplate.Style)
signal status_added(status : StatusInstance)
signal status_removed(status : StatusInstance)

# previously was 6.12, re-measured from game footage
const DEFAULT_SPEED = 6.0

## Used for nameplate height and tether position
const DEFAULT_HEIGHT = 1.0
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

var height : float = DEFAULT_HEIGHT

## Used to simulate analog movement / slowing down near a point
var move_scale : float = 1.0
var velocity : Vector2 = Vector2.ZERO

var alive = true
var display_name : String = "Entity"

var hp : int = 10000
var max_hp : int = 10000

var knockback_velocity : Vector2 = Vector2.ZERO
var knockback_timer : float = 0.0
var knockback_resist : bool = false

var statuses : Array[StatusInstance]

var visual_effects : Node3D

var model : Node3D
var forward : Vector3:
    get:
        if model == null: return Vector3.ZERO
        return model.global_basis.z.normalized()

func _ready():
    visual_effects = Node3D.new()
    visual_effects.name = "VisualEffects"
    add_child(visual_effects)

func take_damage(potency: float, source: String = ""):
    if not alive: return
    var damage = int(potency * randf_range(0.95, 1.05))
    damage_taken.emit(damage, source)
    var old_hp = hp
    hp -= damage
    if hp < 0: hp = 0
    hp_changed.emit(old_hp, hp)
    if hp <= 0: die(source + " (%s overkill)" % [abs(old_hp-damage)])

func heal(potency: float):
    var healing = int(potency * randf_range(0.95, 1.05))
    var old_hp = hp
    hp += healing
    if hp > max_hp: hp = max_hp
    hp_changed.emit(old_hp, hp)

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
            Events.notify("status_added", {"target":self, "status_name":si.status.unique_name, "status_instance":si})
        else:
            si.stacks = 1
            _add_status_instance(si)
    elif si.status.multiple_behavior == Status.MultipleBehavior.OVERWRITE:
        var s = find_status(si.status.unique_name)
        if s:
            remove_status_instance(s, false)
            _add_status_instance(si, true)
        else:
            _add_status_instance(si)
    elif si.status.multiple_behavior == Status.MultipleBehavior.IGNORE:
        if find_status(si.status.unique_name) == null:
            _add_status_instance(si)

func _add_status_instance(si: StatusInstance, silent:bool = false):
    si.entity = self
    si.added()
    if si.visual_effect != null: add_visual_effect(si.visual_effect)
    if alive and not silent:
        status_added.emit(si)
        Events.notify("status_added", {"target":self, "status_name":si.status.unique_name, "status_instance":si})
    statuses.append(si)

## Removes a [StatusInstance] by unique_name if it's present
func remove_status(unique_name : StringName, show_notification : bool = true):
    var s = find_status(unique_name)
    if s:
        remove_status_instance(s, show_notification)

## Removes a specific [StatusInstance]
func remove_status_instance(si : StatusInstance, show_notification : bool = true):
    var idx : int = statuses.find(si)
    if idx != -1:
        var s := statuses[idx]
        s.removed()
        # Tethers can make this be called twice
        idx = statuses.find(si)
        if idx != -1:
            if show_notification:
                status_removed.emit(s)
            statuses.remove_at(idx)

func add_visual_effect(eff : Node3D):
    visual_effects.add_child(eff)

func facing_angle() -> float:
    return turn_angle + move_angle

func in_knockback() -> bool:
    return not (knockback_timer == 0 and knockback_velocity == Vector2.ZERO)

func turn_towards(global_target : Vector3):
    set_rotation_from_vec(global_position.direction_to(global_target))

## This expects a vector pointing in a direction, not a vector of euler rotations
func set_rotation_from_vec(dir3 : Vector3):
    var dir := -Vector2(dir3.z, dir3.x).normalized()
    instant_turn(dir.angle(), true)

func instant_turn(angle : float, force : bool = false):
    if force or (alive and not in_knockback()):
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

func die(cause : String = ""):
    if alive:
        hp = 0
        alive = false
        died.emit()
        Events.notify("death", {"who": self})
        if not cause.is_empty():
            Events.log(name + " is defeated by " + cause + ".")
        else:
            Events.log(name + " is defeated.")

## Knockback resist is handled when the effect is applied, this ignores it
func knockback(kb_velocity : Vector2, kb_duration : float):
    knockback_velocity = kb_velocity
    knockback_timer = kb_duration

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
        if s.should_remove or (not alive and not s.status.stay_when_dead):
            call_deferred("remove_status_instance", s, alive)

## Override for any fixed timestep stuff
func update(_delta : float) -> void:
    pass

## Override for different movement speeds
func get_speed() -> float:
    return DEFAULT_SPEED

func _physics_process(delta : float):
    _update_statuses(delta)
    update(delta)
    if not alive: return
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

    else:
        if move_dir:
            var sp = get_speed() * get_meta("movement_multiplier", 1.0)
            var real_dir = (move_dir * delta * sp).rotated(-move_angle)
            velocity = lerp(velocity, real_dir, MOVE_DELTA)
            position.x += velocity.x * move_scale
            position.z += velocity.y * move_scale
        else:
            velocity = lerp(velocity, Vector2.ZERO, MOVE_DELTA)
            if velocity.length() < 0.025:
                velocity = Vector2.ZERO
        if model:
            model.rotation.y = lerp_angle(model.rotation.y, facing_angle(), TURN_DELTA)
