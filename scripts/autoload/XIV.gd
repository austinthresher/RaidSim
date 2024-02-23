## Misc constants / types / etc related to the sim
## Note: Autoload is configured to name the instance "Game"
class_name XIV extends Node

const JOB_MODELS : Array[PackedScene] = [
    preload("res://scenes/common/jobs/JobWAR.tscn"),
    preload("res://scenes/common/jobs/JobDRK.tscn"),
    preload("res://scenes/common/jobs/JobAST.tscn"),
    preload("res://scenes/common/jobs/JobSGE.tscn"),
    preload("res://scenes/common/jobs/JobMNK.tscn"),
    preload("res://scenes/common/jobs/JobNIN.tscn"),
    preload("res://scenes/common/jobs/JobMCH.tscn"),
    preload("res://scenes/common/jobs/JobBLM.tscn"),
]

enum DamageType { PHYS, MAGIC, TRUE }

enum Group { G1, G2 }
enum Role { TANK, HEALER, MELEE, RANGED, ENEMY }
const ROLE_GROUPS : Array[Array] = [
    ["tank", "support", "melee"],
    ["healer", "support", "ranged"],
    ["melee", "dps"],
    ["ranged", "dps"]
]
const THMR_PRIO : Array[Array] = [ [0, 1], [2, 3], [4, 5], [6, 7] ]

func enemy_add(letter : String, enemy) -> void:
    Events.notify("enemy_added", {enemy=enemy, letter=letter})

func enemy_cast(letter : String, cast_name : String, duration : float):
    Events.notify("enemy_cast", {letter=letter, name=cast_name, duration=duration})

func target_proximity(from : Node3D) -> Array[Node3D]:
    var proximity = func(a, b):
        return (a.global_position.distance_to(from.global_position)
                < b.global_position.distance_to(from.global_position))
    var targets : Array[Node3D] = []
    for c in Scene.nodes_in("players"):
        if not c.alive: continue
        targets.append(c)
    targets.sort_custom(proximity)
    return targets
