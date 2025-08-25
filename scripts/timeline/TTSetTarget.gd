class_name TTSetTarget extends TTNode

@export var letter: String = ""

func error_check() -> void:
    assert_no_children()

func tick(_dt : float) -> void:
    if letter:
        Game.set_target(Game.enemy_with_letter(letter))
    else:
        Game.set_target(null)
    finish()
