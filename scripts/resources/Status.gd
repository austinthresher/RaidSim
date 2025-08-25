class_name Status extends Resource

enum MultipleBehavior { ## How to resolve multiple applications of a [Status]
    IGNORE, 	## Do nothing if the status is already present
    ADD,		## Add another independant instance of the status
    OVERWRITE, 	## Overwrite the existing status with the new instance
    STACK		## Increase the stack count of the existing status
}

## The human-readable name displayed in UI elements.
@export var display_name : String = "Status Effect"

## The icon used in the party list and status tray for this [Status]. Not used
## if [member Status.hidden] is [code]true[/code].
@export var icon : Texture2D

## The tooltip text displayed when the mouse hovers over the icon.
@export var tooltip : String = ""

## A unique internal name identifying this [Status]. Used to check if a
## [Character] currently has a status, etc.
@export var unique_name : StringName

## When multiple instances of this [Status] are inflicted,
## how should it be handled?
@export var multiple_behavior : MultipleBehavior = MultipleBehavior.IGNORE

## Amount of time, in seconds, before the [Status] is removed.
## Set to [code]0[/code] for a [Status] that should not be removed
## automatically.
@export var duration : float = 0.0

## Allows a status to still have a duration, but appear as if it does not.
@export var hide_duration : bool = false

## A hidden [Status] is not shown to the player in the status tray, party list,
## or log. [member Status.visual_effect] will still be applied (e.g. Limit Cut numbers).
@export var hidden : bool = false

## Can the status be removed with Esuna? Will add the white bar above the icon.
@export var esuna : bool = false

## Debuffs are shown first in the party list
@export var is_debuff : bool = false

@export var stay_when_dead : bool = false

## This scene will be added to an [Entity] when they gain this [Status].
## It will not be removed automatically.
## The root node is assumed to be a [Node3D].
@export var visual_effect : PackedScene

## Instantiate this scene when the status times out
@export var spawn_on_expiration : PackedScene

## Instantiate this scene if the status is removed another way
@export var spawn_on_other_removal : PackedScene

## Custom behavior to execute for each [StatusInstance] of this [Status].
## The following methods will be detected and called:[br][br]
## [code]added(entity, status_instance)[/code][br]
## Called when the [StatusInstance] is initially added to an [Entity].[br][br]
## [code]removed(entity, status_instance)[/code][br]
## Called when the [StatusInstance] is removed from an [Entity] for a reason other than expiring.[br][br]
## [code]removed_other(entity, status_instance)[/code][br]
## Called when the [StatusInstance] is removed from an [Entity] by any means.[br][br]
## [code]expired(entity, status_instance)[/code][br]
## Called when the [StatusInstance] is removed because [member StatusInstance.remaining]
## was reduced to [code]0[/code][br][br]
## [code]tick(entity, status_instance)[/code][br]
## Called at regular intervals while a [Entity] is affected by this [StatusInstance],
## roughly 10 times per second.[br][br]
## [code]should_remove(entity, status_instance) -> bool[/code][br]
## Can be called at any time. Should return [code]true[/code] if the [StatusInstance]
## should be removed from the [Entity].
@export var status_script : GDScript
