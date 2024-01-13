extends Node3D

@onready var bot : Character = get_parent()
@onready var effects : Node = get_parent().find_child("VisualEffects")

var move_dir : Vector2

var behavior_queue : Array = []

# Used to snapshot the position of a node when we move to it as a target
var destination : Vector3 = Vector3.ZERO

func _ready():
	Events.event_signal.connect(_on_event)
	Events.mechanic_signal.connect(_on_mechanic)
	effects.child_entered_tree.connect(_on_effect_gained)
	effects.child_exiting_tree.connect(_on_effect_lost)

func behavior_spread(amount : float):
	var dir : Vector3 = Vector3.ZERO
	for p in get_tree().get_nodes_in_group("players"):
		var diff = global_position - p.global_position
		var s = 1.0 - min(diff.length() / amount, 1.0)
		dir += diff * s
	dir = dir.normalized()
	if dir.length() > 0.1:
		move_dir = Vector2(dir.x, dir.z)
	else:
		move_dir = Vector2.ZERO


func behavior_move_absolute(where : Vector3, precision : float = 0.1):
	var dir = where - global_position
	if dir.length() > precision:
		dir = dir.normalized()
		move_dir = Vector2(dir.x, dir.z)
	else:
		move_dir = Vector2.ZERO

func behavior_follow_node(what : Node3D, precision : float = 0.1):
	var dir = what.global_position - global_position
	if dir.length() > precision:
		dir = dir.normalized()
		move_dir = Vector2(dir.x, dir.z)
	else:
		move_dir = Vector2.ZERO

func reaction_time():
	await get_tree().create_timer(randf() * 0.3).timeout

func behavior_changed(new_behavior : Dictionary):
	if new_behavior.name == "move_to_node":
		destination = new_behavior.what.global_position + new_behavior.get("offset", Vector3.ZERO)
		var p = new_behavior.precision
		destination += Vector3(randf_range(-p, p), 0, randf_range(-p, p))
	else:
		destination = Vector3.ZERO
	reaction_time()
	

func next_behavior(delta) -> bool:
	if behavior_queue.is_empty():
		destination = Vector3.ZERO
		return false
	behavior_queue.front().duration -= delta
	if behavior_queue.front().duration <= 0:
		behavior_queue.pop_front()
		if behavior_queue:
			behavior_changed(behavior_queue.front())
		reaction_time()
	if behavior_queue.is_empty():
		return false
	return true

func _process(delta):
	if not next_behavior(delta):
		reaction_time()
		move_dir = Vector2.ZERO
		return
	var active = behavior_queue.front()
	match active.name:
		"idle":
			move_dir = Vector2.ZERO
		"spread":
			behavior_spread(active.amount)
		"move_absolute":
			behavior_move_absolute(active.where, active.get("precision", 0.5))
		"move_to_node":
			behavior_move_absolute(destination, active.get("precision", 0.16))
		"follow_node":
			behavior_follow_node(active.what, active.get("precision", 1.0))
		
	
func _physics_process(_delta):
	bot.move(move_dir)

func goto(target_node : Node3D, duration : float, offset : Vector3 = Vector3.ZERO, precision : float=0.1):
	behavior_queue.push_back({
		name="move_to_node",
		what=target_node,
		offset=offset,
		precision=precision,
		duration=duration})

func follow(target_node : Node3D, duration : float, precision : float=0.1):
	behavior_queue.push_back({
		name="follow_node",
		what=target_node,
		precision=precision,
		duration=duration})

func wait(duration : float):
	behavior_queue.push_back({name="idle", duration=duration})


func _on_event(_ev_name : String, _data : Dictionary):
	pass

func _on_mechanic(_mch_name : String, _data : Dictionary):
	pass


func _on_effect_gained(node):
	if node is LimitCutEffect:
		var poi : Node3D = get_tree().root.find_child("PointsOfInterest", true, false)
		const move_time = 2.2
		
		behavior_queue.clear()
		behavior_queue.push_back({name="idle", duration=0.5})
		behavior_queue.push_back({name="spread", duration=1.5, amount=1.5})
		behavior_queue.push_back({name="move_absolute", duration=1.5, where=Vector3.ZERO})
		behavior_queue.push_back({name="idle", duration=0.75})
		var rel : Node3D
		if node.number in [1, 2, 5, 6]:
			rel = poi.find_child("North")
		else:
			rel = poi.find_child("South")
		var first : String
		var second : String
		if node.number in [1, 3]:
			first = "Odd"
			second = "Safe"
		elif node.number in [2, 4]:
			first = "Even"
			second = "Safe"
		elif node.number in [5, 7]:
			first = "Safe"
			second = "Odd"
		else:
			first = "Safe"
			second = "Even"
		
		const wait_time = 1.5
		goto(rel.find_child(first), move_time)
		match node.number:
			1:
				follow(rel.find_child(first), move_time * 3)
				wait(wait_time)
				goto(rel.find_child(second), move_time-wait_time)
				follow(rel.find_child(second), move_time * 4)
			2:
				follow(rel.find_child(first), move_time * 3)
				wait(wait_time)
				goto(rel.find_child(second), move_time-wait_time)
				follow(rel.find_child(second), move_time * 4)
			3:
				follow(rel.find_child(first), move_time * 4)
				wait(wait_time)
				goto(rel.find_child(second), move_time-wait_time)
				follow(rel.find_child(second), move_time * 3)
			4:
				follow(rel.find_child(first), move_time * 4)
				wait(wait_time)
				goto(rel.find_child(second), move_time-wait_time)
				follow(rel.find_child(second), move_time * 3)		
			5:
				follow(rel.find_child(first), move_time * 4)
				wait(wait_time)
				goto(rel.find_child(second), move_time-wait_time)
				follow(rel.find_child(second), move_time * 3)
			6:
				follow(rel.find_child(first), move_time * 4)
				wait(wait_time)
				goto(rel.find_child(second), move_time-wait_time)
				follow(rel.find_child(second), move_time * 3)
			7:
				follow(rel.find_child(first), move_time * 5)
				wait(wait_time)
				goto(rel.find_child(second), move_time-wait_time)
				follow(rel.find_child(second), move_time * 2)
			8:
				follow(rel.find_child(first), move_time * 5)
				wait(wait_time)
				goto(rel.find_child(second), move_time-wait_time)
				follow(rel.find_child(second), move_time * 2)
		
		goto(poi, 2.0)
			


func _on_effect_lost(_node):
	pass # Replace with function body.
