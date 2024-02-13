class_name TTEnemyCast extends TTNode

@export var letter : String
@export var cast_name : String
@export var cast_duration := 3.0

func error_check() -> void:
    assert_no_children()

func tick(_dt : float) -> void:
    Game.enemy_cast(letter, cast_name, cast_duration)
    finish()
