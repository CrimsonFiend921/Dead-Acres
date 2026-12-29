class_name MenuIcons
extends Control
## The icons around the edges of the farm. Each one opens its bottom menu.
## What the player uses all the time sits along the bottom, near the thumbs.
## What they visit now and then sits near the top, clear of the farm.

signal icon_pressed(menu: StringName)

const BUTTON_SIZE := Vector2(196, 212)
const EDGE := 18.0
const TOP := 268.0
const BOTTOM := 40.0
const GAP := 16
const PRESSED_SCALE := 0.9
## Where the titles are painted, as a part of the picture.
const TITLE_PART := Rect2(0.03, 0.755, 0.94, 0.245)
const RIBBON := Color("2b2f45")

## Where the chosen crop goes on the front of the seed bag.
const BAG_FRONT := Rect2(74, 85, 68, 68)
## Only the head of the grown sunflower: harvesting one leaves a plain seed.
const SUNFLOWER_HEAD := Rect2(0, 0, 132, 133)

## Shown in the open menu. The icons have their titles in the picture.
const TITLES: Dictionary[StringName, String] = {
	&"seeds": "Seeds",
	&"building": "Building",
	&"tools": "Tools",
	&"zombies": "Zombies",
	&"invasion": "Invasion",
	&"closet": "Closet",
	&"zompedia": "Zompedia",
	&"store": "Store",
	&"goals": "Goals",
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
}

var _buttons: Dictionary[StringName, TextureButton] = {}
var _seed := TextureRect.new()
var _goals_mark := HudStyle.label("", 38)


func _ready() -> void:
	var your_things := _add_group(VBoxContainer.new(), [&"closet", &"zompedia"])
	your_things.set_anchors_and_offsets_preset(PRESET_TOP_LEFT, PRESET_MODE_MINSIZE)
	your_things.position += Vector2(EDGE, TOP)
	var store := _add_group(VBoxContainer.new(), [&"store", &"goals"])
	store.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT, PRESET_MODE_MINSIZE)
	store.position += Vector2(-EDGE, TOP)
	var farm_work := _add_group(HBoxContainer.new(),
		[&"seeds", &"building", &"tools", &"zombies", &"invasion"])
	farm_work.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM, PRESET_MODE_MINSIZE)
	farm_work.position.y -= BOTTOM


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


## Where the arrow of the tutorial points for this icon.
func spot(menu: StringName) -> Rect2:
	return _buttons[menu].get_global_rect().grow(-24)


## Shows how many goals have a reward to collect.
func show_reached_goals(count: int) -> void:
	_goals_mark.text = str(count)
	_goals_mark.visible = count > 0


func _add_group(group: BoxContainer, menus: Array[StringName]) -> BoxContainer:
	group.mouse_filter = MOUSE_FILTER_IGNORE
	group.add_theme_constant_override("separation", GAP)
	for menu in menus:
		group.add_child(_make_icon(menu))
	add_child(group)
	return group


func _make_icon(menu: StringName) -> TextureButton:
	var button := TextureButton.new()
	_buttons[menu] = button
	button.name = String(menu).capitalize()
	button.texture_normal = PICTURES[menu]
	button.ignore_texture_size = true
	button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	button.custom_minimum_size = BUTTON_SIZE
	button.pivot_offset = BUTTON_SIZE / 2.0
	button.material = _light_edge()
	button.button_down.connect(_squash.bind(button, PRESSED_SCALE))
	button.button_up.connect(_squash.bind(button, 1.0))
	button.pressed.connect(icon_pressed.emit.bind(menu))
	var ribbon := HudStyle.box(RIBBON, HudStyle.CARD, 3)
	ribbon.set_corner_radius_all(16)
	button.add_child(TitlePlate.new(TITLES[menu], TITLE_PART, BUTTON_SIZE, 34, ribbon))
	if menu == &"seeds":
		_seed.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_seed.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_seed.mouse_filter = MOUSE_FILTER_IGNORE
		_seed.position = BAG_FRONT.position
		_seed.size = BAG_FRONT.size
		button.add_child(_seed)
	if menu == &"goals":
		_goals_mark.add_theme_stylebox_override("normal", HudStyle.box(HudStyle.GO, HudStyle.TEXT, 5))
		_goals_mark.custom_minimum_size = Vector2(62, 62)
		_goals_mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_goals_mark.position = Vector2(BUTTON_SIZE.x - 66, 0)
		_goals_mark.hide()
		button.add_child(_goals_mark)
	return button


static func _light_edge() -> ShaderMaterial:
	var edge := ShaderMaterial.new()
	edge.shader = preload("res://assets/shaders/light_edge.gdshader")
	return edge


func _squash(button: TextureButton, to: float) -> void:
	create_tween().tween_property(button, "scale", Vector2.ONE * to, 0.08)
