class_name DieEffect extends Effect

@export var cause_of_death : String = ""

func apply(target : Node3D, _source : Node3D):
	if target.has_method("die"):
		target.die(cause_of_death)
