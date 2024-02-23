class_name RoundLocation extends Node3D

# Pick 8 locations inside this area so that bots don't stand on each other
@onready var slots : Array[Node3D] = [
    $Slot1, $Slot2, $Slot3, $Slot4, $Slot5, $Slot6, $Slot7, $Slot8
]

func ready():
    slots.shuffle()
