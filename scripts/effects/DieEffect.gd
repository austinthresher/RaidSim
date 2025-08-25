class_name DieEffect extends Effect

@export var cause_of_death : String = ""

func apply(target : Node3D, _source : Node3D):
    if target.has_method("die"):
        await wait_for_snapshot(target)
        if is_instance_valid(target):
            target.die(cause_of_death)
