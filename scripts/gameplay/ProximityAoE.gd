class_name ProximityAoE extends Node3D

@export var inner_radius := 5.0
@export var outer_offset := 5.0
@export var high_damage := 50000
@export var mid_damage := 12500
@export var low_damage := 1000
@export var source_name := ""
@export var type : XIV.DamageType = XIV.DamageType.PHYS
@export var tags : String = ""

func _enter_tree():
    var dmg0 = DamageEffect.new()
    dmg0.damage = high_damage
    dmg0.source_name = source_name
    dmg0.tags = tags
    dmg0.type = type
    var dmg1 = DamageEffect.new()
    dmg1.damage = mid_damage
    dmg1.source_name = source_name
    dmg1.tags = tags
    dmg1.type = type
    var dmg2 = DamageEffect.new()
    dmg2.damage = low_damage
    dmg2.source_name = source_name
    dmg2.tags = tags
    dmg2.type = type
    var inner = EffectArea.new()
    inner.shape = Hitbox.Shape.CIRCLE
    inner.radius = inner_radius
    inner.effects.append(dmg0)
    var mid = EffectArea.new()
    mid.shape = Hitbox.Shape.DONUT
    mid.inner_radius = inner_radius
    mid.radius = inner_radius+outer_offset
    mid.effects.append(dmg1)
    var outer = EffectArea.new()
    outer.shape = Hitbox.Shape.DONUT
    outer.inner_radius = inner_radius+outer_offset
    outer.radius = mid.inner_radius + 100
    outer.effects.append(dmg2)
    add_child(inner)
    add_child(mid)
    add_child(outer)
    # TODO: Tie these to signals or something to free after
