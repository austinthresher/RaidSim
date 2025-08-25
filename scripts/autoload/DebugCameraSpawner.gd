extends Node

## swappable depending on what scene I'm testing at a given time
var spawn_omni_light : bool = true
var spawn_sky_environment : bool = true

func _physics_process(_dt : float):
    find_camera.call_deferred()
    set_physics_process(false)

func find_camera():
    if get_viewport().get_camera_3d() == null:
        var cam : Camera3D = Camera3D.new()
        get_tree().root.add_child(cam)
        cam.translate(Vector3(0, 2.5, -10))
        cam.look_at(Vector3.UP * 2.5)

        if spawn_omni_light:
            var light : OmniLight3D = OmniLight3D.new()
            light.omni_range = 5
            get_tree().root.add_child(light)
            light.translate(Vector3(0, 5.0, -3.0))

        if spawn_sky_environment:
            var environ : WorldEnvironment = WorldEnvironment.new()
            environ.environment = Environment.new()
            environ.environment.sky = Sky.new()
            environ.environment.sky.sky_material = ProceduralSkyMaterial.new()
            environ.environment.background_mode = Environment.BG_SKY
            get_tree().root.add_child(environ)
