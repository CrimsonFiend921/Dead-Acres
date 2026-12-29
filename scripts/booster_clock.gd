class_name BoosterClock
extends VBoxContainer
## Small signs under the Store icon, with how long each booster still helps.

const PICTURE := 60.0
const LOOK_SECONDS := 0.5

var boosters: Boosters

var _rows: Dictionary[StringName, PanelContainer] = {}
var _times: Dictionary[StringName, Label] = {}
var _look_in := 0.0


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 8)
	for id in Boosters.ALL:
		if id == Boosters.ENERGY:
			continue
		var row := PanelContainer.new()
		row.mouse_filter = MOUSE_FILTER_IGNORE
		var style := HudStyle.box(HudStyle.CARD, HudStyle.BORDER, 4)
		style.set_content_margin_all(6)
		style.content_margin_right = 14
		row.add_theme_stylebox_override("panel", style)
		var parts := HBoxContainer.new()
		parts.mouse_filter = MOUSE_FILTER_IGNORE
		parts.add_child(HudStyle.picture(Boosters.picture(id), Vector2(PICTURE, PICTURE)))
		_times[id] = HudStyle.label("", 30)
		_times[id].size_flags_horizontal = SIZE_EXPAND_FILL
		parts.add_child(_times[id])
		row.add_child(parts)
		row.hide()
		add_child(row)
		_rows[id] = row


func _process(delta: float) -> void:
	_look_in -= delta
	if _look_in <= 0.0:
		refresh()


func refresh() -> void:
	_look_in = LOOK_SECONDS
	for id in _rows:
		_rows[id].visible = boosters != null and boosters.is_on(id)
		if _rows[id].visible:
			_times[id].text = PlotSign.brief_time(ceili(boosters.seconds_left(id)))
