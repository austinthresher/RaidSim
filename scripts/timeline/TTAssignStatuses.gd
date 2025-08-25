class_name TTAssignStatuses extends TTNode

## Reassign debuffs randomly when a target can't be found (usually dead)
@export var reassign_when_invalid : bool = true

@export_group("Slot 1", "slot1_")
@export var slot1_group : String = ""
@export var slot1_status : Status = null
@export var slot1_additional_statuses : Array[Status]

@export_group("Slot 2", "slot2_")
@export var slot2_group : String = ""
@export var slot2_status : Status = null
@export var slot2_additional_statuses : Array[Status]

@export_group("Slot 3", "slot3_")
@export var slot3_group : String = ""
@export var slot3_status : Status = null
@export var slot3_additional_statuses : Array[Status]

@export_group("Slot 4", "slot4_")
@export var slot4_group : String = ""
@export var slot4_status : Status = null
@export var slot4_additional_statuses : Array[Status]

@export_group("Slot 5", "slot5_")
@export var slot5_group : String = ""
@export var slot5_status : Status = null
@export var slot5_additional_statuses : Array[Status]

@export_group("Slot 6", "slot6_")
@export var slot6_group : String = ""
@export var slot6_status : Status = null
@export var slot6_additional_statuses : Array[Status]

@export_group("Slot 7", "slot7_")
@export var slot7_group : String = ""
@export var slot7_status : Status = null
@export var slot7_additional_statuses : Array[Status]

@export_group("Slot 8", "slot8_")
@export var slot8_group : String = ""
@export var slot8_status : Status = null
@export var slot8_additional_statuses : Array[Status]

@onready var _groups = [
    slot1_group,
    slot2_group,
    slot3_group,
    slot4_group,
    slot5_group,
    slot6_group,
    slot7_group,
    slot8_group
]

@onready var _statuses = [
    slot1_status,
    slot2_status,
    slot3_status,
    slot4_status,
    slot5_status,
    slot6_status,
    slot7_status,
    slot8_status
]

@onready var _additional_statuses = [
    slot1_additional_statuses,
    slot2_additional_statuses,
    slot3_additional_statuses,
    slot4_additional_statuses,
    slot5_additional_statuses,
    slot6_additional_statuses,
    slot7_additional_statuses,
    slot8_additional_statuses
]

func error_check() -> void:
    assert_no_children()

func tick(_dt : float) -> void:
    # These targets can't be chosen a second time
    var selected_targets = []
    for i in range(8):
        if _groups[i].is_empty() or _statuses[i] == null:
            _status_error_check(i)
            continue
        var to_apply : Array = [_statuses[i]] + _additional_statuses[i]
        var choices = get_tree().get_nodes_in_group(_groups[i])
        var valid_choices = choices.filter(func(c): return c.alive and c not in selected_targets)
        if valid_choices.is_empty():
            choices = get_tree().get_nodes_in_group("players")
            valid_choices = choices.filter(func(c): return c.alive)
            if valid_choices.is_empty():
                continue
        var chosen_one : Entity = valid_choices.pick_random()
        selected_targets.append(chosen_one)
        for s in to_apply:
            chosen_one.add_status(s)
    finish()

func _status_error_check(idx : int):
    if _statuses[idx] == null and not _groups[idx].is_empty():
        print("warning: no status assigned to group ",
                _groups[idx], ", slot ", idx+1)
    if _statuses[idx] != null:
        print("warning: no group assigned to non-null status ",
                _statuses[idx].display_name, ", slot ", idx+1)
    if not _additional_statuses[idx].is_empty():
        print("warning: no group assigned to additional statuses ",
                _additional_statuses[idx].front().display_name, ", slot ", idx+1)
