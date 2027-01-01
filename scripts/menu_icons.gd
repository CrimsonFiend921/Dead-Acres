class_name MenuIcons
extends Control
## The buttons on the farm: the Store, the planks that open the menu with everything
## else, and the seed in use, which is a short way to the seeds.

signal icon_pressed(menu: StringName)
## The player has planted enough.
signal done_pressed

const BUTTON_SIZE := Vector2(196, 212)
const EDGE := 18.0
const CLOCK_WIDTH := 176.0
## What is in the menu behind the planks. The last ones are
## smaller.
const IN_MENU: Array[StringName] = [&"seeds", &"building", &"tools", &"zombies", &"invasion", &"closet", &"zompedia", &"goals"]
const COLUMNS := 4
const SMALL: Dictionary[StringName, Texture2D] = {
	&"roadmap": preload("res://assets/icons/roadmap.png"),
	&"trophies": preload("res://assets/icons/trophies.png"),
	&"high_score": preload("res://assets/sprites/hud/high_score.png"),
	&"photo": preload("res://assets/icons/camera.png"),
	&"upgrade": preload("res://assets/icons/upgrade.png"),
	&"settings": preload("res://assets/sprites/menus/icon_settings.png"),
	&"home": preload("res://assets/sprites/menus/icon_home.png"),
}
const SMALL_COLUMNS := 2
const SMALL_SIZE := Vector2(408, 104)
## A phone on its side has less height for the four rows of them.
const SIDE_SMALL := 80.0
const SIDE_GAP := 8
const SMALL_MARGIN := 26.0
const PLANKS := preload("res://assets/icons/menu.png")
const PLANKS_SIZE := Vector2(184, 164)
const SEED_SIZE := Vector2(148, 164)
const DONE_SIZE := Vector2(320, 128)
## The one-tap buttons come back a moment after Done, so that a second tap doesn't hit them.
const BACK_SECONDS := 0.5
const POP_SECONDS := 0.15
const TOP := 268.0
const SIDE_TOP := 226.0
const BOTTOM := 40.0
const SIDE_BOTTOM := 24.0
const GAP := 16
## Between the buttons at the right edge.
const UNDER := 10.0
const BADGE := preload("res://assets/sprites/stall/badge.png")
const PANEL_PADDING := 58.0
const SHUTTERS: Array[Texture2D] = [preload("res://assets/sprites/stall/shutter_left.png"), preload("res://assets/sprites/stall/shutter_right.png")]
const FINGERS := preload("res://assets/sprites/stall/fingers.png")
const PRESSED_SCALE := 0.9
## The pictures leave this part free for the wooden sign with the name.
const TITLE_PART := Rect2(0.02, 0.765, 0.96, 0.235)
const SIGN := preload("res://assets/sprites/hud/sign.png")

## Where the chosen crop goes on the front of the seed bag.
const BAG_FRONT := Rect2(70, 94, 50, 50)
## Only the head of the grown sunflower: harvesting one leaves a plain seed.
const SUNFLOWER_HEAD := Rect2(0, 0, 132, 133)

## Shown in the open menu and on the signs of the icons.
const TITLES: Dictionary[StringName, String] = {
	&"seeds": "Seeds",
	&"building": "Building",
	&"tools": "Tools",
	&"zombies": "Zombies",
	&"invasion": "Invasion",
	&"closet": "Closet",
	&"zompedia": "Zompedia",
	&"store": "Store",
	&"shop": "Shop",
	&"goals": "Goals",
	&"roadmap": "Roadmap",
	&"trophies": "Trophies",
	&"high_score": "High Score",
	&"photo": "Farm photo",
	&"upgrade": "Upgrade",
	&"settings": "Settings",
	&"home": "Home",
	&"edit": "Edit",
}
const PICTURES: Dictionary[StringName, Texture2D] = {
	&"seeds": preload("res://assets/icons/seeds.png"),
	&"building": preload("res://assets/icons/building.png"),
	&"tools": preload("res://assets/icons/tools.png"),
	&"zombies": preload("res://assets/icons/zombies.png"),
	&"invasion": preload("res://assets/icons/invasion.png"),
	&"closet": preload("res://assets/icons/closet.png"),
	&"zompedia": preload("res://assets/icons/zompedia.png"),
	&"store": preload("res://assets/icons/store.png"),
	&"goals": preload("res://assets/icons/goals.png"),
	&"edit": preload("res://assets/sprites/hud/edit.png"),
}

var _buttons: Dictionary[StringName, TextureButton] = {}
var _small: Dictionary[StringName, Button] = {}
var _seed := TextureRect.new()
var _goals_marks: Array[Label] = []
## Whether the menu behind the planks is open.
var is_open := false

var _panel := PanelContainer.new()
var _small_rows := VBoxContainer.new()
var _small_grid := GridContainer.new()
var store: TextureButton
## The pencil under the Store. It stands on its own on the screen, because it also ends
## the editing, when the other buttons are gone.
var pencil := _make_icon(&"edit")
## The boosters that help right now, under the pencil, or beside the Store when the phone
## is on its side.
var clock := BoosterClock.new()
## The one-tap buttons between the seeds and the planks.
var field := FieldButtons.new()
var _planks := _make_picture_button(PLANKS, PLANKS_SIZE)
var _seed_button := HudStyle.button("", SEED_SIZE, 34, HudStyle.CARD)
var _seed_bag := HudStyle.picture(null, SEED_SIZE - Vector2(32, 32))
var _seed_count := HudStyle.label("", 36)
var _pop: Tween
## Puts the seed in the player's hand away.
var _done := HudStyle.button("Done", DONE_SIZE, 42, HudStyle.GO)
var _come_back: Tween


func _ready() -> void:
	store = _make_icon(&"store")
	add_child(store)
	clock.name = "Boosters"
	add_child(clock)
	_planks.name = "Menu"
	_planks.pressed.connect(func() -> void: set_open(not is_open))
	_add_goals_mark(_planks, Vector2(PLANKS_SIZE.x - 50, -12))
	add_child(_planks)
	_seed_button.name = "SeedInUse"
	_seed_button.pressed.connect(icon_pressed.emit.bind(&"seeds"))
	_seed_bag.position = Vector2(16, 16)
	_seed_button.add_child(_seed_bag)
	HudStyle.outline(_seed_count, 12)
	_seed_count.position = Vector2(14, SEED_SIZE.y - 60)
	_seed_button.add_child(_seed_count)
	add_child(_seed_button)
	field.name = "Field"
	add_child(field)
	_done.pressed.connect(done_pressed.emit)
	_done.hide()
	add_child(_done)
	_add_panel()
	fit_screen()


## Puts everything in its corner, away from the camera hole.
func fit_screen() -> void:
	var is_wide := Shape.is_wide(self)
	var insets := Shape.insets(self)
	var bottom := SIDE_BOTTOM if is_wide else BOTTOM
	store.size = BUTTON_SIZE
	store.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT, PRESET_MODE_KEEP_SIZE)
	store.position += Vector2(-EDGE - insets.y, SIDE_TOP if is_wide else TOP)
	clock.size = Vector2(CLOCK_WIDTH, 0)
	clock.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT, PRESET_MODE_KEEP_SIZE)
	if is_wide:
		clock.position += Vector2(-EDGE - insets.y - BUTTON_SIZE.x - UNDER, SIDE_TOP)
	else:
		clock.position += Vector2(-EDGE - insets.y, TOP + 2.0 * (BUTTON_SIZE.y + UNDER))
	pencil.size = BUTTON_SIZE
	pencil.position = store.position + Vector2(0, BUTTON_SIZE.y + UNDER)
	_planks.size = PLANKS_SIZE
	_planks.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT, PRESET_MODE_KEEP_SIZE)
	_planks.position -= Vector2(EDGE + insets.y, bottom)
	_seed_button.size = SEED_SIZE
	_seed_button.set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT, PRESET_MODE_KEEP_SIZE)
	_seed_button.position += Vector2(EDGE + insets.x, -bottom)
	field.grow_vertical = GROW_DIRECTION_BEGIN
	field.set_anchors_preset(PRESET_BOTTOM_LEFT)
	field.offset_left = EDGE + insets.x + SEED_SIZE.x + GAP
	field.offset_right = field.offset_left
	field.offset_bottom = -bottom
	field.offset_top = -bottom - FieldButtons.SIZE.y
	_done.size = DONE_SIZE
	_done.set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT, PRESET_MODE_KEEP_SIZE)
	_done.position += Vector2(EDGE + insets.x + SEED_SIZE.x + GAP, -bottom - (SEED_SIZE.y - DONE_SIZE.y) / 2.0)
	for menu in _small:
		_small[menu].custom_minimum_size.y = SIDE_SMALL if is_wide else SMALL_SIZE.y
	_small_rows.add_theme_constant_override("separation", SIDE_GAP if is_wide else GAP)
	_small_grid.add_theme_constant_override("v_separation", SIDE_GAP if is_wide else GAP)
	_panel.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT, PRESET_MODE_MINSIZE)
	_panel.position -= Vector2(EDGE + insets.y, bottom + PLANKS_SIZE.y + GAP)


func set_open(open: bool) -> void:
	if open == is_open:
		return
	is_open = open
	if _pop:
		_pop.kill()
	_pop = create_tween().set_parallel()
	_panel.show()
	_panel.pivot_offset = _panel.size - Vector2(PLANKS_SIZE.x / 2.0, 0)
	if open:
		_panel.scale = Vector2.ONE * 0.8
		_panel.modulate.a = 0.0
	_pop.tween_property(_panel, "scale", Vector2.ONE * (1.0 if open else 0.8), POP_SECONDS) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_pop.tween_property(_panel, "modulate:a", 1.0 if open else 0.0, POP_SECONDS)
	# Taps go to what is behind it right away.
	_panel.mouse_behavior_recursive = MOUSE_BEHAVIOR_INHERITED if open else MOUSE_BEHAVIOR_DISABLED
	if not open:
		_pop.chain().tween_callback(_panel.hide)


## Draws the crop whose seeds are chosen on the seed bag.
func show_seed(crop_id: StringName) -> void:
	var stages := Sprites.crop_stages(crop_id)
	if crop_id == &"sunflower":
		var head := AtlasTexture.new()
		head.atlas = stages[Plot.Stage.MATURE]
		head.region = SUNFLOWER_HEAD
		_seed.texture = head
	else:
		_seed.texture = stages[Plot.Stage.HARVESTED]
	_seed_bag.texture = SeedPicker.packet(crop_id)


## How many of the chosen seeds are left, or nothing for the free ones.
func show_seed_count(text: String) -> void:
	_seed_count.text = text


## While the player holds a seed, its bag is green and Done stands beside it.
func show_holding(is_held: bool) -> void:
	HudStyle.style_button(_seed_button, HudStyle.GO if is_held else HudStyle.CARD)
	_done.visible = is_held
	if _come_back:
		_come_back.kill()
	if is_held:
		field.hide()
	elif not field.visible:
		_come_back = create_tween()
		_come_back.tween_interval(BACK_SECONDS)
		_come_back.tween_callback(field.show)


func done_spot() -> Rect2:
	return _done.get_global_rect() if _done.is_visible_in_tree() else Pointer.NOWHERE


## Where the arrow of the tutorial points for this icon.
func spot(menu: StringName) -> Rect2:
	return _small[menu].get_global_rect().grow(-16) if _small.has(menu) else _buttons[menu].get_global_rect().grow(-24)


func seed_spot() -> Rect2:
	return _seed_button.get_global_rect()


func planks_spot() -> Rect2:
	return _planks.get_global_rect().grow(-24)


## Shows how many goals have a reward to collect.
func show_reached_goals(count: int) -> void:
	for mark in _goals_marks:
		mark.text = str(count)
		mark.visible = count > 0


func _add_panel() -> void:
	var style := HudStyle.box(HudStyle.PANEL, HudStyle.BORDER, 10)
	style.set_content_margin_all(PANEL_PADDING)
	_panel.add_theme_stylebox_override("panel", style)
	_panel.draw.connect(_draw_shutters)
	var parts := VBoxContainer.new()
	parts.add_theme_constant_override("separation", 24)
	_panel.add_child(parts)
	var icons := GridContainer.new()
	icons.columns = COLUMNS
	icons.add_theme_constant_override("h_separation", GAP)
	icons.add_theme_constant_override("v_separation", GAP)
	for menu in IN_MENU:
		icons.add_child(_make_icon(menu))
	parts.add_child(icons)
	# The roadmap has a row of its own, the others stand in pairs.
	_small_rows.add_child(_make_small(&"roadmap"))
	_small_grid.columns = SMALL_COLUMNS
	_small_grid.add_theme_constant_override("h_separation", GAP)
	for menu in SMALL:
		if menu != &"roadmap":
			_small_grid.add_child(_make_small(menu))
	_small_rows.add_child(_small_grid)
	parts.add_child(_small_rows)
	add_child(_panel)
	_panel.hide()


## The shutters of the window stand open beside it, and somebody holds on to its sill.
func _draw_shutters() -> void:
	var room := _panel.size
	var tall := room.y * 0.62
	for side in 2:
		var shutter: Texture2D = SHUTTERS[side]
		var wide := tall * shutter.get_width() / shutter.get_height()
		_panel.draw_texture_rect(shutter, Rect2(12.0 + 22.0 - wide if side == 0 else room.x - 34.0, room.y * 0.17, wide, tall), false)
	for x: float in [130.0, room.x - 130.0 - FINGERS.get_width()]:
		_panel.draw_texture(FINGERS, Vector2(x, room.y - 58.0))


func _make_small(menu: StringName) -> Button:
	var button := HudStyle.button(TITLES[menu], SMALL_SIZE, 34, HudStyle.CARD)
	button.add_theme_font_size_override("font_size", HudStyle.fitting_size(TITLES[menu], 34, SMALL_SIZE.x - 88.0 - 2.0 * SMALL_MARGIN))
	for look in ["normal", "hover", "pressed"]:
		var room: StyleBox = button.get_theme_stylebox(look)
		room.content_margin_left = SMALL_MARGIN
		room.content_margin_right = SMALL_MARGIN
		room.content_margin_top = 12
		room.content_margin_bottom = 12
	button.icon = SMALL[menu]
	button.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	button.expand_icon = true
	button.add_theme_constant_override("icon_max_width", 72)
	button.pressed.connect(icon_pressed.emit.bind(menu))
	_small[menu] = button
	return button


func _add_goals_mark(button: Control, at: Vector2) -> void:
	var mark := HudStyle.label("", 38)
	var badge := StyleBoxTexture.new()
	badge.texture = BADGE
	mark.add_theme_stylebox_override("normal", badge)
	HudStyle.outline(mark, 12)
	mark.custom_minimum_size = Vector2(66, 66)
	mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mark.position = at
	mark.hide()
	button.add_child(mark)
	_goals_marks.append(mark)


func _make_picture_button(texture: Texture2D, room: Vector2) -> TextureButton:
	var button := TextureButton.new()
	button.texture_normal = texture
	button.ignore_texture_size = true
	button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	button.custom_minimum_size = room
	button.pivot_offset = room / 2.0
	button.material = _light_edge()
	button.button_down.connect(_squash.bind(button, PRESSED_SCALE))
	button.button_up.connect(_squash.bind(button, 1.0))
	return button


func _make_icon(menu: StringName) -> TextureButton:
	var button := _make_picture_button(PICTURES[menu], BUTTON_SIZE)
	_buttons[menu] = button
	button.name = String(menu).capitalize()
	button.pressed.connect(icon_pressed.emit.bind(menu))
	var board := StyleBoxTexture.new()
	board.texture = SIGN
	button.add_child(TitlePlate.new(TITLES[menu], TITLE_PART, BUTTON_SIZE, 34, board, false))
	if menu == &"seeds":
		_seed.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_seed.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_seed.mouse_filter = MOUSE_FILTER_IGNORE
		_seed.position = BAG_FRONT.position
		_seed.size = BAG_FRONT.size
		button.add_child(_seed)
	if menu == &"goals":
		_add_goals_mark(button, Vector2(BUTTON_SIZE.x - 66, 0))
	return button


static func _light_edge() -> ShaderMaterial:
	var edge := ShaderMaterial.new()
	edge.shader = preload("res://assets/shaders/light_edge.gdshader")
	return edge


func _squash(button: TextureButton, to: float) -> void:
	create_tween().tween_property(button, "scale", Vector2.ONE * to, 0.08)
