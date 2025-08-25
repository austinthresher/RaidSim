## Static functions that don't fit anywhere else

class_name Util extends RefCounted

static func pos(n) -> Vector3:
    if n is Vector3: return n
    if n is Transform3D: return n.globaL_origin
    if n is Node3D: return n.global_position
    return Vector3.ZERO

## Returns items sorted by nearest to farthest from target
static func by_distance_to(target, items: Array) -> Array:
    var to := pos(target)
    var dist_to_target = func(x):
        return [to.distance_to(pos(x)), x]
    var distances := items.map(dist_to_target)
    distances.sort_custom(func(a, b): return a[0] < b[0])
    return distances.map(func(x): return x[1])

static func closest_to(target, items: Array):
    return by_distance_to(target, items)[0]
