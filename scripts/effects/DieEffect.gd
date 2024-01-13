extends Effect
class_name DieEffect

func apply(target : Node3D, _source : Node3D):
	if target.has_method("die"):
		target.die()
