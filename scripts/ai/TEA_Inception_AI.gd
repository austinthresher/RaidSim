extends Node3D

@onready var character : Character = get_parent()
@onready var control : BotHighLevelController = character.find_child("BotHighLevelController")

var alex_north := false

static var remaining_crystal_slots = []
static var remaining_orb_slots = {"West": [], "East": []}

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

func on_event(ev_name : String, _data : Dictionary):
    match ev_name:
        "inception_alex_north":
            alex_north = true
        "inception_alex_south":
            alex_north = false

func find_orb_pos():
    const prepos_time := 8.0
    await Scene.delay(0.2)
    for o in Scene.nodes_in("orb"):
        if o.following == character:
            var flip = o.global_position.x < 0
            if not alex_north: flip = not flip
            var side = "West" if not flip else "East"
            control.follow(node(side+"PrePos"), prepos_time)
            control.path([node(side+"Upper"), remaining_orb_slots[side].pop_front()])
            control.wait_for_status("heavy")
            control.sprint()
            control.path([node(side+"Lower"), node(side+"Upper")])
            control.follow(node("NorthSafe"), 8.0)
            return


func on_status_added(si : StatusInstance):
    match si.status.unique_name:
        "orb_tether1", "orb_tether2", "orb_tether3", "orb_tether4":
            control.wait(randf() + 0.5)
            find_orb_pos.call_deferred()
        "judgement_crystal":
            var t = randf()
            control.wait(1.0 + t)
            control.follow(remaining_crystal_slots.pop_front(), 7.0 + (1.0 - t))
            control.sprint()
            control.wait(0.5 + randf()*0.5)
            control.follow(node("NorthSafe"), 8.0)
