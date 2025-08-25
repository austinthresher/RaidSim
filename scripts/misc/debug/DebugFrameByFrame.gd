extends Node

var next_frame : bool = false

func _ready():
    process_mode = Node.PROCESS_MODE_ALWAYS

func _process(_delta : float):
    if get_tree().paused == false and next_frame == true:
        get_tree().paused = true

    if get_tree().paused == true and Input.is_action_just_pressed("debug_next_frame"):
        next_frame = true
        get_tree().paused = false
        print("next frame")

    if Input.is_action_just_pressed("debug_pause"):
        if get_tree().paused == false:
            get_tree().paused = true
            print("paused")
        elif get_tree().paused == true:
            next_frame = false
            get_tree().paused = false
            print("unpaused")
