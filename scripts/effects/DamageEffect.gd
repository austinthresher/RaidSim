class_name DamageEffect extends Effect

@export var damage : int = 20000
@export var type : XIV.DamageType = XIV.DamageType.PHYS
## Comma separated list of tags, for fire / pierce / etc vuln
@export var tags : String = ""
@export var source_name : String = ""

func apply(target : Node3D, _source : Node3D):
    if target.has_method("take_damage") and target.has_method("has_status"):
        var mult := 1
        if type == XIV.DamageType.PHYS and target.has_status("phys_vuln"):
            mult *= 10
        if type == XIV.DamageType.MAGIC and target.has_status("magic_vuln"):
            mult *= 10
        if target.has_status("vuln_up"):
            mult *= 10
        for s in tags.split(","):
            s = s.strip_edges()
            if target.has_status(s):
                mult *= 10
        var potency := mult * damage
        await wait_for_snapshot(target)
        if is_instance_valid(target):
            target.take_damage(potency, source_name)
