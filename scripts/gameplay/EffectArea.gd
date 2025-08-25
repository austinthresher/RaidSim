@tool
class_name EffectArea extends Hitbox

const SnapshotPreview = preload("res://scenes/gameplay/SnapshotPreview.tscn")

## Set to 0 for single-frame snapshots, longer for puddles / etc
@export var duration: float = 0.0
@export var effects: Array[Effect] = []

@onready var remaining: float = duration
var snapshot_preview = null
var in_puddle: Array = []

func _ready():
    if Engine.is_editor_hint(): return
    area_entered.connect(_on_area_entered)
    area_exited.connect(_on_area_exited)
    snapshot_marker.call_deferred()

func apply(c : Node3D):
    if Engine.is_editor_hint(): return
    if not is_instance_valid(c):
        return
    for e in effects:
        if e:
            e.apply(c, get_parent())

func _on_area_entered(area):
    if Engine.is_editor_hint(): return
    in_puddle.append(area)
    apply(area.get_parent())

func _on_area_exited(area):
    if Engine.is_editor_hint(): return
    var idx = in_puddle.find(area)
    if idx >= 0:
        in_puddle.remove_at(idx)

var puddle_timer := 0.25
var at_least_one_tick = false
func _physics_process(delta : float):
    if Engine.is_editor_hint(): return
    if remaining >= 0 and at_least_one_tick:
        remaining -= delta
        puddle_timer -= delta
        if puddle_timer <= 0:
            puddle_timer = 0.25
            for a in in_puddle:
                apply(a.get_parent())
        return
    if not is_instance_valid(snapshot_preview) and at_least_one_tick:
        call_deferred("queue_free")
    at_least_one_tick = true

func snapshot_marker():
    if Engine.is_editor_hint(): return
    snapshot_preview = SnapshotPreview.instantiate()
    add_child(snapshot_preview)
    snapshot_preview.set_deferred("fill_mesh", _build_mesh())
    snapshot_preview.set_deferred("outline_mesh", _build_mesh_outline())
