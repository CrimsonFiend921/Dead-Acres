class_name OrderPanel
extends Dialog
## The order board: what the neighbors want, what they pay, and whether the barn
## holds enough of it.

signal fill_pressed(index: int)
signal swap_pressed(index: int)

const ROW_SIZE := Vector2(900, 236)
const CROP_SIZE := Vector2(76, 76)
const ENOUGH := Color("3f7d1c")
const REFRESH_SECONDS := 1.0

var _orders: Orders
var _barn: Barn
var _list := VBoxContainer.new()
var _refresh_in := 0.0


func _init() -> void:
	super("Order board")
	rows.add_child(HudStyle.label("Neighbors pay extra for these crops.", 34))
	_list.add_theme_constant_override("separation", 18)
	rows.add_child(_list)


func open(orders: Orders, barn: Barn) -> void:
	_orders = orders
	refresh(barn)
	popup()


func refresh(barn: Barn) -> void:
	_barn = barn
	_refresh_in = REFRESH_SECONDS
	for old in _list.get_children():
		_list.remove_child(old)
		old.queue_free()
	for index in _orders.list.size():
		_list.add_child(_make_row(index))


## Keeps the countdown to the next order going.
func _process(delta: float) -> void:
	if not visible:
		return
	_refresh_in -= delta
	if _refresh_in <= 0.0:
		refresh(_barn)


func _make_row(index: int) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = ROW_SIZE
	var style := HudStyle.box(HudStyle.PANEL, HudStyle.BORDER, 5)
	style.set_content_margin_all(20)
	card.add_theme_stylebox_override("panel", style)
	if not _orders.is_open(index):
		card.add_child(HudStyle.label("Next order in %s" % PlotSign.brief_time(_orders.seconds_left(index)), 38))
		return card
	var order := _orders.list[index]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	card.add_child(row)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(words)
	var from := HudStyle.label(order["from"], 38)
	from.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	words.add_child(from)
	var crops := HBoxContainer.new()
	crops.add_theme_constant_override("separation", 6)
	words.add_child(crops)
	for id: StringName in order["wants"]:
		var held: int = _barn.crops.get(id, 0) if _barn else 0
		var wanted: int = order["wants"][id]
		crops.add_child(HudStyle.picture(Sprites.crop_stages(id)[Plot.Stage.HARVESTED], CROP_SIZE))
		var amount := HudStyle.label("%d/%d " % [mini(held, wanted), wanted], 34)
		if held >= wanted:
			amount.add_theme_color_override("font_color", ENOUGH)
		crops.add_child(amount)
	var pay := HBoxContainer.new()
	pay.add_child(HudStyle.coin(44))
	pay.add_child(HudStyle.label("%d   +%d XP" % [order["gold"], order["xp"]], 36))
	words.add_child(pay)
	var buttons := VBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 12)
	row.add_child(buttons)
	var fill := HudStyle.button("Send", Vector2(190, 92), 38)
	fill.disabled = not Orders.can_fill(order, _barn)
	fill.pressed.connect(fill_pressed.emit.bind(index))
	buttons.add_child(fill)
	var swap := HudStyle.button("Swap", Vector2(190, 80), 34, HudStyle.CARD)
	swap.pressed.connect(swap_pressed.emit.bind(index))
	buttons.add_child(swap)
	return card
