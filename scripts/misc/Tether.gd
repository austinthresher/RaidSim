class_name Tether extends Node3D

## TetherConnector will set this in code if it's between two entities,
## otherwise set it in the inspector so that the Entity status can find
## the (non-Entity) Node it should tether to
@export var status : Status

## Where to draw the tether on the Y axis for for non-Entity objects
@export var tether_height : float = 0.0

var status_instance : StatusInstance = null
var other : Node3D = null

@onready var entity : Node3D = get_parent().get_parent()

func _ready():
    visible = false
    setup.call_deferred()

func setup():
    Events.event_signal.connect(_on_event)
    set_process(false)

func _on_event(ev_name : String, data : Dictionary):
    if ev_name != "connect_tether": return
    var other_status_instance : StatusInstance = data["status_instance"]
    if other_status_instance.entity == entity: return
    if other_status_instance.status.unique_name != status.unique_name: return
    other = other_status_instance.entity
    visible = true
    set_process(true)
    if other.has_method("find_status"):
        var other_status = other.find_status(status.unique_name)
        if other_status and other_status.visual_effect is Tether:
            other_status.visual_effect.other = self
            other_status.visual_effect.visible = false

var _t : float = 0
func _process(delta : float):
    _t += delta * 2
    if is_instance_valid(other) and (not other is Entity or other.alive):
        var offset = Vector3.UP * (other.height if other is Entity else tether_height)
        position.y = (entity.height if entity is Entity else tether_height)
        global_transform = global_transform.looking_at(other.global_position + offset)
        var dist : float = max(0.0, global_position.distance_to(other.global_position) - 0.1)
        global_basis.z = global_basis.z.normalized() * dist
        transform = transform.rotated_local(Vector3.FORWARD, _t)
        ## Scrolls texture on all children, might want to revisit this
        for c in get_children():
            if c is MeshInstance3D:
                var m : StandardMaterial3D = c.get_active_material(0)
                m.uv1_offset.x = -0.25 * _t * m.uv1_scale.x
                if m.next_pass:
                    m.next_pass.uv1_offset.x = -0.25 * _t * m.next_pass.uv1_scale.x
    else:
        queue_free()


