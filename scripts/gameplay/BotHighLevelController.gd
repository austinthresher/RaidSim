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

class GotoBehavior extends ConditionBehavior:
    var follow: Node3D
    func _init(target: Node3D): follow = target
    func apply(target: BotLowLevelController, _dt: float) -> void:
        if not done:
            target.behavior_follow_node(follow)
            done = not target.moving()

## Navigates along each location as long as it won't move the bot
## away from the final destination
class PathBehavior extends ConditionBehavior:
    var hops : Array
    func _init(places: Array): hops = places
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
        var skip := (next == dest) or wanted_dir.dot(next_dir) < 0
        if skip or pos.distance_to(next) < target.close_enough:
            hops.pop_front()
            return apply(target, dt)
        target.behavior_move_absolute(next)



var behavior_queue : Array = []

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
        controller.behavior_spread(2.0)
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

func path(hops: Array):
    behavior_queue.push_back(PathBehavior.new(hops))

func skip():
    if not behavior_queue.is_empty():
        behavior_queue.pop_front()

func wait_for_status(status_name: StringName):
    behavior_queue.push_back(WaitForStatusBehavior.new(status_name))

func wait(duration: float):
    behavior_queue.push_back(WrapperBehavior.new(
        func(t): t.behavior_idle(),
        duration
    ))
