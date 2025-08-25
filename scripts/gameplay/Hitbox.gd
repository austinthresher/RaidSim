@tool
class_name Hitbox extends Area3D

enum Shape { CIRCLE, RECT, DONUT, ARC }
@export var shape : Shape:
    get:
        return shape
    set(val):
        if Engine.is_editor_hint():
            if shape != Shape.ARC and val == Shape.ARC:
                inner_radius = 0.0
            elif shape != Shape.DONUT and val == Shape.DONUT:
                inner_radius = max(2.0, inner_radius)
        shape = val
        notify_property_list_changed()
        _update_preview()

var mesh_preview : MeshInstance3D = null
var collision_shape : CollisionShape3D = null

@export_range(0.1, 100.0, 0.05) var radius: float = 5.0:
    get:
        return radius
    set(val):
        radius = abs(val)
        _update_preview()

@export_range(0.0, 100.0, 0.05) var inner_radius: float = 2.0:
    get:
        return inner_radius
    set(val):
        inner_radius = abs(val)
        _update_preview()

@export_range(0.0, 360.0, 1.0) var arc_angle : float = 90.0:
    get:
        return arc_angle
    set(val):
         arc_angle = abs(val)
         _update_preview()

@export_range(0.1, 100.0, 0.05) var length: float = 5.0:
    get:
        return length
    set(val):
        length = val
        _update_preview()

@export_range(0.1, 100.0, 0.05) var width: float = 1.0:
    get:
        return width
    set(val):
        width = val
        _update_preview()

enum Preview { SOLID, OUTLINE, NONE }
@export var editor_preview : Preview:
    get:
        return editor_preview
    set(val):
        editor_preview = val
        _update_preview()

func _build_mesh() -> Mesh:
    match shape:
        Shape.RECT:
            return MeshBuilder.rect(length, width)
        Shape.CIRCLE:
            return MeshBuilder.circle(radius)
        Shape.DONUT:
            return MeshBuilder.donut(radius, inner_radius)
        Shape.ARC:
            return MeshBuilder.arc(arc_angle, radius, inner_radius)
    push_warning("Unable to create a mesh- this should never happen!")
    return null

func _build_mesh_outline() -> Mesh:
    match shape:
        Shape.RECT:
            return MeshBuilder.rect_outline(length, width)
        Shape.CIRCLE:
            return MeshBuilder.circle_outline(radius)
        Shape.DONUT:
            return MeshBuilder.donut_outline(radius, inner_radius)
        Shape.ARC:
            return MeshBuilder.arc_outline(arc_angle, radius, inner_radius)
    push_warning("Unable to create a mesh- this should never happen!")
    return null

func _update_preview():
    if not Engine.is_editor_hint(): return
    _add_collision_shape()
    if mesh_preview == null:
        mesh_preview = MeshInstance3D.new()
        add_child(mesh_preview)
    if editor_preview == Preview.NONE:
        mesh_preview.visible = false
        return
    mesh_preview.visible = true
    if editor_preview == Preview.SOLID:
        mesh_preview.mesh = _build_mesh()
        var mat = load("res://assets/materials/editor_effect_zone.tres")
        mesh_preview.set_surface_override_material(0, mat)
    else:
        mesh_preview.mesh = _build_mesh_outline()
        var mat = load("res://assets/materials/flat_unshaded.tres")
        mesh_preview.set_surface_override_material(0, mat)

func _add_collision_shape() -> void:
    if collision_shape == null:
        collision_shape = CollisionShape3D.new()
        add_child(collision_shape)
    collision_shape.shape = _build_mesh().create_convex_shape()


func _enter_tree() -> void:
    _update_preview.call_deferred()
    if not Engine.is_editor_hint():
        _add_collision_shape.call_deferred()

func _validate_property(property: Dictionary):
    if property.name == "radius" and shape == Shape.RECT:
        property.usage = PROPERTY_USAGE_NO_EDITOR
    if property.name in ["length", "width"] and shape != Shape.RECT:
        property.usage = PROPERTY_USAGE_NO_EDITOR
    if property.name == "arc_angle" and shape != Shape.ARC:
        property.usage = PROPERTY_USAGE_NO_EDITOR
    if property.name == "inner_radius" and shape not in [Shape.DONUT, Shape.ARC]:
        property.usage = PROPERTY_USAGE_NO_EDITOR

