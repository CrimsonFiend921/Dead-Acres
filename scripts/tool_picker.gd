class_name ToolPicker
extends HBoxContainer
## The tool cards in the bottom menu: what the player can place or remove.

signal plot_pressed
signal barn_pressed
signal remove_pressed

var _plot := PictureCard.new("Place plot", Plot.SOIL)
var _barn := PictureCard.new("Build barn", Barn.TEXTURE)
var _remove := PictureCard.new("Remove", preload("res://assets/sprites/ui/close.png"))


func _init() -> void:
	add_theme_constant_override("separation", SeedPicker.GAP)
	_plot.pressed.connect(plot_pressed.emit)
	_barn.pressed.connect(barn_pressed.emit)
	_remove.pressed.connect(remove_pressed.emit)
	for card: PictureCard in [_plot, _barn, _remove]:
		add_child(card)


## Greys out the tools that have nothing to do right now.
func refresh(has_room: bool, has_barn: bool, can_remove: bool) -> void:
	_plot.set_enabled(has_room)
	_barn.set_enabled(not has_barn)
	_barn.text = "Barn built" if has_barn else "Build barn"
	_remove.set_enabled(can_remove)
