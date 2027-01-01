class_name LevelsPanel
extends Dialog
## What the levels opened up, and what they paid. Levels that bring nothing are left out. What
## is still ahead is only a row of chained boxes.
## A tap on the level at the top of the screen shows it.

const PER_PAGE := 5
const ROW_SIZE := Vector2(900, 172)
const LEVEL_WIDTH := 150.0
const THING_WIDTH := 116.0
## For a level with one new thing.
const ONLY_WIDTH := 170.0
const PICTURE_SIZE := Vector2(92, 92)
const BOX_SIZE := Vector2(116, 116)
## The brains of a level get less room than what it unlocks.
const BRAINS_WIDTH := 70.0
const GOLD_WIDTH := 120.0
const PERK_WIDTH := 400.0
## For a bonus beside something new.
const SHARED_WIDTH := 210.0
const TURN_SIZE := 104.0

var _level := 1
var _page := 0
var _next := 2
var _progress := HudStyle.label("", 36)
var _list := VBoxContainer.new()
var _page_text := HudStyle.label("", 34)
var _back := HudStyle.icon_button(preload("res://assets/sprites/stall/round_back.png"), TURN_SIZE)
var _turn := HudStyle.icon_button(preload("res://assets/sprites/stall/round_next.png"), TURN_SIZE)


func _init() -> void:
	super("")
	rows.add_child(_progress)
	_list.add_theme_constant_override("separation", 14)
	rows.add_child(_list)
	var pages := HBoxContainer.new()
	pages.alignment = BoxContainer.ALIGNMENT_CENTER
	_page_text.custom_minimum_size.x = 180.0
	pages.add_child(_back)
	pages.add_child(_page_text)
	pages.add_child(_turn)
	rows.add_child(pages)
	_back.pressed.connect(_turn_page.bind(-1))
	_turn.pressed.connect(_turn_page.bind(1))


## Starts at the page with the next level on it.
func open(experience: Experience) -> void:
	_level = experience.level
	set_title(Experience.rank(_level))
	_progress.text = experience.title()
	_next = Experience.next_reward(_level)
	_page = maxi(0, _listed().find(_next)) / PER_PAGE if _next > 0 else _pages() - 1
	refresh()
	popup()


func _turn_page(by: int) -> void:
	_page = posmod(_page + by, _pages())
	refresh()


func refresh() -> void:
	for old in _list.get_children():
		_list.remove_child(old)
		old.queue_free()
	for level in _listed().slice(_page * PER_PAGE, (_page + 1) * PER_PAGE):
		_list.add_child(_make_row(level))
	_page_text.text = "%d / %d" % [_page + 1, _pages()]


func _pages() -> int:
	return ceili(float(_listed().size()) / PER_PAGE)


## The first level, and all that bring something.
static func _listed() -> Array:
	return [1] + range(Experience.REWARD_STEP, Experience.MAX_LEVEL + 1, Experience.REWARD_STEP)


func _make_row(level: int) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = ROW_SIZE
	var is_next := level == _next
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
	var unlocked := Unlocks.listed_at(level) if level <= _level else Unlocks.at_level(level)
	var perk := Perks.at_level(level)
	if level == 1:
		unlocked = [&"carrot", &"sunflower", &"fence", &"flowers"]
	for id in unlocked:
		if level > _level:
			things.add_child(Secret.box(Sprites.crop.bind(id) if Prices.CROPS.has(id) else LevelPanel.picture_of.bind(id), BOX_SIZE))
			continue
		things.add_child(_make_thing(LevelPanel.picture_of(id), LevelPanel.name_of(id), minf(THING_WIDTH if unlocked.size() > 1 else ONLY_WIDTH, (640.0 if perk.is_empty() else PERK_WIDTH - SHARED_WIDTH) / unlocked.size())))
	if level > _level:
		if not perk.is_empty():
			things.add_child(Secret.box(Perks.PICTURES[perk], BOX_SIZE))
		return card
	if not perk.is_empty():
		things.add_child(_make_thing(Perks.PICTURES[perk], Perks.TEXTS[perk], PERK_WIDTH if unlocked.is_empty() else SHARED_WIDTH))
		row.add_child(_make_thing(HudStyle.COIN, "+%s" % HudStyle.number(Perks.gold(level)), GOLD_WIDTH))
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
