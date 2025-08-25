class_name FaceCamera extends Node3D

func _process(_delta : float):
        #var cam : Node3D = get_tree().get_first_node_in_group("camera")
    #if cam:
        #var dir =  global_position - cam.global_position

    var cam = get_viewport().get_camera_3d()
    if is_instance_valid(cam):
        var dir = global_position.direction_to(cam.global_position).normalized()
        if dir.normalized() != Vector3.UP:
                transform = transform.looking_at(dir)
