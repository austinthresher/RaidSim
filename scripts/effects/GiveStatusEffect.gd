class_name GiveStatusEffect extends Effect

@export var status : Status

func apply(target : Node3D, _source : Node3D):
    if target.has_method("add_status"):
        await wait_for_snapshot(target)
        if is_instance_valid(target):
            target.add_status(status)
