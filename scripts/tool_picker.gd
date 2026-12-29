class_name ToolPicker
extends GridContainer
## The tool cards in the bottom menu: what the player can do to placed things.

signal move_pressed
signal dig_pressed
signal remove_pressed
signal harvest_pressed

const HARVEST_ALL := &"harvest_all"
const HARVEST_TITLE := "Harvest all"
const HARVEST_PICTURE := preload("res://assets/sprites/effects/harvest_sparkle.png")

var _move := PictureCard.new("Move", preload("res://assets/sprites/ui/arrow.png"))
var _dig := PictureCard.new("Dig up", preload("res://assets/sprites/effects/dirt_particles.png"))
var _harvest := PictureCard.new(HARVEST_TITLE, HARVEST_PICTURE)
var _remove := PictureCard.new("Remove", preload("res://assets/sprites/ui/close.png"))


func _init() -> void:
	columns = CardTabs.COLUMNS
	add_theme_constant_override("h_separation", CardTabs.GAP)
	add_theme_constant_override("v_separation", CardTabs.GAP)
	_move.pressed.connect(move_pressed.emit)
	_dig.pressed.connect(dig_pressed.emit)
	_remove.pressed.connect(remove_pressed.emit)
	_harvest.pressed.connect(harvest_pressed.emit)
	for card: PictureCard in [_move, _dig, _remove, _harvest]:
		add_child(card)


## Greys out the tools that have nothing to do right now.
func refresh(has_things: bool, has_growing_crops: bool, ripe: int, level: int) -> void:
	_move.set_enabled(has_things)
	_dig.set_enabled(has_growing_crops)
	_remove.set_enabled(has_things)
	if Unlocks.level_of(HARVEST_ALL) > level:
		_harvest.set_locked(Unlocks.level_of(HARVEST_ALL))
	else:
		_harvest.set_note("%d ripe" % ripe)
		_harvest.set_enabled(ripe > 0)
