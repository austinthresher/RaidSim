class_name TTAddToEnemyList extends TTNode

@export var enemy_name : String
@export var letter : String
@export var treat_name_as_group := false

func error_check() -> void:
    assert_no_children()

func tick(_dt : float) -> void:
    if not treat_name_as_group:
        Game.enemy_add(letter, enemy_name)
    else:
        for e in get_tree().get_nodes_in_group(enemy_name):
            Game.enemy_add(letter, e)
            letter = String.chr(letter.unicode_at(0)+1)
    finish()
