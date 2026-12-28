class_name LevelPanel
extends Dialog
## Celebrates a new level and shows what it unlocked.

const PICTURE_SIZE := Vector2(130, 130)
const COLUMNS := 3

var _news := HudStyle.label("", 38)
var _grid := GridContainer.new()


func _init() -> void:
	super("", "Hooray!")
	rows.add_child(HudStyle.picture(preload("res://assets/sprites/menus/effect_levelup_starburst.png"), Vector2(420, 260)))
	rows.add_child(_news)
	_grid.columns = COLUMNS
	_grid.size_flags_horizontal = SIZE_SHRINK_CENTER
	_grid.add_theme_constant_override("h_separation", 30)
	_grid.add_theme_constant_override("v_separation", 20)
	rows.add_child(_grid)


## `unlocked` maps the name of each new thing to its picture.
func open(level: int, unlocked: Dictionary[String, Texture2D]) -> void:
	set_title("Level %d!" % level)
	_news.text = "New in the Store:" if not unlocked.is_empty() else "Your farm is the talk of the valley."
	for old in _grid.get_children():
		old.queue_free()
	for title in unlocked:
		var thing := VBoxContainer.new()
		thing.add_child(HudStyle.picture(unlocked[title], PICTURE_SIZE))
		thing.add_child(HudStyle.label(title, 32))
		_grid.add_child(thing)
	popup()
