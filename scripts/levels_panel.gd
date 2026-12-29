class_name LevelsPanel
extends Dialog
## What every level opens up. A tap on the level at the top of the screen shows it.

const PER_PAGE := 5
const ROW_SIZE := Vector2(900, 172)
const LEVEL_WIDTH := 150.0
const THING_WIDTH := 116.0
const PICTURE_SIZE := Vector2(92, 92)
## The brains of a level get less room than what it unlocks.
const BRAINS_WIDTH := 70.0

var _level := 1
var _page := 0
var _progress := HudStyle.label("", 36)
var _list := VBoxContainer.new()
var _turn := HudStyle.button("", Vector2(0, 80), 34, HudStyle.CARD)


func _init() -> void:
	super("")
	rows.add_child(_progress)
	_list.add_theme_constant_override("separation", 14)
	rows.add_child(_list)
	rows.add_child(_turn)
	_turn.pressed.connect(func() -> void:
		_page = (_page + 1) % _pages()
		refresh())


## Starts at the page with the next level on it.
func open(experience: Experience) -> void:
	_level = experience.level
	set_title(Experience.rank(_level))
	_progress.text = experience.title()
	_page = (mini(_level + 1, Experience.max_level) - 1) / PER_PAGE
	refresh()
	popup()


func refresh() -> void:
	for old in _list.get_children():
		_list.remove_child(old)
		old.queue_free()
	for level in range(_page * PER_PAGE + 1, mini((_page + 1) * PER_PAGE, Experience.max_level) + 1):
		_list.add_child(_make_row(level))
	_turn.text = "More levels (%d / %d)" % [_page + 1, _pages()]


func _pages() -> int:
	return ceili(float(Experience.max_level) / PER_PAGE)


func _make_row(level: int) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = ROW_SIZE
	var is_next := level == _level + 1
	var style := HudStyle.box(HudStyle.SELECTED if is_next else HudStyle.PANEL, HudStyle.BORDER, 5)
	style.set_content_margin_all(12)
	card.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	card.add_child(row)
	var about := VBoxContainer.new()
	about.custom_minimum_size.x = LEVEL_WIDTH
	about.alignment = BoxContainer.ALIGNMENT_CENTER
	about.add_child(HudStyle.label("Level %d" % level, 36))
	if level <= _level:
		about.add_child(HudStyle.picture(preload("res://assets/sprites/ui/check.png"), Vector2(44, 44)))
	elif is_next:
		about.add_child(HudStyle.label("Next", 30))
	row.add_child(about)
	var things := HBoxContainer.new()
	things.size_flags_horizontal = SIZE_EXPAND_FILL
	things.add_theme_constant_override("separation", 2)
	row.add_child(things)
	var unlocked := Unlocks.at_level(level)
	if level == 1:
		unlocked = [&"carrot", &"sunflower", &"fence", &"flowers"]
	for id in unlocked:
		things.add_child(_make_thing(LevelPanel.picture_of(id), LevelPanel.name_of(id), minf(THING_WIDTH, 640.0 / unlocked.size())))
	if level > 1:
		var brains := _make_thing(LevelPanel.BRAIN, "+%d" % Experience.brains(level), BRAINS_WIDTH)
		row.add_child(brains)
	return card


func _make_thing(picture: Texture2D, title: String, width: float) -> Control:
	var thing := VBoxContainer.new()
	thing.alignment = BoxContainer.ALIGNMENT_CENTER
	thing.custom_minimum_size.x = width
	thing.add_theme_constant_override("separation", 0)
	thing.add_child(HudStyle.picture(picture, Vector2(minf(PICTURE_SIZE.x, width - 6.0), PICTURE_SIZE.y)))
	thing.add_child(HudStyle.label(title, HudStyle.fitting_size(title, 26, width - 4.0)))
	return thing
