class_name GoalsPanel
extends Dialog
## The Goals page: how far each goal is, and a button to collect its reward.

signal collect_pressed(id: StringName)

const ROW_SIZE := Vector2(900, 158)
const BRAIN := preload("res://assets/sprites/ui/brain_icon.png")
const PER_PAGE := 6
const BAR_SIZE := Vector2(560, 40)

var _goals: Goals
var _order: Array[StringName] = []
var _page := 0
var _list := VBoxContainer.new()
var _turn := HudStyle.button("", Vector2(0, 80), 34, HudStyle.CARD)


func _init() -> void:
	super("Goals")
	_list.add_theme_constant_override("separation", 14)
	rows.add_child(_list)
	rows.add_child(_turn)
	_turn.pressed.connect(func() -> void:
		_page = (_page + 1) % _pages()
		refresh())


## The order stays the same while the page is open, so nothing jumps away.
func open(goals: Goals) -> void:
	_goals = goals
	_order = goals.sorted()
	_page = 0
	refresh()
	popup()


func refresh() -> void:
	for old in _list.get_children():
		_list.remove_child(old)
		old.queue_free()
	for id in _order.slice(_page * PER_PAGE, (_page + 1) * PER_PAGE):
		_list.add_child(_make_row(id))
	_turn.text = "More goals (%d / %d)" % [_page + 1, _pages()]


func _pages() -> int:
	return ceili(float(_order.size()) / PER_PAGE)


func _make_row(id: StringName) -> Control:
	var is_finished := _goals.is_finished(id)
	var is_reached := _goals.is_reached(id)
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
	var title := HudStyle.label(_goals.title(id), 34 if _goals.title(id).length() < 32 else 30)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	words.add_child(title)
	words.add_child(_make_bar(_goals.count(id), _goals.current(id)[0]))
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
	side.add_child(_make_reward(_goals.current(id)))
	if is_reached:
		var collect := HudStyle.button("Collect", Vector2(250, 76), 36)
		collect.pressed.connect(collect_pressed.emit.bind(id))
		side.add_child(collect)
	return card


func _make_reward(step: Array) -> Control:
	var reward := HBoxContainer.new()
	reward.alignment = BoxContainer.ALIGNMENT_CENTER
	reward.add_theme_constant_override("separation", 6)
	for part: Array in [[step[1], HudStyle.COIN], [step[2], BRAIN]]:
		if part[0] > 0:
			reward.add_child(HudStyle.picture(part[1], Vector2(40, 40)))
			reward.add_child(HudStyle.label("%d " % part[0], 34))
	return reward


func _make_bar(count: int, needed: int) -> Control:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = BAR_SIZE
	bar.max_value = needed
	bar.value = count
	bar.show_percentage = false
	bar.mouse_filter = MOUSE_FILTER_IGNORE
	var trough := HudStyle.box(StatBar.TROUGH, HudStyle.BORDER, 4)
	var fill := HudStyle.box(HudStyle.GO, HudStyle.BORDER, 4)
	for style: StyleBoxFlat in [trough, fill]:
		style.set_corner_radius_all(20)
	bar.add_theme_stylebox_override("background", trough)
	bar.add_theme_stylebox_override("fill", fill)
	var text := HudStyle.label("%d / %d" % [count, needed], 26)
	HudStyle.outline(text, 10)
	text.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(text)
	return bar
