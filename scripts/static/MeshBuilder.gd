class_name MeshBuilder

static func _v(st : SurfaceTool, x : float, z : float):
    st.add_vertex(Vector3(x, 0, z))

static var _memoize : Dictionary = {}

static func arc(arc_degrees : float, outer_radius : float, inner_radius : float = 0.0, segments : int = 32) -> Mesh:
    var key = ["arc", arc_degrees, outer_radius, inner_radius, segments]
    if key in _memoize:
        return _memoize[key]

    var st = SurfaceTool.new()
    var arc_width : float = deg_to_rad(arc_degrees)
    var start_angle : float = arc_width * -0.5
    var rads_per_seg : float = arc_width/segments

    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    if inner_radius == 0.0:
        for i in range(segments):
            var a1 : float = start_angle + i * rads_per_seg
            var a2 : float = start_angle + (i+1) * rads_per_seg
            _v(st, sin(a1)*outer_radius, -cos(a1)*outer_radius)
            _v(st, sin(a2)*outer_radius, -cos(a2)*outer_radius)
            _v(st, 0, 0)
    else:
        for i in range(segments):
            var a1 : float = start_angle + i * rads_per_seg
            var a2 : float = start_angle + (i+1) * rads_per_seg
            _v(st, sin(a1)*outer_radius, -cos(a1)*outer_radius)
            _v(st, sin(a2)*outer_radius, -cos(a2)*outer_radius)
            _v(st, sin(a1)*inner_radius, -cos(a1)*inner_radius)
            _v(st, sin(a2)*outer_radius, -cos(a2)*outer_radius)
            _v(st, sin(a2)*inner_radius, -cos(a2)*inner_radius)
            _v(st, sin(a1)*inner_radius, -cos(a1)*inner_radius)
    st.generate_normals()
    var mesh : Mesh = st.commit()
    _memoize[key] = mesh
    return mesh

static func arc_outline(arc_degrees : float, outer_radius : float, inner_radius : float = 0.0, segments : int = 32) -> Mesh:
    var key = ["arc_outline", arc_degrees, outer_radius, inner_radius, segments]
    if key in _memoize:
        return _memoize[key]

    var st = SurfaceTool.new()
    var arc_width : float = deg_to_rad(arc_degrees)
    var start_angle : float = arc_width * -0.5
    var rads_per_seg : float = arc_width/segments

    st.begin(Mesh.PRIMITIVE_LINES)
    if inner_radius == 0.0:
        for i in range(segments):
            var a1 : float = start_angle + i * rads_per_seg
            var a2 : float = start_angle + (i+1) * rads_per_seg
            _v(st, sin(a1)*outer_radius, -cos(a1)*outer_radius)
            _v(st, sin(a2)*outer_radius, -cos(a2)*outer_radius)
    else:
        for i in range(segments):
            var a1 : float = start_angle + i * rads_per_seg
            var a2 : float = start_angle + (i+1) * rads_per_seg
            _v(st, sin(a1)*outer_radius, -cos(a1)*outer_radius)
            _v(st, sin(a2)*outer_radius, -cos(a2)*outer_radius)
            _v(st, sin(a1)*inner_radius, -cos(a1)*inner_radius)
            _v(st, sin(a2)*inner_radius, -cos(a2)*inner_radius)
    if arc_degrees < 360.0:
        _v(st, sin(start_angle)*inner_radius, -cos(start_angle)*inner_radius)
        _v(st, sin(start_angle)*outer_radius, -cos(start_angle)*outer_radius)
        _v(st, sin(-start_angle)*inner_radius, -cos(-start_angle)*inner_radius)
        _v(st, sin(-start_angle)*outer_radius, -cos(-start_angle)*outer_radius)

    var mesh : Mesh = st.commit()
    _memoize[key] = mesh
    return mesh

static func circle(radius : float, segments : int = 32) -> Mesh:
    return arc(360.0, radius, 0.0, segments)

static func circle_outline(radius : float, segments : int = 32) -> Mesh:
    return arc_outline(360.0, radius, 0.0, segments)

static func donut(outer_radius : float, inner_radius : float, segments : int = 32) -> Mesh:
    return arc(360.0, outer_radius, inner_radius, segments)

static func donut_outline(outer_radius : float, inner_radius : float, segments : int = 32):
    return arc_outline(360.0, outer_radius, inner_radius, segments)

static func rect(length : float, width : float) -> Mesh:
    var key = ["rect", length, width]
    if key in _memoize:
        return _memoize[key]
    var mesh : Mesh = PlaneMesh.new()
    mesh.size.x = width
    mesh.size.y = length
    _memoize[key] = mesh
    return mesh

static func rect_outline(length : float, width : float) -> Mesh:
    var key = ["rect_outline", length, width]
    if key in _memoize:
        return _memoize[key]
    var st = SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_LINES)
    _v(st, width * 0.5, length * -0.5)
    _v(st, width * 0.5, length * 0.5)
    _v(st, width * 0.5, length * 0.5)
    _v(st, width * -0.5, length * 0.5)
    _v(st, width * -0.5, length * 0.5)
    _v(st, width * -0.5, length * -0.5)
    _v(st, width * -0.5, length * -0.5)
    _v(st, width * 0.5, length * -0.5)
    var mesh : Mesh = st.commit()
    _memoize[key] = mesh
    return mesh
