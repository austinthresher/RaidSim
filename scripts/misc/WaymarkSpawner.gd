@tool
class_name WaymarkSpawner extends Node3D

static var waymark_red = Color(0.93, 0.30, 0.27).lightened(0.1)
static var waymark_yellow = Color.GOLD
static var waymark_blue = Color.DODGER_BLUE.lightened(0.1)
static var waymark_purple = Color.MEDIUM_PURPLE.lerp(Color.PURPLE, 0.5)

const square_waymark = preload("res://scenes/common/waymarks/SquareWaymark.tscn")
const round_waymark = preload("res://scenes/common/waymarks/RoundWaymark.tscn")
enum Waymark {
    WAYMARK_1,
    WAYMARK_2,
    WAYMARK_3,
    WAYMARK_4,
    WAYMARK_A,
    WAYMARK_B,
    WAYMARK_C,
    WAYMARK_D
}
@export var waymark : Waymark = Waymark.WAYMARK_1

var color : Color:
    get:
        return [
            waymark_red,
            waymark_yellow,
            waymark_blue,
            waymark_purple,
            waymark_red,
            waymark_yellow,
            waymark_blue,
            waymark_purple
        ][waymark]
    set(_val):
        print_debug("color is read-only")

var letter : String:
    get:
        return [ "1", "2", "3", "4", "A", "B", "C", "D"][waymark]
    set(_val):
        print_debug("letter is read-only")

var _scenes = [
    square_waymark, square_waymark, square_waymark, square_waymark,
    round_waymark, round_waymark, round_waymark, round_waymark
]

func _ready():
    if not Engine.is_editor_hint():
        _spawn.call_deferred()
        visible = false

func _spawn():
    var w = _scenes[waymark].instantiate()
    w.letter = letter
    w.color = color
    Scene.add(w)
    w.global_position = global_position

func _process(_delta : float):
    if not Engine.is_editor_hint():
        return
    for c in get_children():
        if c is Sprite3D:
            c.modulate = color
    if waymark <= Waymark.WAYMARK_4:
        %EditorPreviewSquare.visible = true
        %EditorPreviewRound.visible = false
    else:
        %EditorPreviewSquare.visible = false
        %EditorPreviewRound.visible = true
