class_name ToolPicker
extends HBoxContainer
## The tool cards in the bottom menu: what the player can do to placed things.

signal move_pressed
signal dig_pressed
signal remove_pressed

var _move := PictureCard.new("Move", preload("res://assets/sprites/ui/arrow.png"))
var _dig := PictureCard.new("Dig up", preload("res://assets/sprites/effects/dirt_particles.png"))
var _remove := PictureCard.new("Remove", preload("res://assets/sprites/ui/close.png"))


func _init() -> void:
	add_theme_constant_override("separation", CardTabs.GAP)
	_move.pressed.connect(move_pressed.emit)
	_dig.pressed.connect(dig_pressed.emit)
	_remove.pressed.connect(remove_pressed.emit)
	for card: PictureCard in [_move, _dig, _remove]:
		add_child(card)


## Greys out the tools that have nothing to do right now.
func refresh(has_things: bool, has_growing_crops: bool) -> void:
	_move.set_enabled(has_things)
	_dig.set_enabled(has_growing_crops)
	_remove.set_enabled(has_things)
