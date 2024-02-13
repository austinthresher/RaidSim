class_name DelayActive extends Node3D

## Deactivates its children until after the delay, effectively instantiating
## them late

@export var delay : float = 1.0

var _stash : Array = []

func _enter_tree():
    _stash = get_children().duplicate()
    for c in _stash:
        remove_child(c)
    #call_deferred("delayed_add")

func _process(dt : float):
    delay -= dt
    if delay < 0 and is_inside_tree():
        for c in _stash:
            add_child(c)
        _stash.clear()

#func delayed_add():
    #await get_tree().create_timer(delay).timeout
    #for c in _stash:
        #add_child(c)
