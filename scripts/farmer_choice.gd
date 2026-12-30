class_name FarmerChoice
extends HBoxContainer
## Two cards side by side to pick the farmer from: the man or the woman.

signal chosen(person: StringName)

const TITLES: Dictionary[StringName, String] = {&"man": "Man", &"woman": "Woman"}

var _buttons: Dictionary[StringName, Button] = {}
var _is_low := false


## `card` is the size of each card. A low one shows only the face.
func _init(card: Vector2) -> void:
	alignment = ALIGNMENT_CENTER
	add_theme_constant_override("separation", 20)
	var is_low := card.y < 300.0
	_is_low = is_low
	for person in Outfit.PEOPLE:
		var button := HudStyle.button(TITLES[person], card, 38, HudStyle.PANEL)
		button.toggle_mode = true
		var picture := TextureRect.new()
		picture.texture = _picture(person, is_low)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.mouse_filter = MOUSE_FILTER_IGNORE
		picture.position = Vector2(14, 12)
		picture.size = Vector2(card.y, card.y - 24.0) if is_low else card - Vector2(28, 90)
		button.add_child(picture)
		button.pressed.connect(func() -> void:
			show_chosen(person)
			chosen.emit(person))
		_buttons[person] = button
		add_child(button)
		for style: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed"]:
			var box: StyleBox = button.get_theme_stylebox(&"pressed" if style == &"hover_pressed" else style).duplicate()
			if is_low:
				box.content_margin_left = card.y
			else:
				box.content_margin_top = card.y - 90.0
			button.add_theme_stylebox_override(style, box)
	show_chosen(&"")


func show_chosen(person: StringName) -> void:
	for id in _buttons:
		_buttons[id].set_pressed_no_signal(id == person)
		for style: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed"]:
			var piece := (&"plank_gold_plain" if id == person else &"plank_light_plain") if _is_low else &"tile_today" if id == person else &"tile"
			var box: StyleBoxTexture = _buttons[id].get_theme_stylebox(style)
			box.texture = Stall.ART[piece]
			box.texture_margin_left = Stall.EDGES[piece].x
			box.texture_margin_right = Stall.EDGES[piece].x
			box.texture_margin_top = Stall.EDGES[piece].y
			box.texture_margin_bottom = Stall.EDGES[piece].y


func _picture(person: StringName, is_low: bool) -> Texture2D:
	var whole := Sprites.texture("farmer/%s_idle.png" % person)
	if not is_low:
		return whole
	var face := AtlasTexture.new()
	face.atlas = whole
	face.region = Rect2(Clothes.HEADS["%s_idle" % person].x - 60.0, 0, 122, 118)
	return face
