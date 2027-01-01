class_name OrderPanel
extends Dialog
## The order board: what the neighbors want, what they pay, and whether the barn
## holds enough of it.

signal fill_pressed(index: int)
signal swap_pressed(index: int)
signal daily_pressed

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
	if _orders.has_daily():
		_list.add_child(_make_daily())
	for index in _orders.list.size():
		_list.add_child(_make_row(index))


## Keeps the countdown to the next order going.
func _process(delta: float) -> void:
	if not visible:
		return
	_refresh_in -= delta
	if _refresh_in <= 0.0:
		refresh(_barn)


## Five kinds of crops need more room than the others, and there is no other one to swap for.
func _make_daily() -> Control:
	var order := _orders.daily
	var card := PanelContainer.new()
	card.custom_minimum_size.x = ROW_SIZE.x
	var style := HudStyle.box(HudStyle.SELECTED, HudStyle.BORDER, 5)
	style.set_content_margin_all(20)
	card.add_theme_stylebox_override("panel", style)
	var words := VBoxContainer.new()
	card.add_child(words)
	var title := HudStyle.label("Order of the day, until midnight", 38)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	words.add_child(title)
	var crops := HBoxContainer.new()
	crops.add_theme_constant_override("separation", 14)
	words.add_child(crops)
	for id: StringName in order["wants"]:
		crops.add_child(_make_want(id, order["wants"][id], Vector2(68, 68), 30))
	var bottom := HBoxContainer.new()
	words.add_child(bottom)
	bottom.add_child(HudStyle.coin(44))
	var pay := HudStyle.label("%s   +%d XP " % [HudStyle.number(order["gold"]), order["xp"]], 36)
	bottom.add_child(pay)
	bottom.add_child(HudStyle.picture(BuyBar.BRAIN, Vector2(48, 48)))
	var brains := HudStyle.label(str(Orders.DAILY_BRAINS), 36)
	brains.size_flags_horizontal = SIZE_EXPAND_FILL
	brains.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	bottom.add_child(brains)
	var send := HudStyle.button("Send", Vector2(190, 92), 38)
	send.name = "SendDaily"
	send.disabled = not Orders.can_fill(order, _barn)
	send.pressed.connect(daily_pressed.emit)
	bottom.add_child(send)
	return card


## A crop, and how much of it is in the barn.
func _make_want(id: StringName, wanted: int, picture_size: Vector2, font_size: int) -> Control:
	var part := HBoxContainer.new()
	part.add_theme_constant_override("separation", 4)
	part.add_child(HudStyle.picture(Sprites.crop(id), picture_size))
	var held: int = _barn.crops.get(id, 0) if _barn else 0
	var amount := HudStyle.label("%d/%d" % [mini(held, wanted), wanted], font_size)
	if held >= wanted:
		amount.add_theme_color_override("font_color", ENOUGH)
	part.add_child(amount)
	return part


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
		crops.add_child(_make_want(id, order["wants"][id], CROP_SIZE, 34))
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
