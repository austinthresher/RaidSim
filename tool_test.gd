@tool
extends Node3D

enum Shape { CIRCLE, RECT, DONUT, ARC }
@export var shape : Shape:
    get:
        return shape
    set(val):
        if shape != Shape.ARC and val == Shape.ARC:
            inner_radius = 0.0
        elif shape != Shape.DONUT and val == Shape.DONUT:
            inner_radius = max(2.0, inner_radius)
        shape = val
        notify_property_list_changed()
        _update_preview()

var mesh_preview : MeshInstance3D = null

@export_range(0.1, 50.0, 0.05) var radius: float = 5.0:
    get:
        return radius
    set(val):
        radius = abs(val)
        _update_preview()

@export_range(0.1, 50.0, 0.05) var inner_radius: float = 2.0:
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

@export_range(0.1, 50.0, 0.05) var length: float = 5.0:
    get:
        return length
    set(val):
        length = val
        _update_preview()

@export_range(0.1, 50.0, 0.05) var width: float = 1.0:
    get:
        return width
    set(val):
        width = val
        _update_preview()

func _update_preview():
    if mesh_preview == null:
        mesh_preview = MeshInstance3D.new()
        add_child(mesh_preview)
    match shape:
        Shape.RECT:
            mesh_preview.mesh = MeshBuilder.rect(length, width)
        Shape.CIRCLE:
            mesh_preview.mesh = MeshBuilder.circle(radius)
        Shape.DONUT:
            mesh_preview.mesh = MeshBuilder.donut(radius, inner_radius)
        Shape.ARC:
            mesh_preview.mesh = MeshBuilder.arc(arc_angle, radius, inner_radius)
    var mat = load("res://assets/materials/editor_effect_zone.tres")
    if mat != null:
        mesh_preview.set_surface_override_material(0, mat)

func _validate_property(property: Dictionary):
    if property.name == "radius" and shape == Shape.RECT:
        property.usage = PROPERTY_USAGE_NO_EDITOR
    if property.name in ["length", "width"] and shape != Shape.RECT:
        property.usage = PROPERTY_USAGE_NO_EDITOR
    if property.name == "arc_angle" and shape != Shape.ARC:
        property.usage = PROPERTY_USAGE_NO_EDITOR
    if property.name == "inner_radius" and shape not in [Shape.DONUT, Shape.ARC]:
        property.usage = PROPERTY_USAGE_NO_EDITOR
