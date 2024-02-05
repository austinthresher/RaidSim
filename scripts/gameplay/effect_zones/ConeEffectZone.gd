class_name ConeEffectZone extends EffectZone

@export var radius : float = 1.0
@export var arc_degrees : float = 90

@onready var arc : float = deg_to_rad(arc_degrees)
@onready var shape : CollisionShape3D = $CollisionShape3D

func _ready():
    shape.shape.radius = radius
    snapshot_marker(
        MeshBuilder.arc(arc_degrees, radius),
        MeshBuilder.arc_outline(arc_degrees, radius))

func check_collision(area : Node3D):
    var v1 : Vector3 = area.global_position - global_position
    var v2 : Vector3 = -global_transform.basis.z
    var a : float = v1.angle_to(v2)
    if abs(a) < arc/2:
        apply(area.get_parent())
