class_name RoundEffectZone extends EffectZone

@export var radius : float = 0
@onready var shape : CollisionShape3D = $CollisionShape3D

func _ready():
    shape.shape.radius = radius
    snapshot_marker(
        MeshBuilder.circle(radius),
        MeshBuilder.circle_outline(radius))
