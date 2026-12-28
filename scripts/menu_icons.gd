class_name MenuIcons
extends Control
## The icons around the edges of the farm. Each one opens its bottom menu.
## What the player uses all the time sits along the bottom, near the thumbs.
## What they visit now and then sits near the top, clear of the farm.

signal icon_pressed(menu: StringName)

const BUTTON_SIZE := Vector2(156, 156)
const PICTURE_MARGIN := 20
const EDGE := 36.0
const TOP := 250.0
const BOTTOM := 56.0
const GAP := 24

const TITLES: Dictionary[StringName, String] = {
	&"seeds": "Seeds",
	&"building": "Building",
	&"tools": "Tools",
	&"zombies": "Zombies",
	&"invasion": "Invasion",
	&"closet": "Closet",
	&"zompedia": "Zompedia",
	&"store": "Store",
}
const PICTURES: Dictionary[StringName, Texture2D] = {
	&"seeds": preload("res://assets/sprites/crops/carrot_seed_packet.png"),
	&"building": preload("res://assets/sprites/buildings/barn.png"),
	&"tools": preload("res://assets/icons/tools.svg"),
	&"zombies": preload("res://assets/sprites/zombies/shambo_idle.png"),
	&"invasion": preload("res://assets/icons/invasion.svg"),
	&"closet": preload("res://assets/icons/closet.svg"),
	&"zompedia": preload("res://assets/icons/zompedia.svg"),
	&"store": preload("res://assets/icons/store.svg"),
}

var _pictures: Dictionary[StringName, TextureRect] = {}


func _ready() -> void:
	var your_things := _add_group(VBoxContainer.new(), [&"closet", &"zompedia"])
	your_things.set_anchors_and_offsets_preset(PRESET_TOP_LEFT, PRESET_MODE_MINSIZE)
	your_things.position += Vector2(EDGE, TOP)
	var store := _add_group(VBoxContainer.new(), [&"store"])
	store.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT, PRESET_MODE_MINSIZE)
	store.position += Vector2(-EDGE, TOP)
	var farm_work := _add_group(HBoxContainer.new(), [&"seeds", &"building", &"tools", &"zombies"])
	farm_work.set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT, PRESET_MODE_MINSIZE)
	farm_work.position += Vector2(EDGE, -BOTTOM)
	var invasion := _add_group(HBoxContainer.new(), [&"invasion"])
	invasion.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT, PRESET_MODE_MINSIZE)
	invasion.position += Vector2(-EDGE, -BOTTOM)


func set_picture(menu: StringName, picture: Texture2D) -> void:
	_pictures[menu].texture = picture


func _add_group(group: BoxContainer, menus: Array[StringName]) -> BoxContainer:
	group.mouse_filter = MOUSE_FILTER_IGNORE
	group.add_theme_constant_override("separation", GAP)
	for menu in menus:
		group.add_child(_make_icon(menu))
	add_child(group)
	return group


func _make_icon(menu: StringName) -> Control:
	var icon := VBoxContainer.new()
	icon.name = String(menu).capitalize()
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	icon.add_theme_constant_override("separation", 0)
	var button := Button.new()
	button.name = "Button"
	button.custom_minimum_size = BUTTON_SIZE
	button.size_flags_horizontal = SIZE_SHRINK_CENTER
	button.focus_mode = FOCUS_NONE
	for style_name in ["normal", "hover"]:
		button.add_theme_stylebox_override(style_name, HudStyle.box(HudStyle.CARD, HudStyle.BORDER, 8))
	button.add_theme_stylebox_override("pressed", HudStyle.box(HudStyle.SELECTED, HudStyle.TEXT, 10))
	button.pressed.connect(icon_pressed.emit.bind(menu))
	var picture := TextureRect.new()
	picture.texture = PICTURES[menu]
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = MOUSE_FILTER_IGNORE
	picture.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, PICTURE_MARGIN)
	button.add_child(picture)
	_pictures[menu] = picture
	icon.add_child(button)
	var title := HudStyle.label(TITLES[menu], 34)
	title.add_theme_color_override("font_color", HudStyle.CARD)
	title.add_theme_color_override("font_outline_color", HudStyle.TEXT)
	title.add_theme_constant_override("outline_size", 14)
	icon.add_child(title)
	return icon
