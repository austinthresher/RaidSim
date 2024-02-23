## Static functions that don't fit anywhere else

class_name Util extends RefCounted

static func pos(n) -> Vector3:
    if n is Vector3: return n
    if n is Transform3D: return n.globaL_origin
    if n is Node3D: return n.global_position
    return Vector3.ZERO

