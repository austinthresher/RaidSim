class_name EffectZone extends Area3D

const snapshot_material = preload("res://assets/materials/Snapshot.tres")
const snapshot_outline_material = preload("res://assets/materials/FlatUnshaded.tres")

## Set to 0 for single-frame snapshots, longer for puddles / etc
@export var duration : float = 0.0
@export var effects : Array[Effect] = []

@onready var remaining : float = duration
@onready var snapshot_preview = find_child("SnapshotPreview")

func _enter_tree():
    area_entered.connect(_on_area_entered)

func _ready():
    print(snapshot_preview)

func apply(c : Node3D):
    if not is_instance_valid(c):
        return
    for e in effects:
        e.apply(c, get_parent())

func _on_area_entered(area):
    if remaining >= 0 and check_collision(area):
        apply(area.get_parent())

func _physics_process(delta : float):
    if remaining > 0:
        remaining -= delta
    elif not is_instance_valid(snapshot_preview):
        call_deferred("queue_free")

## Override for shapes that need additional checks (donut / etc)
func check_collision(_other : Node3D) -> bool:
    return true

func snapshot_marker(fill : Mesh, outline : Mesh):
    #snapshot_preview.visible = Config.show_snapshots
    if is_instance_valid(snapshot_preview):
        snapshot_preview.fill_mesh = fill
        snapshot_preview.outline_mesh = outline

#func _add_marker(mi_fill : MeshInstance3D, mi_outline : MeshInstance3D):
    #mi_fill.set_surface_override_material(0, snapshot_material)
    #mi_outline.set_surface_override_material(0, snapshot_outline_material)
    #var node = Node3D.new()
    #node.translate(Vector3.UP * 0.01)
    #node.add_child(mi_fill)
    #node.add_child(mi_outline)
    #var timer = TimedFree.new()
    #timer.duration = Config.snapshot_display_time
    #node.add_child(timer)
    #get_parent().add_child(node)
    #node.global_position = get_parent().global_position
    #node.global_rotation = get_parent().global_rotation
