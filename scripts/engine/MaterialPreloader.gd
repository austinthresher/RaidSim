class_name MaterialPreloader extends Node3D

@export var materials : Array[Material] = []
@export var particle_meshes : Array[Mesh] = []
var _stash := []

func _ready():
    _add_to_scene.call_deferred()

func _process(_dt : float):
    var c := get_viewport().get_camera_3d()
    if c:
        var t := c.global_transform.translated_local(Vector3.FORWARD)
        global_position = t.origin
    else:
        return
    set_process(false)
    for n in range(5):
        await RenderingServer.frame_post_draw
    for child in _stash:
        remove_child(child)


func _add_mesh_instance(m : Material, x : float) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    mi.mesh = PlaneMesh.new()
    mi.set_surface_override_material(0, m)
    add_child(mi)
    mi.position.x = x
    mi.scale = Vector3.ONE * 0.01
    return mi

func _add_to_scene():
    var x := 0.0
    for m in materials:
        var mi := _add_mesh_instance(m, x)
        if mi.get_active_material(0).get_local_scene():
            mi = _add_mesh_instance(m.duplicate(true), x + 0.005)
            mi.get_active_material(0).albedo_color = Color.RED
        x += 0.01

    for m in particle_meshes:
        var pe := CPUParticles3D.new()
        pe.one_shot = true
        pe.lifetime = 0.1
        pe.amount = 1
        pe.mesh = m
        pe.scale_amount_min = 0.01
        pe.scale_amount_max = 0.01
        add_child(pe)
        pe.position.x = x
        pe.scale = Vector3.ONE * 0.1
        pe.emitting = true
        x += 0.01

    _stash = get_children().duplicate()



