class_name CropCare
extends HBoxContainer
## Two buttons over a growing crop the player tapped: water it, or give it a bag
## of Zomb-Gro. They come and go together with the time the crop still needs.

const ZOMB_GRO := &"zomb_gro"
const ZOMB_GRO_TITLE := "Zomb-Gro"
const WATER_ALL := &"water_all"
const WATER_ALL_TITLE := "Water all"
const CAN := preload("res://assets/sprites/tools/watering_can.png")
const BAG := preload("res://assets/sprites/tools/fertilizer.png")
const CHECK := preload("res://assets/sprites/ui/check.png")
## How much of its whole time a crop skips.
const WATER_BOOST := 0.15
const FEED_BOOST := 0.5
const MOST_WAVES := 60.0
const WATER_DROPS := Color("7cc7f2")
const FEED_DROPS := Color("9be04a")

const BUTTON_SIZE := 124.0
const PICTURE_MARGIN := 14.0
## The room between the head of the crop and the buttons.
const GAP := 18.0
## How close the buttons get to the edges of the screen, and to the icons that
## stand along its sides down to ICONS_BOTTOM.
const EDGE := 20.0
const ICONS_SIDE := 220.0
const ICONS_BOTTOM := 720.0
const TOP := 250.0
const BOTTOM := 300.0

var farm: Farm

var _plot: Plot
var _cell := Ground.NO_CELL
var _water := _make_button(CAN)
var _feed := _make_button(BAG)
var _marks: Dictionary[Button, TextureRect] = {}
var _bags := HudStyle.label("", 36)


func _init(of: Farm) -> void:
	farm = of
	hide()
	mouse_filter = MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 22)
	for button: Button in [_water, _feed]:
		add_child(button)
		var mark := HudStyle.picture(CHECK, Vector2(52, 52))
		mark.position = Vector2(BUTTON_SIZE - 46.0, -8.0)
		button.add_child(mark)
		_marks[button] = mark
	HudStyle.outline(_bags, 12)
	_bags.position = Vector2(12, BUTTON_SIZE - 50.0)
	_feed.add_child(_bags)
	_water.pressed.connect(func() -> void:
		if water(_cell):
			_say("Watered! Ripe in %s."))
	_feed.pressed.connect(_give_bag)


func open(cell: Vector2i) -> void:
	_cell = cell
	_plot = farm.plots[cell]
	if not _plot.is_watered:
		farm._guide.suggest(&"watering")
	follow()


## Stays over the crop while its time is in view.
func follow() -> void:
	visible = is_instance_valid(_plot) and farm.plots.get(_cell) == _plot and _plot.is_peeking() \
		and farm.mode == Farm.Mode.WORK and farm._menu.current.is_empty() and not farm._icons.is_open and farm._invasion == null
	if not visible:
		return
	_feed.visible = farm.experience.level >= Unlocks.level_of(ZOMB_GRO) or farm.inventory.amount(ZOMB_GRO) > 0
	_show_done(_water, _plot.is_watered)
	_show_done(_feed, _plot.is_fed)
	var bags := farm.inventory.amount(ZOMB_GRO)
	_bags.text = "x%d" % bags if bags > 0 else "+"
	_bags.visible = not _plot.is_fed
	reset_size()
	var head := farm._view.screen_spot(_plot.position + Vector2(0, _plot.crop_top()))
	var screen := farm.get_viewport_rect().size
	var top := clampf(head.y - size.y - GAP, TOP, screen.y - BOTTOM - size.y)
	var side := ICONS_SIDE if top < ICONS_BOTTOM else EDGE
	position = Vector2(clampf(head.x - size.x / 2.0, side, screen.x - side - size.x), top)


## The watering can, for the hand of the tutorial.
func water_spot() -> Vector2:
	return _water.get_global_rect().get_center()


## Whether the tutorial can point at the watering can for this plot.
func offers_water(plot: Plot) -> bool:
	return visible and _plot == plot and not plot.is_watered


## Waters one crop. Returns false if it doesn't need any.
func water(cell: Vector2i) -> bool:
	if not farm.plots.has(cell) or not farm.plots[cell].is_growing() or farm.plots[cell].is_watered:
		return false
	farm.plots[cell].water(WATER_BOOST * (WeeklyEvents.WATER_TIMES if farm.event.is_on(WeeklyEvents.RAIN) else 1.0))
	farm.plots[cell].sprinkle(CAN, WATER_DROPS)
	farm.records.add(&"crops_watered")
	_finish(cell, "water")
	farm._guide.mark_seen(&"watering")
	return true


func dry_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	cells.assign(farm.plots.keys().filter(func(cell: Vector2i) -> bool:
		return farm.plots[cell].is_growing() and not farm.plots[cell].is_watered))
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x + a.y < b.x + b.y)
	return cells


## From the back of the farm to the front.
func water_all() -> void:
	farm._menu.close()
	var count := 0
	var cells := dry_cells()
	# A few seconds, however large the farm is.
	var at_once := maxi(1, ceili(cells.size() / MOST_WAVES))
	for cell in cells:
		# The player can start something else meanwhile.
		if farm.mode != Farm.Mode.WORK or farm._invasion:
			return
		if water(cell):
			count += 1
			if count % at_once > 0:
				continue
			await farm.get_tree().create_timer(Farm.HARVEST_WAVE).timeout
	if count > 0:
		farm._hint.text = "%d crops watered!" % count if count > 1 else "1 crop watered!"


func _give_bag() -> void:
	if not is_instance_valid(_plot) or not _plot.is_growing() or _plot.is_fed:
		return
	if farm.inventory.amount(ZOMB_GRO) == 0:
		farm._open_shop(ZOMB_GRO)
		return
	farm.inventory.use(ZOMB_GRO)
	_plot.feed(FEED_BOOST)
	_plot.sprinkle(BAG, FEED_DROPS)
	_finish(_cell, "place")
	farm._guide.mark_seen(ZOMB_GRO)
	_say("Zomb-Gro works! Ripe in %s.")


func _finish(cell: Vector2i, sound: String) -> void:
	farm._send_farmer(cell, &"pick")
	Sound.play(sound)
	farm._saver.save_soon()


func _say(text: String) -> void:
	_plot.peek()
	farm._hint.text = text % PlotSign.brief_time(_plot.seconds_left())


func _show_done(button: Button, is_done: bool) -> void:
	button.disabled = is_done
	button.get_child(0).modulate.a = 0.4 if is_done else 1.0
	_marks[button].visible = is_done


static func _make_button(texture: Texture2D) -> Button:
	var button := HudStyle.button("", Vector2(BUTTON_SIZE, BUTTON_SIZE), 30, HudStyle.CARD)
	for style_name in ["normal", "hover", "pressed", "disabled"]:
		(button.get_theme_stylebox(style_name) as StyleBoxFlat).set_corner_radius_all(roundi(BUTTON_SIZE / 2.0))
	var picture := HudStyle.picture(texture, Vector2.ZERO)
	button.add_child(picture)
	picture.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, roundi(PICTURE_MARGIN))
	return button
