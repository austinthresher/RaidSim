extends Node3D

@onready var character : Character = get_parent()
@onready var control : BotHighLevelController = character.find_child("BotHighLevelController")

var lc_number : int
var explosion_counter : int = 0
var cc_counter : int = 0

# How many explosions to count before hitting Arm's Length
const arms_length_timing : Array[float] = [
    2.0, 2.5, 4.0, 4.5, 6.0, 6.5, 8.5, 9.0
]

const sprint_timing : Array[int] = [
    1, 0, 0, 0, 6, 0, 8, 0
]

func group_one(n : int):
    return n in [1, 2, 5, 6]

func _ready():
    character.status_added.connect(on_status_added)
    Events.event_signal.connect(on_event)
    initial_movement.call_deferred()

func initial_movement():
    if global_position.length() < 8.0:
        control.wait(0.5 + randf() * 1.5)
    control.follow(get_tree().root.find_child("BigCenter", true, false), 2.0)

func on_event(ev_name : String, _data : Dictionary):
    match ev_name:
        "tea_lc_explosion":
            explosion_counter += 1
            var timing = arms_length_timing[lc_number-1]
            if int(floor(timing)) == explosion_counter:
                var between = timing - explosion_counter
                if between > 0:
                    await get_tree().create_timer(between).timeout
                character.use_arms_length()
            if sprint_timing[lc_number-1] == explosion_counter:
                character.use_sprint()
            if explosion_counter == 10 and lc_number < 7:
                var poi : Node3D = get_tree().root.find_child("PointsOfInterest", true, false)
                control.follow(poi.find_child("BigCenter"), 5.0)
                control.immediately()
        "tea_lc_cc_appear":
            cc_counter += 1
            if character.has_status("arms_length"):
                if (lc_number % 2) == 1:
                    await get_tree().create_timer(0.3).timeout
                    control.wait(1.5)
                else:
                    await get_tree().create_timer(0.2).timeout
                    control.wait(2.0)
                control.immediately()
            elif group_one(cc_counter*2) == group_one(lc_number):
                if explosion_counter < 9 and lc_number > 4:
                    if lc_number < 7:
                        await get_tree().create_timer(1.0).timeout
                        control.wait(0.5)
                    else:
                        await get_tree().create_timer(0.75).timeout
                        control.wait(0.75)
                    control.immediately()

func on_status_added(si : StatusInstance):
    if not si.status.unique_name.begins_with("limitcut"):
        return

    lc_number = si.visual_effect.number

    var poi : Node3D = get_tree().root.find_child("PointsOfInterest", true, false)
    const move_time = 2.2

    control.behavior_queue.clear()
    control.spread(1.0, 0.5)
    control.follow(poi.find_child("Center"), 2.0)
    control.wait(0.5)
    var delay_time = randf() * 0.5
    control.wait(delay_time)
    var rel : Node3D
    if lc_number in [1, 2, 5, 6]:
        rel = poi.find_child("North")
    else:
        rel = poi.find_child("South")
    var first : String
    var second : String
    if lc_number in [1, 3]:
        first = "Odd"
        second = "Safe"
    elif lc_number in [2, 4]:
        first = "Even"
        second = "Safe"
    elif lc_number in [5, 7]:
        first = "Safe"
        second = "Odd"
    else:
        first = "Safe"
        second = "Even"

    control.follow(rel.find_child("Even"), move_time * 0.5)
    control.follow(rel.find_child(first), move_time * 0.5 - delay_time)
    match lc_number:
        1:
            control.follow(rel.find_child(first), move_time * 1.75)
            control.follow(rel.find_child(second), move_time * 4.25)
            control.follow(rel.find_child("Even"), move_time * 2)
        2:
            control.follow(rel.find_child(first), move_time * 2.0)
            control.follow(rel.find_child(second), move_time * 4.0)
            control.follow(rel.find_child("Even"), move_time * 2)
        3:
            control.follow(rel.find_child(first), move_time * 4.5)
            control.follow(rel.find_child("Even"), move_time * 3.5)
        4:
            control.follow(rel.find_child(first), move_time * 4)
            control.follow(rel.find_child("Even"), move_time * 2)
            control.follow(rel.find_child("Even"), move_time * 2)
        5:
            control.follow(rel.find_child(first), move_time * 2.5)
            control.follow(rel.find_child(second), move_time * 5.5)
        6:
            control.follow(rel.find_child(first), move_time * 2.25)
            control.follow(rel.find_child(second), move_time * 3.75)
            control.follow(rel.find_child("Even"), move_time * 2)
        7:
            control.follow(rel.find_child(first), move_time * 4.5)
            control.follow(rel.find_child(second), move_time * 3.5)
        8:
            control.follow(rel.find_child(first), move_time * 5)
            control.follow(rel.find_child(second), move_time * 3)

    control.follow(poi.find_child("Center"), 2.0)
