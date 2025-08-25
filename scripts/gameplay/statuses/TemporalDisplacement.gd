func added(c : Character, _si : StatusInstance):
    c.frozen = true
    c.get_tree().root.find_child("AlexPrimeArena", true, false).propagate_call("set_process", [false])
    c.get_tree().root.find_child("AlexPrimeArena", true, false).propagate_call("set_physics_process", [false])
    c.get_tree().root.get_node("Main/ScreenTint").visible = true

func removed(c: Character, _si : StatusInstance):
    c.frozen = false
    if c.alive:
        c.get_tree().root.find_child("AlexPrimeArena", true, false).propagate_call("set_process", [true])
        c.get_tree().root.find_child("AlexPrimeArena", true, false).propagate_call("set_physics_process", [true])
        c.get_tree().root.get_node("Main/ScreenTint").visible = false
