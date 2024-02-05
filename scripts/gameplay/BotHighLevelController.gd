class_name BotHighLevelController extends Node3D

@onready var effects : Node = get_parent().find_child("VisualEffects")
@onready var controller = %BotLowLevelController

var behavior_queue : Array = []

# Used to snapshot the position of a node when we move to it as a target
var destination : Vector3 = Vector3.ZERO

func reaction_time():
    pass
    #await get_tree().create_timer(randf() * 0.3).timeout

func behavior_changed(new_behavior : Dictionary):
    if new_behavior.name == "move_to_node":
        destination = new_behavior.what.global_position
        #var p = new_behavior.precision
        #destination += Vector3(randf_range(-p, p), 0, randf_range(-p, p))
    else:
        destination = Vector3.ZERO
    reaction_time()

func immediately():
    var new_behavior = behavior_queue.pop_back()
    behavior_queue.push_front(new_behavior)
    behavior_changed(behavior_queue.front())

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
        controller.behavior_spread(2.0)
        return
    var active = behavior_queue.front()
    match active.name:
        "idle":
            controller.behavior_idle()
        "spread":
            controller.behavior_spread(active.amount)
        "move_absolute":
            controller.behavior_move_absolute(active.where)
        "move_to_node":
            controller.behavior_move_absolute(destination)
        "follow_node":
            controller.behavior_follow_node(active.what)

func spread(amount : float, duration : float):
    behavior_queue.push_back({name="spread", amount=amount, duration=duration})

func goto(target_node : Node3D, duration : float):
    behavior_queue.push_back({
        name="move_to_node",
        what=target_node,
        duration=duration})

func follow(target_node : Node3D, duration : float):
    behavior_queue.push_back({
        name="follow_node",
        what=target_node,
        duration=duration})

func wait(duration : float):
    behavior_queue.push_back({name="idle", duration=duration})
