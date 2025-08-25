extends Effect
class_name KnockbackEffect

enum KnockbackType { RELATIVE, DIRECTIONAL }

@export var type : KnockbackType = KnockbackType.RELATIVE
@export var strength : float = 10.0
@export var duration : float = 1.0
@export var can_resist : bool = true

func apply(target : Node3D, source : Node3D):
    if target.has_method("knockback"):
        var dir : Vector3
        if type == KnockbackType.RELATIVE:
            dir = source.global_position.direction_to(target.global_position)
        else:
            dir = -source.global_transform.basis.z
        if not target.get_meta("knockback_resist", false) or not can_resist:
            await wait_for_snapshot(target)
            if is_instance_valid(target):
                target.knockback(Vector2(dir.x, dir.z) * strength, duration)
