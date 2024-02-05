class_name Preloader extends Node3D

@export var materials : Array[Material] = []
@export var meshes : Array[Mesh] = []
func _ready():
    _add_to_scene.call_deferred()

var _stash := []

func _process(_dt : float):
    var c := get_viewport().get_camera_3d()
    if c:
        var t := c.global_transform.translated_local(Vector3.FORWARD)
        global_position = t.origin
    await Scene.for_frames(3)
    _stash = get_children().duplicate()
    for child in _stash:
        remove_child(child)
    set_process(false)


func _add_to_scene():
    var x := 0.0
    for m in materials:
        var mi := MeshInstance3D.new()
        mi.mesh = PlaneMesh.new()
        mi.set_surface_override_material(0, m)
        add_child(mi)
        mi.position.x = x
        mi.scale = Vector3.ONE * 0.01
        x += 0.01

    for m in meshes:
        var pe := CPUParticles3D.new()
        #pe.one_shot = true
        pe.lifetime = 0.01
        pe.amount = 1
        pe.mesh = m
        pe.scale_amount_min = 0.01
        pe.scale_amount_max = 0.01
        add_child(pe)
        pe.position.x = x
        pe.scale = Vector3.ONE * 0.01
        pe.emitting = true
        x += 0.01



