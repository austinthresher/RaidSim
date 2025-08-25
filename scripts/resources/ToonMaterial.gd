#@tool
#class_name ToonMaterial
extends ShaderMaterial

const flat_shader = preload("res://shaders/flat.gdshader")
const line_art_shader = preload("res://shaders/line_art.gdshader")
#const inverse_hull_shader = preload("res://shaders/inverse_hull.gdshader")

var _initialized := false
func _setup():
    if _initialized: return
    _initialized = true
    shader = flat_shader

    #next_pass = ShaderMaterial.new()
    #next_pass.shader = inverse_hull_shader
    #next_pass.render_priority = render_priority

    #next_pass.next_pass = ShaderMaterial.new()
    #next_pass.next_pass.shader = line_art_shader
    #next_pass.next_pass.render_priority = render_priority + 1

    next_pass = ShaderMaterial.new()
    next_pass.shader = line_art_shader
    next_pass.render_priority = render_priority + 1

var flat : ShaderMaterial:
    get:
        _setup()
        return self

#var hull : ShaderMaterial:
#    get:
#        _setup()
#        return next_pass

var line_art : ShaderMaterial:
    get:
        _setup()
        return next_pass #.next_pass

const defaults : Dictionary = {
        "color": Color.WHITE,
        "shading_intensity": 0.1,
        "shading_exponent": 2.0,
        "before_low": 0.4,
        "before_high": 0.7,
        "after_low": 0.2,
        "after_high": 0.5,
        "texture": null,
        "uv_scale": Vector3.ONE,
        "uv_offset": Vector3.ZERO,
        "edge_low": 0.0,
        "edge_high": 1.0,
        "edge_intensity": 1.0,
        "line_color": Color.BLACK,
        #"hull_growth": 0.01,
        #"screen_offset": Vector3(0.0, 0.0, 0.01),
        #"hull_offset": Vector3(0.0, 0.01, 0.0),
        #"hull_scale": Vector3(0.1, 0.0, 0.1),
        #"hull_color": Color(0.0, 0.0, 0.0, 0.99),
    }

func _init():
    for k in defaults.keys():
        set(k, defaults[k])

func _property_can_revert(property):
    if property in defaults.keys():
        return true
    return false

func _property_get_revert(property):
    if property in defaults.keys():
        return defaults[property]
    return null

var flat_props: Array = []
var line_art_props: Array = []
#var hull_props: Array = []
func _populate_props():
    if flat_props.is_empty():
        flat_props = (flat_shader.get_shader_uniform_list()
            .filter(_filter_prop)
            .map(func(x): return StringName(x.name)))
    if line_art_props.is_empty():
        line_art_props = (line_art_shader.get_shader_uniform_list()
            .filter(_filter_prop)
            .map(func(x): return StringName(x.name)))
#    if hull_props.is_empty():
#        hull_props = (inverse_hull_shader.get_shader_uniform_list()
#            .filter(_filter_prop)
#            .map(func(x): return StringName(x.name)))

func _get(prop):
    _populate_props()
    if prop in flat_props:
        return flat.get_shader_parameter(prop)
    if prop in line_art_props:
        return line_art.get_shader_parameter(prop)
#    if prop in hull_props:
#        return hull.get_shader_parameter(prop)
    return null

func _set(prop, val):
    _populate_props()
    if prop == "render_priority":
#        hull.render_priority = val
        line_art.render_priority = val+1
        return false
    if prop in flat_props:
        flat.set_shader_parameter(prop, val)
        return true
    if prop in line_art_props:
        line_art.set_shader_parameter(prop, val)
        return true
 #   if prop in hull_props:
 #       hull.set_shader_parameter(prop, val)
 #       return true
    return false

func _filter_prop(p):
    if p.name.begins_with("resource_"):
        return false
    if p.name.begins_with("shader_parameter"):
        return false
    if p.name == "Shader Parameters":
        return false
    return true

func _get_property_list():
    var prop_table = {}
    for p in flat.shader.get_shader_uniform_list().filter(_filter_prop):
        p.usage |= PROPERTY_USAGE_EDITOR
        prop_table[p.name] = p
    for p in line_art.shader.get_shader_uniform_list().filter(_filter_prop):
        p.usage |= PROPERTY_USAGE_EDITOR
        prop_table[p.name] = p
#    for p in hull.shader.get_shader_uniform_list().filter(_filter_prop):
#        p.usage |= PROPERTY_USAGE_EDITOR
#        prop_table[p.name] = p
    var order = [
        "color", "shading_intensity", "shading_exponent",
        "before_low", "before_high", "after_low", "after_high",
        "texture", "uv_scale", "uv_offset",
        "edge_low", "edge_high", "edge_intensity", "line_color",
        #, "hull_growth", "hull_color", "hull_scale", "hull_offset", "screen_offset"
        ]
    for k in prop_table.keys():
        if not k in order:
            order.append(k)
    return order.map(func(x): return prop_table[x])

func _validate_property(property: Dictionary):
    match property.name:
        "shader", "next_pass":
            property.usage = PROPERTY_USAGE_NO_EDITOR
