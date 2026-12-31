class_name GoalsPanel
extends Dialog
## The Goals page: how far each goal is, and a button to collect its reward. A second
## page has the challenges of the day.

signal collect_pressed(id: StringName)
signal challenge_pressed(index: int)
signal bonus_pressed
signal step_pressed
signal all_pressed

const ROW_SIZE := Vector2(900, 158)
const BRAIN := preload("res://assets/sprites/ui/brain_icon.png")
const STAR := preload("res://assets/sprites/ui/xp_star.png")
const PER_PAGE := 6
const GAP := 14
const BAR_SIZE := Vector2(560, 40)
## All tabs together fill one row.
const TABS_WIDTH := 900.0
const TAB_GAP := 20
const TAB_HEIGHT := 88.0
const PRIZE_SIZE := Vector2(300, 300)
const SIDE_WIDTH := 320.0
const CROP_SIZE := Vector2(112, 112)
## The pages under the tabs.
const TODAY := &"today"
const EVENT := &"event"
const GOALS := &"goals"
const MASTERY := &"mastery"
const TITLES: Dictionary[StringName, String] = {TODAY: "Today", EVENT: "Event", GOALS: "Goals", MASTERY: "Mastery"}

## The first look at a page, for its tip.
signal page_opened(shown: StringName)

var shown := GOALS

var _goals: Goals
var _challenges: Challenges
var _event: WeeklyEvents
var _has_prize := false
var _records: Records
var _level := 1
var _crops: Array[StringName] = []
var _order: Array[StringName] = []
var _page := 0
var _tabs := HBoxContainer.new()
var _tab_buttons: Dictionary[StringName, Button] = {}
var _list := VBoxContainer.new()
var _turn := HudStyle.button("", Vector2(0, 80), 34, HudStyle.CARD)
var _until := HudStyle.label("", 34)
## Once several things wait, on whatever page.
var _all := HudStyle.button("Collect all", Vector2(340, 80), 36)


func _init() -> void:
	super("Goals")
	_tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	_tabs.add_theme_constant_override("separation", TAB_GAP)
	for id in TITLES:
		_tab_buttons[id] = HudStyle.button(TITLES[id], Vector2(0, TAB_HEIGHT), 36, HudStyle.CARD)
		_tab_buttons[id].pressed.connect(_show_page.bind(id))
		_tabs.add_child(_tab_buttons[id])
	rows.add_child(_tabs)
	_list.add_theme_constant_override("separation", GAP)
	# Both pages are as tall, so that the tabs stay put.
	_list.custom_minimum_size.y = (ROW_SIZE.y + GAP) * PER_PAGE - GAP
	rows.add_child(_list)
	_until.custom_minimum_size.y = 80
	_until.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", TAB_GAP)
	for part: Control in [_until, _turn]:
		part.size_flags_horizontal = SIZE_EXPAND_FILL
		bottom.add_child(part)
	bottom.add_child(_all)
	_all.pressed.connect(all_pressed.emit)
	rows.add_child(bottom)
	_turn.pressed.connect(func() -> void:
		_page = (_page + 1) % _pages()
		refresh())


## The order stays the same while the page is open, so nothing jumps away. The
## challenges come first, unless only a goal has something to collect.
func open(goals: Goals, challenges: Challenges, event: WeeklyEvents, has_prize: bool, records: Records, level: int) -> void:
	_goals = goals
	_challenges = challenges
	_event = event
	# Winning it while the page is open must not turn it into brains.
	_has_prize = has_prize
	_records = records
	_level = level
	_order = goals.sorted(level)
	# All of them, also those of later levels, so that the player sees what is still to come.
	_crops = SeedPicker.in_order()
	var has_today := not challenges.tasks.is_empty()
	_tab_buttons[TODAY].visible = has_today
	_tab_buttons[EVENT].visible = event.is_running()
	var tabs := _tab_buttons.values().filter(func(tab: Button) -> bool: return tab.visible)
	for tab: Button in tabs:
		tab.custom_minimum_size.x = floorf((TABS_WIDTH - TAB_GAP * (tabs.size() - 1)) / tabs.size())
	popup()
	if event.is_running() and event.waiting() > 0:
		_show_page(EVENT)
		return
	_show_page(TODAY if has_today and (challenges.waiting() > 0 or goals.reached().is_empty()) else GOALS)


func _show_page(id: StringName) -> void:
	shown = id
	_page = 0
	for tab in _tab_buttons:
		HudStyle.style_button(_tab_buttons[tab], HudStyle.SELECTED if tab == id else HudStyle.CARD)
	refresh()
	page_opened.emit(id)


func refresh() -> void:
	for old in _list.get_children():
		_list.remove_child(old)
		old.queue_free()
	_all.visible = _goals.reached().size() + _challenges.waiting() + _event.waiting() > 1
	_until.visible = shown in [TODAY, EVENT]
	_turn.visible = shown not in [TODAY, EVENT] and _pages() > 1
	_turn.text = ("More goals (%d / %d)" if shown == GOALS else "More crops (%d / %d)") % [_page + 1, _pages()]
	if shown == TODAY:
		_list_challenges()
		return
	if shown == EVENT:
		_list_steps()
		return
	if shown == MASTERY:
		for id in _crops.slice(_page * PER_PAGE, (_page + 1) * PER_PAGE):
			_list.add_child(_make_crop_row(id))
		return
	for id in _order.slice(_page * PER_PAGE, (_page + 1) * PER_PAGE):
		var step := _goals.current(id)
		_list.add_child(_make_row(_goals.title(id), _goals.count(id), step[0], {"gold": step[1], "brains": step[2]},
			false, _goals.is_reached(id), collect_pressed.emit.bind(id), _goals.extra_round(id)))


## In place of the button that brought it.
func say_collected(gold: int, brains: int) -> void:
	_turn.hide()
	_until.show()
	_until.text = "Collected %s gold and %d brains!" % [HudStyle.number(gold), brains] if brains > 0 else "Collected %s gold!" % HudStyle.number(gold)
	_fit_until()


func _list_challenges() -> void:
	for index in _challenges.tasks.size():
		var task := _challenges.tasks[index]
		_list.add_child(_make_row(_challenges.title(index), _challenges.count(index), task["needs"], task,
			task["is_paid"], _challenges.is_done(index) and not task["is_paid"], challenge_pressed.emit.bind(index)))
	_list.add_child(_make_row("Bonus: finish all three", _challenges.done(), _challenges.tasks.size(), _challenges.bonus(_level),
		_challenges.is_bonus_paid, _challenges.is_bonus_waiting(), bonus_pressed.emit))
	var now := Time.get_time_dict_from_system()
	_until.text = "New challenges in %s" % PlotSign.brief_time(86400 - now["hour"] * 3600 - now["minute"] * 60 - now["second"])
	_fit_until()


## The event with its prize on top, and its three steps below.
func _list_steps() -> void:
	var about := WeeklyEvents.ALL[_event.id]
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(ROW_SIZE.x, 0)
	var style := HudStyle.box(HudStyle.CARD, HudStyle.BORDER, 5)
	style.set_content_margin_all(20)
	card.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	card.add_child(row)
	row.add_child(HudStyle.picture(Structure.texture(about["prize"]), PRIZE_SIZE))
	var words := VBoxContainer.new()
	words.size_flags_horizontal = SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 14)
	row.add_child(words)
	for line: Array in [[about["title"], 50], [about["perk"], 34], ["Prize: %s" % Structure.title(about["prize"]), 34]]:
		var label := HudStyle.label(line[0], line[1])
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.add_child(label)
	_list.add_child(card)
	for step in WeeklyEvents.STEPS.size():
		var is_paid := step < _event.paid
		_list.add_child(_make_row(_event.title(step), mini(_event.count(), _event.needs(step)), _event.needs(step),
			_event.reward(step, _has_prize), is_paid, _event.is_reached(step) and step == _event.paid, step_pressed.emit))
	_until.text = "This event ends in %s" % WeeklyEvents.time_left()
	_fit_until()


## Smaller beside the button.
func _fit_until() -> void:
	_until.add_theme_font_size_override("font_size", HudStyle.fitting_size(_until.text, 34, (ROW_SIZE.x - 380.0) if _all.visible else ROW_SIZE.x))


func _pages() -> int:
	return ceili(float(_order.size() if shown == GOALS else _crops.size()) / PER_PAGE)


## One crop with its stars, and how many harvests the next one takes.
func _make_crop_row(id: StringName) -> Control:
	var stars := Mastery.stars(id, _records)
	var card := PanelContainer.new()
	card.custom_minimum_size = ROW_SIZE
	var style := HudStyle.box(HudStyle.PANEL, HudStyle.BORDER, 5)
	style.set_content_margin_all(18)
	card.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	card.add_child(row)
	row.add_child(HudStyle.picture(Sprites.crop(id), CROP_SIZE))
	var words := VBoxContainer.new()
	words.size_flags_horizontal = SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 12)
	row.add_child(words)
	var title := HudStyle.label(Farm.CROPS[id], 34)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	words.add_child(title)
	var is_full := stars == Mastery.NEEDS.size()
	var needed := Mastery.needs(id, stars if is_full else stars + 1)
	var bar := _make_bar(mini(_records.crop_count(id), needed), needed)
	bar.custom_minimum_size.x = 380.0
	words.add_child(bar)
	var side := VBoxContainer.new()
	side.custom_minimum_size.x = SIDE_WIDTH
	side.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(side)
	var earned := StarRow.new(46)
	earned.most = Mastery.NEEDS.size()
	earned.stars = stars
	side.add_child(earned)
	var from := Unlocks.level_of(id)
	if from > _level and _records.crop_count(id) == 0:
		card.modulate.a = 0.6
		side.add_child(HudStyle.label("From level %d" % from, 30))
		return card
	var gives := Mastery.text(stars)
	side.add_child(HudStyle.label(gives if stars > 0 else "No star yet", HudStyle.fitting_size(gives, 28, SIDE_WIDTH)))
	return card


func _make_row(text: String, count: int, needed: int, pays: Dictionary, is_finished: bool, is_reached: bool, collected: Callable, extra := 0) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = ROW_SIZE
	var style := HudStyle.box(HudStyle.SELECTED if is_reached else HudStyle.PANEL, HudStyle.BORDER, 5)
	style.set_content_margin_all(18)
	card.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	card.add_child(row)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 12)
	row.add_child(words)
	var title := HudStyle.label(text, 34 if text.length() < 32 else 30)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	words.add_child(title)
	if extra > 0:
		words.add_theme_constant_override("separation", 4)
		var again := HudStyle.label("Extra round %d" % extra, 26)
		again.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		words.add_child(again)
	words.add_child(_make_bar(count, needed))
	if is_finished:
		var done := HudStyle.label("Done!", 38)
		done.custom_minimum_size.x = 250
		row.add_child(done)
		card.modulate.a = 0.6
		return card
	var side := VBoxContainer.new()
	side.custom_minimum_size.x = 250
	side.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(side)
	side.add_child(_make_reward(pays))
	if is_reached:
		var collect := HudStyle.button("Collect", Vector2(250, 76), 36)
		collect.pressed.connect(collected)
		side.add_child(collect)
	return card


func _make_reward(pays: Dictionary) -> Control:
	var reward := HBoxContainer.new()
	reward.alignment = BoxContainer.ALIGNMENT_CENTER
	reward.add_theme_constant_override("separation", 4)
	if pays.has("prize"):
		reward.add_child(HudStyle.picture(Structure.texture(pays["prize"]), Vector2(64, 64)))
		return reward
	var parts := [["gold", HudStyle.COIN], ["brains", BRAIN], ["xp", STAR]].filter(
		func(part: Array) -> bool: return pays.get(part[0], 0) > 0)
	# Three of them only fit when they are smaller.
	var size := 34 if parts.size() < 3 else 28
	for part: Array in parts:
		reward.add_child(HudStyle.picture(part[1], Vector2.ONE * (size + 6)))
		reward.add_child(HudStyle.label("%d " % pays[part[0]], size))
	return reward


func _make_bar(count: int, needed: int) -> Control:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = BAR_SIZE
	bar.max_value = needed
	bar.value = count
	bar.show_percentage = false
	bar.mouse_filter = MOUSE_FILTER_IGNORE
	var trough := HudStyle.flat(StatBar.TROUGH, HudStyle.BORDER, 4)
	trough.set_corner_radius_all(20)
	bar.add_theme_stylebox_override("background", trough)
	bar.add_theme_stylebox_override("fill", Stall.box(&"fill_green"))
	var text := HudStyle.label("%s / %s" % [HudStyle.number(count), HudStyle.number(needed)], 26)
	HudStyle.outline(text, 10)
	text.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(text)
	return bar
