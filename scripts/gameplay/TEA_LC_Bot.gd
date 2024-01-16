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
    1, 0, 3, 0, 5, 4, 7, 6
]

func group_one(n : int):
    return n in [1, 2, 5, 6]

func _ready():
    character.status_added.connect(on_status_added)
    Events.mechanic_signal.connect(on_mechanic)

func on_mechanic(mch_name : String, _data : Dictionary):
    match mch_name:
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
        "tea_lc_cc_appear":
            cc_counter += 1
            if character.has_status("arms_length"):
                if (lc_number % 2) == 1:
                    control.wait(2.0)
                else:
                    control.wait(2.5)
                control.immediately()
            elif group_one(cc_counter*2) == group_one(lc_number):
                await get_tree().create_timer(0.75).timeout
                control.wait(0.5)
                control.immediately()

func on_status_added(si : StatusInstance):
    if not si.status.unique_name.begins_with("limitcut"):
        return

    lc_number = si.visual_effect.number

    var poi : Node3D = get_tree().root.find_child("PointsOfInterest", true, false)
    const move_time = 2.2
    
    control.behavior_queue.clear()
    control.behavior_queue.push_back({name="idle", duration=0.5})
    control.behavior_queue.push_back({name="spread", duration=1.5, amount=2.5})
    control.behavior_queue.push_back({name="move_absolute", duration=1.5, where=Vector3.ZERO})
    control.behavior_queue.push_back({name="idle", duration=0.75})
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
    
    control.follow(rel.find_child("Even"), move_time)
    match lc_number:
        1:
            control.follow(rel.find_child(first), move_time * 3)
            control.follow(rel.find_child(second), move_time * 5)
        2:
            control.follow(rel.find_child(first), move_time * 3)
            control.follow(rel.find_child(second), move_time * 5)
        3:
            control.follow(rel.find_child(first), move_time * 4)
            control.follow(rel.find_child(second), move_time * 4)
        4:
            control.follow(rel.find_child(first), move_time * 4)
            control.follow(rel.find_child(second), move_time * 4)
        5:
            control.follow(rel.find_child(first), move_time * 4)
            control.follow(rel.find_child(second), move_time * 4)
        6:
            control.follow(rel.find_child(first), move_time * 4)
            control.follow(rel.find_child(second), move_time * 4)
        7:
            control.follow(rel.find_child(first), move_time * 5)
            control.follow(rel.find_child(second), move_time * 3)
        8:
            control.follow(rel.find_child(first), move_time * 5)
            control.follow(rel.find_child(second), move_time * 3)
    
    control.goto(poi, 2.0)
