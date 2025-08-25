class_name BotHighLevelController extends Node3D

@onready var effects : Node = get_parent().find_child("VisualEffects")
@onready var controller = %BotLowLevelController

class Behavior:
    func is_done() -> bool: return true
    func apply(_target: BotLowLevelController, _dt: float) -> void: pass

class DurationBehavior extends Behavior:
    var remaining: float
    func _init(duration: float): remaining = duration
    func is_done() -> bool: return remaining <= 0.0
    func apply(_target: BotLowLevelController, dt: float) -> void: remaining -= dt

class ConditionBehavior extends Behavior:
    var done: bool = false
    func is_done() -> bool: return done

class OneShotBehavior extends ConditionBehavior:
    var fn: Callable
    func _init(fun: Callable):
        fn = fun
    func apply(target: BotLowLevelController, _dt: float) -> void:
        if not done:
            fn.call(target)
            done = true

## Just calls an anonymous function until duration is up
class WrapperBehavior extends DurationBehavior:
    var fn: Callable
    func _init(fun: Callable, duration: float):
        super(duration)
        fn = fun
    func apply(target: BotLowLevelController, dt: float) -> void:
        super(target, dt)
        fn.call(target)

class WaitForStatusBehavior extends ConditionBehavior:
    var status: StringName
    func _init(status_name: StringName): status = status_name
    func apply(target: BotLowLevelController, _dt: float) -> void:
        done = target.bot.has_status(status)

class WaitForEventBehavior extends ConditionBehavior:
    var event: String
    var n: int
    func _init(event_name: String, count: int = 1):
        event = event_name
        n = count
        Events.event_signal.connect(ev)
    func ev(ev_name, _data):
        if ev_name == event and not done:
            n -= 1
            if n <= 0:
                done = true
                Events.event_signal.disconnect(ev)

class GotoBehavior extends ConditionBehavior:
    var follow: Node3D
    func _init(target: Node3D): follow = target
    func apply(target: BotLowLevelController, _dt: float) -> void:
        if not done:
            target.behavior_follow_node(follow)
            done = not target.moving()

## Navigates along each location
class PathBehavior extends ConditionBehavior:
    var hops : Array
    var thresh : float # dot product threshold for skipping steps
    func _init(places: Array, narrow_thresh: float):
        hops = places
        thresh = narrow_thresh
    func apply(target: BotLowLevelController, dt: float) -> void:
        if hops.is_empty():
            done = true
            target.behavior_idle()
            return
        var pos = Util.pos(target)
        var dest := Util.pos(hops.back())
        var wanted_dir := pos.direction_to(dest)
        var next := Util.pos(hops.front())
        var next_dir := pos.direction_to(next)
        var skip := (next == dest) or wanted_dir.dot(next_dir) < thresh
        if skip or pos.distance_to(next) < target.close_enough:
            hops.pop_front()
            return apply(target, dt)
        target.behavior_move_absolute(next)

class SlotBehavior extends DurationBehavior:
    static var claims = {}
    static func distribute(players: Array, slots: Array):
        var local_player = Scene.first_in("local_player")
        var thresh = 1 if local_player in players else 0
        if claims.size() > thresh: return
        if local_player in players: # Prioritize local player's choice
            players.remove_at(players.find(local_player))
            players.push_front(local_player)
        for p in players:
            var o = Util.closest_to(p, slots)
            claims[p.name] = o
            slots.remove_at(slots.find(o))

    static func take_claimed(player):
        if claims.has(player.name):
            var r = claims[player.name]
            claims.erase(player.name)
            if is_instance_valid(r):
                return r
        return null

    # NOTE! Number of players in player_group_name must be <= number of slots
    var player_group: String
    var slot_group: String
    func _init(player_group_name: String, slot_group_name: String, duration: float):
        super(duration)
        player_group = player_group_name
        slot_group = slot_group_name
    func apply(target: BotLowLevelController, dt: float) -> void:
        super(target, dt)
        var players = Scene.nodes_in(player_group)
        var slots = Scene.nodes_in(slot_group)
        distribute(players, slots)
        var my_slot = take_claimed(target.bot)
        if my_slot == null:
            target.behavior_idle()
        else:
            target.behavior_follow_node(my_slot)


var behavior_queue : Array = []

func _ready():
    SlotBehavior.claims.clear()


## Call after any of the queueing methods to move the most recent item
## from the back of the queue to the front
func immediately():
    var new_behavior = behavior_queue.pop_back()
    behavior_queue.push_front(new_behavior)

func next_behavior() -> bool:
    if behavior_queue.is_empty():
        return false
    if behavior_queue.front().is_done():
        behavior_queue.pop_front()
    if behavior_queue.is_empty():
        return false
    return true

func _process(delta):
    if not next_behavior():
        controller.behavior_idle()
        #controller.behavior_spread(2.0)
        return
    behavior_queue.front().apply(controller, delta)

func sprint():
    behavior_queue.push_back(OneShotBehavior.new(
        func(t): t.bot.use_sprint()
    ))

func arms_length():
    behavior_queue.push_back(OneShotBehavior.new(
        func(t): t.bot.use_arms_length()
    ))

func spread(amount: float, duration: float):
    behavior_queue.push_back(WrapperBehavior.new(
        func(t): t.behavior_spread(amount),
        duration
    ))

func follow(target_node: Node3D, duration: float):
    behavior_queue.push_back(WrapperBehavior.new(
        func(t): t.behavior_follow_node(target_node),
        duration
    ))

func goto(target_node: Node3D):
    behavior_queue.push_back(GotoBehavior.new(target_node))

func path(hops: Array, narrow_thresh: float = 0.0):
    behavior_queue.push_back(PathBehavior.new(hops, narrow_thresh))
    goto(hops.back())

func slots(player_group: String, slot_group: String, duration: float):
    behavior_queue.push_back(SlotBehavior.new(player_group, slot_group, duration))

func skip():
    if not behavior_queue.is_empty():
        behavior_queue.pop_front()

func wait_for_status(status_name: StringName):
    behavior_queue.push_back(WaitForStatusBehavior.new(status_name))

func wait_for_event(event_name: String, count: int=1):
    behavior_queue.push_back(WaitForEventBehavior.new(event_name, count))


func wait(duration: float):
    behavior_queue.push_back(WrapperBehavior.new(
        func(t): t.behavior_idle(),
        duration
    ))
