class_name Character extends Entity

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

var role : XIV.Role
var group : XIV.Group  # Light party

const walk_speed : float = DEFAULT_SPEED
const sprint_speed : float = walk_speed * 1.30
const walk_anim_scale : float = 1.25
const sprint_anim_scale : float = 1.75

# only used for Time Stop
var frozen : bool = false

# TODO: Make a modular ability system instead of hard-coding these
const SPRINT_RECAST : float = 60.0
const ARMS_LENGTH_RECAST : float = 120.0
var sprint_cooldown : float = 0.0
var arms_length_cooldown : float = 0.0

var animation : AnimationTree
const ANIM_DELTA = 0.2

const sprint_status = preload("res://resources/statuses/SprintStatus.tres")
const arms_length_status = preload("res://resources/statuses/ArmsLengthStatus.tres")

## Unused right now, might try to correctly rotate body later
var skeleton : Skeleton3D
var leg_pivot : int
var body_pivot : int



var thmr_prio : int:
    get:
        return XIV.THMR_PRIO[role][group]

var role_to_nameplate : Array[Nameplate.Style] = [
    Nameplate.Style.TANK, Nameplate.Style.HEALER,
    Nameplate.Style.DPS, Nameplate.Style.DPS
]

func initialize(ch_name : String, job_model : PackedScene, ch_role : XIV.Role, ch_group : XIV.Group):
    name = ch_name
    display_name = ch_name
    role = ch_role
    group = ch_group
    height = 0.75
    self.entity_setup.emit(display_name, role_to_nameplate[ch_role])
    var m = job_model.instantiate()
    max_hp = 15000 if role == XIV.Role.TANK else 10000
    hp = max_hp
    set_meta("sprinting", false)
    model = m.find_child("Body")
    animation = m.find_child("AnimationTree")
    skeleton = m.find_child("Skeleton3D", true, false)
    leg_pivot = skeleton.find_bone("Torso")
    body_pivot = skeleton.find_bone("Bone")
    add_child(m)
    self.died.connect(_on_died)
    for g in XIV.ROLE_GROUPS[role]:
        add_to_group(g)

func use_sprint():
    if sprint_cooldown == 0.0 and alive:
        sprint_cooldown = SPRINT_RECAST
        add_status(sprint_status)

func use_arms_length():
    if arms_length_cooldown == 0.0 and alive:
        arms_length_cooldown = ARMS_LENGTH_RECAST
        add_status(arms_length_status)

func get_speed() -> float:
    return sprint_speed if get_meta("sprinting", false) else walk_speed

func _update_cooldowns(delta : float) -> void:
    if sprint_cooldown > 0.0: sprint_cooldown -= delta
    else: sprint_cooldown = 0.0
    if arms_length_cooldown > 0.0: arms_length_cooldown -= delta
    else: arms_length_cooldown = 0.0

func take_damage(potency: float, source: String = ""):
    if role == XIV.Role.TANK:
        potency *= 0.8
    super(potency, source)

var regen_timer := 0.0
func update(delta: float) -> void:
    if frozen:
        # This keeps us rooted in place
        knockback_timer = 0.01
        knockback_velocity = Vector2.ZERO
        animation.active = false
        animation.process_mode = Node.PROCESS_MODE_DISABLED
        return
    else:
        animation.active = true
        animation.process_mode = Node.PROCESS_MODE_INHERIT

    if hp < max_hp:
        regen_timer -= delta
        if regen_timer <= 0:
            heal(int(max_hp * 0.1))
            regen_timer = 3.0
    else:
        regen_timer = 3.0

    _update_cooldowns(delta)

    if move_dir == Vector2.ZERO or not get_meta("sprinting", false) or not alive:
        model.rotation.x = lerp(model.rotation.x, 0.0, TURN_DELTA)

    if not alive:
        animation.set("parameters/KnockbackBlend/blend_amount", 0.0)
        animation.set("parameters/DeathBlend/blend_amount", 1.0)
        return

    if in_knockback():
        animation.set("parameters/KnockbackBlend/blend_amount", min(1.0, knockback_velocity.length() / 1.0))
    elif move_dir:
        move_tween = lerp(move_tween, 1.0, ANIM_DELTA)
        if get_meta("sprinting", false):
            animation.set("parameters/TimeScale/scale", sprint_anim_scale)
            model.rotation.x = lerp(model.rotation.x, 0.2, TURN_DELTA)
        else:
            animation.set("parameters/TimeScale/scale", walk_anim_scale)
    else:
        move_tween = lerp(move_tween, 0.0, ANIM_DELTA)
    animation.set("parameters/MoveBlend/blend_amount", move_tween)

func _on_died():
    animation.set("parameters/DeathSeek/seek_request", 0.0)
