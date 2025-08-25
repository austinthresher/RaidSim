
var my_si : StatusInstance

func added(_c : Character, si : StatusInstance):
    my_si = si
    if si.visual_effect and si.visual_effect is Tether:
        si.visual_effect.status = si.status
    Events.event_signal.connect(_event)
    # Deferring lets both statuses have time to connect to the signal
    call_deferred("_notify")

func _notify():
    Events.notify("connect_tether", {"status_instance": my_si, "status_name": my_si.status.unique_name})

func removed(_c : Character, si : StatusInstance):
    var was_tethered_to = si.tethered_to
    si.tethered_to = null # Prevent an infinite loop of removals
    if was_tethered_to is StatusInstance:
        var other = was_tethered_to.entity
        if other is Entity:
            other.remove_status(si.status.unique_name)
    if is_instance_valid(si.visual_effect):
        si.visual_effect.queue_free()

func _event(ev_name : String, data : Dictionary):
    if ev_name == "connect_tether":
        var si : StatusInstance = data["status_instance"]
        if si != my_si and si.status == my_si.status and my_si.tethered_to == null:
            my_si.tethered_to = si

