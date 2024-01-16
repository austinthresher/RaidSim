extends Node

# Static utility functions that I haven't found a better place for

static func direction(from : Node3D, to : Node3D) -> Quaternion:
    var t : Transform3D = from.transform.looking_at(to.global_position)
    return t.basis.get_rotation_quaternion()
