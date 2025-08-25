class_name DieIfStatusFoundEffect extends Effect

@export var status_unique_name : StringName
@export var cause_of_death : String = ""

func apply(target : Node3D, _source : Node3D):
    if target.has_method("die") and target.has_method("has_status"):
        if target.has_status(status_unique_name):
            await wait_for_snapshot(target)
            if is_instance_valid(target):
                target.die(cause_of_death)
