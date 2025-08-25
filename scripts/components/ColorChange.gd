class_name ColorChange extends Node3D

const flat_material = preload("res://assets/materials/flat_unshaded.tres")

@export var duration : float = 1.0
@export var time_gradient : Gradient
@export var blend_mode : BaseMaterial3D.BlendMode = BaseMaterial3D.BlendMode.BLEND_MODE_MIX
@export var cull_mode : BaseMaterial3D.CullMode = BaseMaterial3D.CullMode.CULL_BACK
## Set to a non-zero number to override existing render priorities
@export var render_priority : int = 0

var progress : float = 0.0
var materials : Array = []
var stopped := false

func _ready():
    if time_gradient:
        for c in get_children():
            if c is Node3D:
                _setup_tweens(c)

func _setup_tweens(c : Node3D):
    for cc in c.get_children():
        if cc is Node3D:
            _setup_tweens(cc)
    if c is MeshInstance3D:
        var mi : MeshInstance3D = c # for autocomplete / type checking
        var m : StandardMaterial3D = mi.get_active_material(0)
        if m == null:
            m = flat_material #.duplicate()
            mi.set_surface_override_material(0, m)
        if time_gradient != null:
            if not m in materials:
                m.albedo_color = time_gradient.sample(0.0)
                m.blend_mode = blend_mode
                m.cull_mode = cull_mode
                materials.append(m)

func _process(delta : float):
    if not stopped:
        progress += delta
    else:
        progress = duration
    var c : float = progress / duration
    for m in materials:
        m.albedo_color = time_gradient.sample(c)
    if progress >= duration:
        stopped = true
    # TODO: Should we disable processing here? Allow restarting? Loop?
