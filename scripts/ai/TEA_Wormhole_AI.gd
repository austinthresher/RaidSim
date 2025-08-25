extends Node3D

@onready var character : Character = get_parent()
@onready var control : BotHighLevelController = character.find_child("BotHighLevelController")

var lc_number : int
var bj_14 : bool
var wormhole_nesw : bool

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

func initial_movement():
    control.goto(node("NumberSpread"))

func on_event(ev_name : String, _data : Dictionary):
    match ev_name:
        "bj14": bj_14 = true
        "bj23": bj_14 = false
        "wormhole_nesw": wormhole_nesw = true
        "wormhole_nwse": wormhole_nesw = false
        "enums":
            await Scene.delay(1.0)
            control.wait(randf() * 0.5)
            match character.role:
                XIV.Role.HEALER: control.follow(node("HealerEnum"), 5.0)
                XIV.Role.TANK: control.follow(node("TankEnum"), 5.0)
                _:
                    control.goto(node("NumberSpread"))
                    control.spread(6.5, 5.0)


func got_lc_number():
    const wormhole_spawn_delay = 5.0
    control.wait(0.33 + randf() * 0.5)
    match lc_number:
        1:
            control.goto(node("OddN"))
            control.wait(0.5)
            control.arms_length()
            await Scene.delay(wormhole_spawn_delay)
            control.wait_for_event("wormhole_soak", 2)
            control.goto(node("NW5"))
            control.wait_for_event("wormhole_soak", 4)
            if wormhole_nesw: control.goto(node("WormholeSW"))
            else: control.goto(node("WormholeNW"))
            control.wait_for_event("wormhole_soak", 6)
            control.goto(node("NumberSpread"))

        2:
            control.goto(node("EvenN"))
            control.wait(1.0)
            control.arms_length()
            await Scene.delay(wormhole_spawn_delay)
            control.wait_for_event("wormhole_soak", 2)
            control.goto(node("NE6"))
            control.wait_for_event("wormhole_soak", 4)
            if wormhole_nesw: control.goto(node("WormholeNE"))
            else: control.goto(node("WormholeSE"))
            control.wait_for_event("wormhole_soak", 6)
            control.goto(node("NumberSpread"))
        3:
            if bj_14:
                control.goto(node("OddS"))
                control.wait_for_event("super_jump")
                control.arms_length()
                control.wait(0.7)
            else:
                control.goto(node("OddSJump"))
                control.wait_for_event("super_jump")
                control.arms_length()
                control.wait(0.5)
                control.goto(node("OddS"))
            control.wait_for_status(&"phys_vuln")
            control.wait(0.1 + randf() * 0.4)
            control.goto(node("OddSSacrament"))
            control.goto(node("SW5"))
            control.wait_for_event("wormhole_soak", 4)
            control.goto(node("OddWait"))
            control.wait_for_event("wormhole_soak", 6)
            control.goto(node("NumberSpread"))
        4:
            if not bj_14:
                control.goto(node("EvenS"))
                control.wait_for_event("super_jump")
                control.wait(0.7)
            else:
                control.goto(node("EvenSJump"))
                control.wait_for_event("super_jump")
                control.wait(0.5)
                control.goto(node("EvenS"))
            control.wait(1.0)
            control.arms_length()
            control.wait_for_status(&"phys_vuln")
            control.wait(0.1 + randf() * 0.4)
            control.goto(node("EvenSSacrament"))
            control.goto(node("SE6"))
            control.wait_for_event("wormhole_soak", 4)
            control.goto(node("EvenWait"))
            control.wait_for_event("wormhole_soak", 6)
            control.goto(node("NumberSpread"))
        5:
            control.goto(node("OddChakramSafe"))
            control.wait_for_event("chakrams")
            await Scene.delay(wormhole_spawn_delay)
            if wormhole_nesw: control.goto(node("SW5"))
            else: control.goto(node("NW5"))
            control.wait(1.0)
            control.sprint()
            control.wait_for_event("wormhole_soak", 2)
            control.arms_length()
            control.goto(node("OddN"))
            control.wait_for_status(&"phys_vuln")
            control.wait(0.1 + randf() * 0.4)
            control.goto(node("OddWait"))
            control.wait_for_event("wormhole_soak", 6)
            control.goto(node("NumberSpread"))
        6:
            control.goto(node("EvenChakramSafe"))
            control.wait_for_event("chakrams")
            await Scene.delay(wormhole_spawn_delay)
            if wormhole_nesw: control.goto(node("NE6"))
            else: control.goto(node("SE6"))
            control.wait(1.0)
            control.sprint()
            control.wait_for_event("wormhole_soak", 2)
            control.goto(node("EvenN"))
            control.arms_length()
            control.wait_for_status(&"phys_vuln")
            control.wait(0.1 + randf() * 0.4)
            control.goto(node("EvenWait"))
            control.wait_for_event("wormhole_soak", 6)
            control.goto(node("NumberSpread"))
        7:
            control.goto(node("OddChakramSafe"))
            control.wait_for_event("chakrams")
            await Scene.delay(wormhole_spawn_delay)
            if wormhole_nesw: control.goto(node("NW5"))
            else: control.goto(node("SW5"))
            control.wait_for_event("wormhole_soak", 2)
            if wormhole_nesw: control.goto(node("SW7"))
            else: control.goto(node("NW7"))
            control.wait(2.0)
            control.sprint()
            control.wait_for_event("wormhole_soak", 4)
            control.arms_length()
            control.goto(node("OddS"))
            control.wait_for_event("wormhole_soak", 6)
            control.wait(1.0 + randf())
            control.goto(node("NumberSpread"))
        8:
            control.goto(node("EvenChakramSafe"))
            control.goto(node("EvenChakramSafe"))
            control.wait_for_event("chakrams")
            await Scene.delay(wormhole_spawn_delay)
            if wormhole_nesw: control.goto(node("SE6"))
            else: control.goto(node("NE6"))
            control.wait_for_event("wormhole_soak", 2)
            if wormhole_nesw: control.goto(node("NE8"))
            else: control.goto(node("SE8"))
            control.wait(2.0)
            control.sprint()
            control.wait_for_event("wormhole_soak", 4)
            control.goto(node("EvenS"))
            control.arms_length()
            control.wait_for_event("wormhole_soak", 6)
            control.wait(1.0 + randf())
            control.goto(node("NumberSpread"))

func on_status_added(si : StatusInstance):
    if si.status.unique_name.begins_with("limitcut"):
        lc_number = si.visual_effect.number
        got_lc_number()
        return
    if si.status.unique_name == &"enumeration":
        character.add_to_group("enum_player")
        await Scene.delay(1.0)
        control.behavior_queue.clear()
        control.slots("enum_player", "enum_spread", 6.0)
