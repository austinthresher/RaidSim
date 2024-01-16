class_name GiveStatusEffect extends Effect

@export var status : Status

func apply(target : Node3D, _source : Node3D):
    if target.has_method("add_status"):
        target.add_status(status)
