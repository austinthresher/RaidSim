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
	1, 0, 0, 0, 0, 0, 0, 0
]

func group_one(n : int):
	return n in [1, 2, 5, 6]

func _ready():
	character.status_added.connect(on_status_added)
	Events.event_signal.connect(on_event)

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
				control.follow(poi.find_child("Center"), 5.0)
				control.immediately()
		"tea_lc_cc_appear":
			cc_counter += 1
			if character.has_status("arms_length"):
				await get_tree().create_timer(0.2).timeout
				if (lc_number % 2) == 1:
					control.wait(1.25)
				else:
					control.wait(2.0)
				control.immediately()
			elif group_one(cc_counter*2) == group_one(lc_number):
				if explosion_counter < 9:
					await get_tree().create_timer(0.25+randf()*0.5).timeout
					control.wait(0.3 + randf() * 0.4)
					control.immediately()

func on_status_added(si : StatusInstance):
	if not si.status.unique_name.begins_with("limitcut"):
		return

	lc_number = si.visual_effect.number

	var poi : Node3D = get_tree().root.find_child("PointsOfInterest", true, false)
	const move_time = 2.2

	control.behavior_queue.clear()
	control.behavior_queue.push_back({name="idle", duration=0.5})
	control.follow(poi.find_child("Center"), 2.0)
	control.wait(0.5)
	control.wait(randf() * 0.5)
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

	control.follow(rel.find_child("Even"), move_time * 0.25)
	control.follow(rel.find_child(first), move_time * 0.75)
	var fuzz = randf() * 0.5
	match lc_number:
		1:
			control.follow(rel.find_child(first), move_time * (3+fuzz))
			control.follow(rel.find_child(second), move_time * (3-fuzz))
			control.follow(rel.find_child("Even"), move_time * 2)
		2:
			control.follow(rel.find_child(first), move_time * (3+fuzz))
			control.follow(rel.find_child(second), move_time * (3-fuzz))
			control.follow(rel.find_child("Even"), move_time * 2)
		3:
			control.follow(rel.find_child(first), move_time * (4+fuzz))
			control.follow(rel.find_child("Even"), move_time * (2-fuzz))
			control.follow(rel.find_child("Even"), move_time * 2)
		4:
			control.follow(rel.find_child(first), move_time * (4+fuzz))
			control.follow(rel.find_child("Even"), move_time * (2-fuzz))
			control.follow(rel.find_child("Even"), move_time * 2)
		5:
			control.follow(rel.find_child(first), move_time * (3.5+fuzz))
			control.follow(rel.find_child(second), move_time * (2.5-fuzz))
			control.follow(rel.find_child("Even"), move_time * 2)
		6:
			control.follow(rel.find_child(first), move_time * (3.25+fuzz))
			control.follow(rel.find_child(second), move_time * (2.75-fuzz))
			control.follow(rel.find_child("Even"), move_time * 2)
		7:
			control.follow(rel.find_child(first), move_time * (3.5+fuzz))
			control.follow(rel.find_child(second), move_time * (4.5-fuzz))
		8:
			control.follow(rel.find_child(first), move_time * (3.5+fuzz))
			control.follow(rel.find_child(second), move_time * (4.5-fuzz))

	control.follow(poi.find_child("Center"), 2.0)
