extends Node

@export_multiline var code : String = ""

@onready var expression := Expression.new()

const global_names := ["Events", "Game", "Scene"]
@onready var global_values := [Events, Game, Scene]

var foo := 10

# looks like this is limited to single-expressions (no loops, etc)
# and no assignment operator. However, we can use set("name", value)
# to get around the assignment issue

func _ready():
    if expression.parse(code, global_names) != OK:
        push_warning("failed to parse:\n" + code)
    expression.execute(global_values, self)
    if expression.has_execute_failed():
        push_warning("execute failed:\n" + code)
    print(foo)
