extends "TetherConnector.gd"

func removed(c : Character, si : StatusInstance):
    var distance : float = si.status.get_meta("distance", 10.0)
    var cause_of_death : String = si.status.get_meta("cause_of_death", "")
    var fail_if_near : bool = si.status.get_meta("fail_if_near", false)
    var n = si.tethered_to.entity if si.tethered_to is StatusInstance else si.tethered_to
    if n is Node3D:
        var d = n.global_position.distance_to(c.global_position)
        if (fail_if_near and d < distance) or (not fail_if_near and d > distance):
            c.die(cause_of_death)
    super(c, si)
