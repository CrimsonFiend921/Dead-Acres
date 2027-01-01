class_name TrophiesPanel
extends Dialog
## The trophy shelves. A tap on a trophy the player has won puts it on the farm.

signal place_pressed(metal: StringName)

const COLUMNS := 3
const PLACE_SIZE := Vector2(296, 296)
const CUP_SIZE := Vector2(170, 112)
const SHELF_HEIGHT := 18.0
const PER_PAGE := 12

var _shelves := VBoxContainer.new()
var _count := HudStyle.label("", 34)
var _turn := HudStyle.button("", Vector2(0, 80), 34, HudStyle.CARD)
var _page := 0
var _farm: Farm


func _init() -> void:
	super("Trophies")
	rows.add_child(_count)
	_shelves.add_theme_constant_override("separation", 14)
	rows.add_child(_shelves)
	_turn.pressed.connect(func() -> void:
		_page = (_page + 1) % _pages()
		_show_page())
	rows.add_child(_turn)


func open(farm: Farm) -> void:
	_farm = farm
	_page = 0
	_show_page()
	popup()


static func _pages() -> int:
	return ceili(float(Trophies.ALL.size()) / PER_PAGE)


func _show_page() -> void:
	var farm := _farm
	_turn.text = "More trophies (%d / %d)" % [_page + 1, _pages()]
	for old in _shelves.get_children():
		_shelves.remove_child(old)
		old.queue_free()
	_count.text = "%d of %d won" % [farm.trophies.won.size(), Trophies.ALL.size()]
	var ids := Trophies.ALL.keys().slice(_page * PER_PAGE, (_page + 1) * PER_PAGE)
	for from in range(0, ids.size(), COLUMNS):
		var shelf := HBoxContainer.new()
		shelf.add_theme_constant_override("separation", 10)
		for id: StringName in ids.slice(from, from + COLUMNS):
			shelf.add_child(_make_place(id, farm))
		_shelves.add_child(shelf)


func _make_place(id: StringName, farm: Farm) -> Button:
	var about := Trophies.ALL[id]
	var is_won := id in farm.trophies.won
	if not is_won and Secret.is_hidden(about.get("from", 1), farm.experience.level):
		var secret := HudStyle.button("", PLACE_SIZE, 30, HudStyle.PANEL)
		secret.disabled = true
		secret.add_theme_stylebox_override("disabled", Stall.box(&"card_locked", 0, 0))
		var shape := Secret.shape(Trophies.picture(id), PLACE_SIZE * 0.6)
		secret.add_child(shape)
		shape.position = PLACE_SIZE * 0.2
		shape.size = PLACE_SIZE * 0.6
		return secret
	var place := HudStyle.button("", PLACE_SIZE, 30, HudStyle.SELECTED if is_won else HudStyle.PANEL)
	place.name = String(id)
	place.disabled = not is_won
	place.pressed.connect(func() -> void:
		dismiss()
		place_pressed.emit(about["metal"]))
	var parts := VBoxContainer.new()
	parts.mouse_filter = MOUSE_FILTER_IGNORE
	parts.add_theme_constant_override("separation", 0)
	place.add_child(parts)
	parts.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 12)
	var cup := HudStyle.picture(Trophies.picture(id), CUP_SIZE)
	cup.modulate = Color.WHITE if is_won else Secret.SHAPE
	parts.add_child(cup)
	# The plank it stands on.
	var plank := Panel.new()
	plank.mouse_filter = MOUSE_FILTER_IGNORE
	plank.custom_minimum_size.y = SHELF_HEIGHT
	var wood := HudStyle.box(HudStyle.BORDER, HudStyle.TEXT, 3)
	wood.set_corner_radius_all(8)
	plank.add_theme_stylebox_override("panel", wood)
	parts.add_child(plank)
	var room := PLACE_SIZE.x - 32.0
	var title := HudStyle.label(about["title"], 32)
	title.add_theme_font_size_override("font_size", HudStyle.fitting_size(about["title"], 32, room))
	parts.add_child(title)
	parts.add_child(HudStyle.paragraph(about["text"], 24, room))
	if not is_won:
		parts.add_child(HudStyle.label("%s / %s" % [HudStyle.number(Trophies.count(id, farm)), HudStyle.number(about["needs"])], 24))
	return place
