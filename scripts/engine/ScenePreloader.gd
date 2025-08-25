class_name ScenePreloader extends Node

@export var show_debug_view := false
@export var scenes : Array[PackedScene] = []

# Hold on to a reference so our preloading isn't in vain
var scene_holder := Node3D.new()

func _ready():
    setup.call_deferred()

var subview := SubViewport.new()
var location := Node3D.new()


func setup():
    # Set up a subviewport way off in the distance, add
    # a camera and a Node3D to act as a new origin, and
    # instantiate the scenes to preload in the view of the camera
    subview.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    subview.positional_shadow_atlas_size = 0
    subview.render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER
    if show_debug_view and %HUD:
        var r := TextureRect.new()
        r.size = Vector2(512, 512)
        r.position = Vector2(100, 100)
        r.texture = subview.get_texture()
        %HUD.add_child(r)
    add_child(subview)
    subview.add_child(location)
    location.position = Vector3.ONE * 9999.0
    var cam := Camera3D.new()
    location.add_child(cam)
    cam.position = Vector3(0, 10, 10)
    cam.rotate_x(deg_to_rad(-45.0))
    location.add_child(scene_holder)
    for s in scenes:
        scene_holder.add_child(s.instantiate())

func _wait():
    for n in range(5):
        await RenderingServer.frame_post_draw

func _physics_process(_dt):
    if not scene_holder.is_inside_tree():
        return
    # Wait 5 frames to give the scenes just enough time to load / etc,
    # then remove them from the tree but hold on to a reference
    set_process(false)
    set_physics_process(false)
    await _wait()
    location.remove_child.call_deferred(scene_holder)
    subview.render_target_update_mode = SubViewport.UPDATE_DISABLED

