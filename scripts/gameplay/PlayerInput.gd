extends Node3D


@export var sensitivity = 0.0025
@onready var player : Node3D = get_parent()
@onready var camera_arm : SpringArm3D = $CameraArm
@onready var camera : Camera3D = $CameraArm/Camera3D

@export var spectator_mode : bool = false

const MIN_CAM_DIST = 4
const MAX_CAM_DIST = 17
@onready var cam_dist : float = camera_arm.spring_length

var old_mouse_pos : Vector2 = Vector2.ZERO

func _ready():
    add_to_group("player_input")
    recenter_camera.call_deferred()

func recenter_camera():
    var c = get_parent()
    if c is Entity:
        rotation.y = c.move_angle

func _unhandled_input(event):
    var lmb = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
    var rmb = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
    if lmb or rmb:
        if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
            old_mouse_pos = get_viewport().get_mouse_position()
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
        if event is InputEventMouseMotion:
            var angle = -event.relative.x
            var pitch = -event.relative.y
            camera_arm.rotate_x(pitch * sensitivity)
            camera_arm.rotation.x = clamp(camera_arm.rotation.x, -PI/2 + 0.1, -0.02)
            rotate_y(angle * sensitivity)
    else:
        if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
            Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
            get_viewport().warp_mouse(old_mouse_pos)
    if event is InputEventMouseButton:
        if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            cam_dist += 0.25
        if event.button_index == MOUSE_BUTTON_WHEEL_UP:
            cam_dist -= 0.25
        cam_dist = clamp(cam_dist, MIN_CAM_DIST, MAX_CAM_DIST)


func _physics_process(delta):
    camera_arm.spring_length = lerp(camera_arm.spring_length, cam_dist, 0.1)
    if Input.is_action_pressed("tilt_up"):
        camera.rotation.x += delta
    if Input.is_action_pressed("tilt_down"):
        camera.rotation.x -= delta
    camera.rotation_degrees.x = clamp(camera.rotation_degrees.x, 2, 14)

    if spectator_mode: return

    var lmb = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
    var rmb = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
    var y = Input.get_axis("move_up", "move_down")
    var x = Input.get_axis("move_left", "move_right")
    if lmb and rmb:
        y -= 1.0
        player.instant_turn(rotation.y)
    y = clampf(y, -1.0, 1.0)
    if player.has_method("move"):
        if x or y:
            player.move(Vector2(x, y), rotation.y)
        else:
            player.move(Vector2.ZERO)

func use_sprint():
    if not spectator_mode:
        player.use_sprint()

func use_arms_length():
    if not spectator_mode:
        player.use_arms_length()
