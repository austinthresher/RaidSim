class_name Nameplate extends Label3D

enum Style {
    TANK,
    HEALER,
    DPS,
    ENEMY,
    DEAD,
    HIDDEN
}

var _nameplate_colors = [
    Colors.nameplate_tank,
    Colors.nameplate_healer,
    Colors.nameplate_dps,
    Colors.nameplate_enemy,
    Colors.nameplate_dead,
    Color.TRANSPARENT
]

var _nameplate_outlines = [
    Colors.nameplate_tank_outline,
    Colors.nameplate_healer_outline,
    Colors.nameplate_dps_outline,
    Colors.nameplate_enemy_outline,
    Colors.nameplate_dead_outline,
    Color.TRANSPARENT
]

var style : Style:
    set(val):
        style = val
        modulate = _nameplate_colors[style]
        outline_modulate = _nameplate_outlines[style]
        visible = style != Style.HIDDEN
    get:
        return style

func _ready():
    if get_parent() is Entity:
        print(get_parent())
        get_parent().entity_setup.connect(_on_entity_setup)
        get_parent().died.connect(_on_died)
    else:
        print_debug("Nameplate parent is not an Entity")

func _on_entity_setup(entity_name: String, nameplate_style: Style):
    text = entity_name
    style = nameplate_style

func _on_died():
    style = Style.DEAD
