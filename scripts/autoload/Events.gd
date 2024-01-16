extends Node

var debug = true

signal event_signal(ev_name : String, data : Dictionary)
signal mechanic_signal(mch_name : String, data : Dictionary)
signal log_signal(message : String)

var start_time : float

func _ready():
    reset()
    log_debug("event", "reset", {})

func reset():
    start_time = Time.get_ticks_msec()

func event(ev_name : String, data : Dictionary = {}):
    log_debug("event", ev_name, data)
    mechanic_signal.emit(ev_name, data)

func mechanic(mch_name : String, data : Dictionary = {}):
    log_debug("mech", mch_name, data)
    mechanic_signal.emit(mch_name, data)

func log(message : String):
    log_debug("log", message)
    log_signal.emit(message)

func log_debug(type : String, dbg_name : String, data : Dictionary = {}):
    if not debug: return
    var t = (Time.get_ticks_msec() - start_time) / 1000.0
    if data.is_empty():
        print("[%s] %s : %s" % [t, type, dbg_name])
    else:
        print("[%s] %s : %s %s" % [t, type, dbg_name, data])
