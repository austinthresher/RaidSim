extends Node3D

@onready var character : Character = get_parent()
@onready var control : BotHighLevelController = character.find_child("BotHighLevelController")
@onready var poi : Node3D = get_tree().root.find_child("PointsOfInterest", true, false)
var cc_left := false

func _ready():
    character.status_added.connect(on_status_added)
    Events.event_signal.connect(on_event)
    initial_movement.call_deferred()

func initial_movement():
    control.spread(2.0, 1.0)

func on_event(ev_name : String, _data : Dictionary):
    match ev_name:
        "timestop_cc_left":
            cc_left = true
        "timestop_cc_right":
            cc_left = false
        "timestop_statuses":
            # This will get cleared by the status assignment, leaving only "nothings" with this behavior
            control.wait(5.0)
            if character.is_in_group("support"):
                control.follow(poi.find_child("NothingNorth"), 5.0)
            else:
                control.follow(poi.find_child("NothingSouth"), 5.0)
            control.follow(poi, 8.0)



func on_status_added(si : StatusInstance):
    var delay_time := 4.0
    var move_time := 6.0
    match si.status.unique_name:
        "aggravated_assault":
            control.behavior_queue.clear()
            control.wait(delay_time)
            if cc_left:
                control.follow(poi.find_child("AAEast"), move_time)
            else:
                control.follow(poi.find_child("AAWest"), move_time)
            control.follow(poi, 10.0)
        "house_arrest":
            control.behavior_queue.clear()
            control.wait(delay_time + 1.0)
            if character.is_in_group("support"):
                control.follow(poi.find_child("CloseTetherNorth"), move_time - 1.0)
            else:
                control.follow(poi.find_child("CloseTetherSouth"), move_time - 1.0)
            control.follow(poi, 8.0)
        "restraining_order":
            control.behavior_queue.clear()
            control.wait(delay_time)
            if character.is_in_group("support"):
                if cc_left:
                    control.follow(poi.find_child("CCWest"), move_time)
                else:
                    control.follow(poi.find_child("AAWest"), move_time)
            else:
                if cc_left:
                    control.follow(poi.find_child("AAEast"), move_time)
                else:
                    control.follow(poi.find_child("CCEast"), move_time)
            control.follow(poi, 9.0)
