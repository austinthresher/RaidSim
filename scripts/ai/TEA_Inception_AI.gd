extends Node3D

@onready var character : Character = get_parent()
@onready var control : BotHighLevelController = character.find_child("BotHighLevelController")

var alex_north := false

static var remaining_crystal_slots = []
static var remaining_orb_slots = {"West": [], "East": []}

var bait_cc = false
var poi: Node3D = null
func node(node_name: String) -> Node3D:
    if poi == null:
        poi = get_tree().root.find_child("PointsOfInterest", true, false)
    var n = poi.find_child(node_name, true, false)
    if n == null:
        return get_tree().root.find_child(node_name, true, false)
    return n

func _ready():
    character.status_added.connect(on_status_added)
    Events.event_signal.connect(on_event)
    initial_movement.call_deferred()
    remaining_crystal_slots = [
        node("CrystalDrop1"),
        node("CrystalDrop2"),
        node("CrystalDrop3"),
        node("CrystalDrop4")
    ]
    remaining_orb_slots["West"] = [
        node("WestUpper"),
        node("WestLower"),
    ]
    remaining_orb_slots["East"] = [
        node("EastUpper"),
        node("EastLower"),
    ]

func initial_movement():
    control.spread(2.0, 1.0)

var shatter_count = 0
func on_event(ev_name : String, data : Dictionary):
    match ev_name:
        "inception_alex_north":
            alex_north = true
        "inception_alex_south":
            alex_north = false
        "sacrament":
            control.behavior_queue.clear()
            control.wait(1.0)
            if bait_cc:
                control.goto(node("WBait"))
            elif character.role == XIV.Role.HEALER:
                if character.group == XIV.Group.G1:
                    control.goto(node("NBait"))
                    control.wait_for_event("super_jump")
                    control.goto(node("EndPos"))
                else:
                    control.goto(node("SBait"))
                    control.wait_for_event("super_jump")
                    control.goto(node("EndPos"))
            elif character.role == XIV.Role.TANK and character.group == XIV.Group.G2:
                control.goto(node("SJBait"))
                control.wait_for_event("super_jump")
                control.wait(1.0)
                control.goto(node("EndPos"))
            else:
                control.goto(node("OneMarker"))
                control.wait_for_event("super_jump")
                control.goto(node("EndPos"))
        "shatter":
            if character.role == XIV.Role.TANK:
                shatter_count += 1
                if shatter_count == 2:
                    control.sprint()
                    control.immediately()
                if shatter_count != 4: return
                control.behavior_queue.clear()
                if character.group == XIV.Group.G1:
                    first_bait()
                else:
                    second_bait()
        "heart_moving":
            if character.has_status("shared_sentence"):
                control.behavior_queue.clear()
                control.wait(0.5)
                control.goto(node("WestLower"))


func post_flarethrower():
    control.goto(node("HeartGatherSouth" if alex_north else "HeartGatherNorth"))
    control.wait_for_event("heart_moving")
    control.wait(0.5)
    if character.role == XIV.Role.TANK or character.has_status("shared_sentence"):
        control.goto(node("WestLower"))
    else:
        control.goto(node("EastLower"))

func first_bait():
    var bait_side = "South" if alex_north else "North"
    control.goto(node("FirstFlareBait" + bait_side))
    control.wait_for_status("fire_resist_down")
    control.wait(0.5)
    control.goto(node("FirstFlareBaitDisengage" + bait_side))
    control.wait(1.0)
    post_flarethrower()

func second_bait():
    var bait_side = "South" if alex_north else "North"
    control.goto(node("TankFlarePrePos"))
    control.wait_for_event("bj_used_flarethrower")
    control.goto(node("SecondFlareBait" + bait_side))
    control.wait_for_status("fire_resist_down")
    control.wait(0.5)
    control.goto(node("FirstFlareBaitDisengage" + bait_side))
    post_flarethrower()

# FIXME: Verify positioning is still OK here
func bait_flarethrower():
    var safe_side = "North" if alex_north else "South"
    # This will continue from the "shatter" event
    control.path([node("TankCrossSafe"), node("TankFlarePrePos")], 0.5)
    control.goto(node("TankFlarePrePos"))

func non_tank_flarethrower():
    var safe_side = "North" if alex_north else "South"
    control.goto(node("NorthSafe"))
    control.wait_for_event("shatter", 4)
    control.wait_for_event("flarethrower_preposition")
    control.goto(node("FlareParty1" + safe_side))
    control.wait_for_event("bj_used_flarethrower", 2)
    control.goto(node("FlareParty2" + safe_side))
    post_flarethrower()

func find_orb_pos():
    await Scene.delay(0.2)
    for o in Scene.nodes_in("orb"):
        if o.following == character:
            var flip = o.global_position.x < 0
            if not alex_north: flip = not flip
            var side = "West" if not flip else "East"
            control.goto(node(side+"PrePos"))
            control.wait(2.25)
            control.goto(node(side+"Upper"))
            control.goto(remaining_orb_slots[side].pop_front())
            control.wait_for_status("heavy")
            if character.role != XIV.Role.TANK:
                control.sprint()
                control.path([node(side+"Lower"), node(side+"Upper"), node(side+"PrePos")])
                non_tank_flarethrower()
            else:
                bait_flarethrower()
            return


func on_status_added(si : StatusInstance):
    match si.status.unique_name:
        "orb_tether1", "orb_tether2", "orb_tether3", "orb_tether4":
            control.wait(randf() + 0.5)
            find_orb_pos.call_deferred()
        "judgement_crystal":
            var t = randf()
            control.wait(1.0 + t)
            control.slots("judgement", "crystal_spots", 11.0 + (1.0-t))
            if character.role != XIV.Role.TANK:
                control.sprint()
                control.wait(0.5 + randf()*0.5)
                non_tank_flarethrower()
            else:
                control.wait(1.0)
                bait_flarethrower()
        "restraining_order":
            if character.role != XIV.Role.TANK:
                bait_cc = true
