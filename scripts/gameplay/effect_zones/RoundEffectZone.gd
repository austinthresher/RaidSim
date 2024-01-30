class_name RoundEffectZone extends EffectZone

@export var radius : float = 0
@onready var shape : CollisionShape3D = $CollisionShape3D

func _ready():
    super()
    shape.shape.radius = radius
    snapshot_marker(
        MeshBuilder.circle(radius),
        MeshBuilder.circle_outline(radius))
