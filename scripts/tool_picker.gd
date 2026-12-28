class_name ToolPicker
extends HBoxContainer
## The tool cards in the bottom menu: what the player can do to placed things.

signal remove_pressed

var _remove := PictureCard.new("Remove", preload("res://assets/sprites/ui/close.png"))


func _init() -> void:
	_remove.pressed.connect(remove_pressed.emit)
	add_child(_remove)


## Greys out the tools that have nothing to do right now.
func refresh(can_remove: bool) -> void:
	_remove.set_enabled(can_remove)
