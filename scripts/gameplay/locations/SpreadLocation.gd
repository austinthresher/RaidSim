class_name SpreadLocation extends "PointLocation.gd"

@export var spread_distance: float = 5.0
@export var spread_from: String = "players"
@export var ignore_closest: bool = true
@export_range(0.001, 1.0, 0.001) var spread_response: float = 0.05
@export_range(0.001, 1.0, 0.001) var return_response: float = 0.05
@onready var rest_pos = position

var spread_offset : Vector3 = Vector3.ZERO
var claimed = null

var reparented := false
func _enter_tree() -> void:
    if not reparented:
        insert_between.call_deferred()

func insert_between():
    var between := Node3D.new()
    between.transform = transform
    transform = Transform3D.IDENTITY
    get_parent().add_child(between)
    reparented = true
    reparent(between, false)

func _physics_process(dt: float):
    if not reparented: return
    var ref_pos: Vector3 = get_parent().global_position
    var prox := Util.by_distance_to(ref_pos, Scene.nodes_in(spread_from))
    if ignore_closest:
        claimed = prox.pop_front()
    var offsets: Array[Vector3] = []
    for p in prox:
        var other := Util.pos(p)
        var dist := ref_pos.distance_to(other)
        if dist > spread_distance:
            continue
        offsets.append(ref_pos.direction_to(other) * (dist - spread_distance))
    if offsets:
        var total_off = offsets.reduce(func(a, b): return a+b, Vector3.ZERO) / offsets.size()
        global_position = global_position.lerp(ref_pos+total_off, spread_response)
    else:
        global_position = global_position.lerp(ref_pos, return_response)

