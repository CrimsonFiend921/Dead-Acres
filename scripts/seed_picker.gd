class_name SeedPicker
extends GridContainer
## Seed cards along the bottom of the farm. One seed is always selected.

signal seed_selected(crop_id: StringName)

const CARD_SIZE := Vector2(324, 150)
const PACKET_SCALE := 1.35
const PACKET_CENTER := Vector2(72, 75)

var selected: StringName


## `crops` maps a crop id to its display name.
func setup(crops: Dictionary[StringName, String]) -> void:
	var group := ButtonGroup.new()
	for id in crops:
		var card := _make_card(id, crops[id])
		card.button_group = group
		add_child(card)
		if selected.is_empty():
			selected = id
			card.set_pressed_no_signal(true)


func _make_card(id: StringName, title: String) -> Button:
	var card := Button.new()
	card.custom_minimum_size = CARD_SIZE
	card.toggle_mode = true
	card.focus_mode = Control.FOCUS_NONE
	card.text = title
	card.alignment = HORIZONTAL_ALIGNMENT_LEFT
	card.add_theme_font_size_override("font_size", 34)
	HudStyle.color_text(card)
	for style_name in ["normal", "hover"]:
		card.add_theme_stylebox_override(style_name, _card_style(HudStyle.CARD, HudStyle.BORDER, 6))
	for style_name in ["pressed", "hover_pressed"]:
		card.add_theme_stylebox_override(style_name, _card_style(HudStyle.SELECTED, HudStyle.TEXT, 10))
	var packet := Sprite2D.new()
	packet.texture = Sprites.crop_stages(id)[Plot.Stage.SEED_PACKET]
	packet.scale = Vector2.ONE * PACKET_SCALE
	packet.position = PACKET_CENTER
	card.add_child(packet)
	card.pressed.connect(func() -> void:
		selected = id
		seed_selected.emit(id))
	return card


func _card_style(fill: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var style := HudStyle.box(fill, border, border_width)
	# Leave room for the seed packet left of the name.
	style.content_margin_left = 132
	return style
