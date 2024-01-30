class_name RectEffectZone extends EffectZone

@export var width : float = 2.0
@export var length : float = 10
@onready var shape : CollisionShape3D = $CollisionShape3D

func _ready():
    super()
    shape.shape.size.z = length
    shape.shape.size.x = width
    snapshot_marker(
        MeshBuilder.rect(length, width),
        MeshBuilder.rect_outline(length, width))
