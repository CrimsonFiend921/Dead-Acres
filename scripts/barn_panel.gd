class_name BarnPanel
extends ColorRect
## Shows what the barn holds and sells it. Covers the screen; a tap outside the
## panel closes it.

signal sold(crop_id: StringName, amount: int)
signal sold_everything

const ICON_SIZE := Vector2(96, 96)
const NAME_WIDTH := 220.0
const SELL_SIZE := Vector2(170, 88)

var _count := HudStyle.label("", 40)
var _rows: Dictionary[StringName, Dictionary] = {}
var _sell_everything := _make_button("", Vector2(0, 110), 42)


## `crops` maps a crop id to its display name.
func setup(crops: Dictionary[StringName, String]) -> void:
	hide()
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var panel := PanelContainer.new()
	var style := HudStyle.box(HudStyle.CARD, HudStyle.BORDER, 10)
	style.set_content_margin_all(40)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 20)
	panel.add_child(rows)
	rows.add_child(HudStyle.label("Beginner barn", 60))
	rows.add_child(_count)
	for id in crops:
		rows.add_child(_make_row(id, crops[id]))
	_sell_everything.pressed.connect(sold_everything.emit)
	rows.add_child(_sell_everything)
	var close := _make_button("Close", Vector2(0, 88), 38, HudStyle.PANEL)
	close.pressed.connect(hide)
	rows.add_child(close)


func open(barn: Barn) -> void:
	refresh(barn)
	show()


func refresh(barn: Barn) -> void:
	_count.text = "%d / %d crops stored" % [barn.stored(), barn.capacity()]
	for id in _rows:
		var amount: int = barn.crops.get(id, 0)
		var row := _rows[id]
		row["amount"].text = "x%d" % amount
		row["about"].modulate.a = 1.0 if amount > 0 else 0.4
		row["one"].disabled = amount == 0
		row["all"].disabled = amount == 0
	var worth := barn.worth()
	_sell_everything.disabled = worth == 0
	_sell_everything.text = "Sell everything for %d gold" % worth if worth > 0 else "Nothing to sell yet"


func _make_row(id: StringName, crop_name: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	var about := HBoxContainer.new()
	about.add_theme_constant_override("separation", 18)
	about.add_child(HudStyle.picture(Sprites.crop_stages(id)[Plot.Stage.HARVESTED], ICON_SIZE))
	var words := VBoxContainer.new()
	words.custom_minimum_size.x = NAME_WIDTH
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 0)
	var title := HudStyle.label(crop_name, 38)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	words.add_child(title)
	var price := HBoxContainer.new()
	price.add_child(HudStyle.coin(34))
	price.add_child(HudStyle.label("%d each" % Prices.CROPS[id], 30))
	words.add_child(price)
	about.add_child(words)
	var amount := HudStyle.label("", 44)
	amount.custom_minimum_size.x = 110
	about.add_child(amount)
	row.add_child(about)
	var one := _make_button("Sell 1", SELL_SIZE, 36)
	one.pressed.connect(sold.emit.bind(id, 1))
	row.add_child(one)
	var all := _make_button("Sell all", SELL_SIZE, 36)
	all.pressed.connect(func() -> void: sold.emit(id, Barn.ALL))
	row.add_child(all)
	_rows[id] = {"about": about, "amount": amount, "one": one, "all": all}
	return row


func _make_button(title: String, minimum: Vector2, font_size: int, color := HudStyle.GO) -> Button:
	var button := Button.new()
	button.text = title
	button.custom_minimum_size = minimum
	button.size_flags_vertical = SIZE_SHRINK_CENTER
	button.focus_mode = FOCUS_NONE
	button.add_theme_font_size_override("font_size", font_size)
	HudStyle.color_text(button)
	HudStyle.style_button(button, color)
	return button


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click and click.button_index == MOUSE_BUTTON_LEFT and not click.pressed:
		hide()
