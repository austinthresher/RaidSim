class_name StatusInstance extends RefCounted

## Seconds between each call to [code]tick()[/code]
const TICK_INTERVAL : float = 0.1

## The [Status] represented by this [StatusInstance].
var status : Status
## Seconds remaining before this [StatusInstance] expires. If
## [member Status.duration] is [code]0[/code] or less this will never expire.
var remaining : float = 0.0
## Number of stacks of this [StatusInstance]. [code]0[/code] if the [Status]
## does not stack.
var stacks : int = 0
## The [Entity] this [StatusInstance] is currently affecting.
var entity : Entity
## The instance of the visual effect associated with this [StatusInstance],
## if the [Status] had one.
var visual_effect : Node3D = null
## The instance of [member Status.status_script] associated with this
## [StatusInstance], if the [Status] had one.
var script_object : RefCounted = null

## Kind of hacky, but tethered statuses need to keep track of their partner
## so that removing one removes the other. Could be any object, but typically
## another StatusInstance
var tethered_to : RefCounted = null

var _tick_timer : float = 0
var _should_remove : bool = false

## Ready to be removed from [member Entity.statuses] when this is
## [code]true[/code]
var should_remove : bool:
    get: return _should_remove or _script_should_remove()

## Create a [StatusInstance] from a [Status].
static func create(s : Status) -> StatusInstance:
    var si : StatusInstance = StatusInstance.new()
    si.status = s
    if s.duration > 0: si.remaining = s.duration
    if s.visual_effect: si.visual_effect = s.visual_effect.instantiate()
    if s.status_script: si.script_object = s.status_script.new()
    return si

## Update [code]remaining[/code], call [code]tick()[/code] at regular intervals
func update(delta : float):
    if remaining > 0: _update_remaining(delta)
    _update_tick(delta)

## Calls [code]script_object.added()[/code] if the method exists.
func added():
    if script_object and script_object.has_method("added"):
        script_object.added(entity, self)

## Calls [code]script_object.removed()[/code] if the method exists.
func removed():
    if status.duration > 0 and remaining > 0:
        removed_other()
    if script_object and script_object.has_method("removed"):
        script_object.removed(entity, self)

## Calls [code]script_object.removed_other()[/code] if the method exists.
func removed_other():
    if status.spawn_on_other_removal:
        Scene.instantiate_at(status.spawn_on_other_removal, entity.global_position)
    if script_object and script_object.has_method("removed_other"):
        script_object.removed_other(entity, self)

## Calls [code]script_object.expired()[/code] if the method exists.
func expired():
    if status.spawn_on_expiration:
        Scene.instantiate_at(status.spawn_on_expiration, entity.global_position)
    if script_object and script_object.has_method("expired"):
        script_object.expired(entity, self)

## Calls [code]script_object.tick()[/code] if the method exists.
func tick():
    if script_object and script_object.has_method("tick"):
        script_object.tick(entity, self)

func _script_should_remove() -> bool:
    if script_object and script_object.has_method("should_remove"):
        return script_object.should_remove(entity, self)
    return false

func _update_remaining(delta : float):
    remaining -= delta
    if remaining <= 0:
        expired()
        _should_remove = true

func _update_tick(delta : float):
    _tick_timer += delta
    if _tick_timer >= TICK_INTERVAL:
        _tick_timer -= TICK_INTERVAL
        tick()
