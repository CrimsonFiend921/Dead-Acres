class_name BottomMenu
extends Panel
## The menu that slides up from the bottom when the player taps an icon. It
## shows one page at a time and stays off screen the rest of the time.

const HEIGHT := 520.0
## Menus that need more room than the others.
const TALL: Dictionary[StringName, float] = {&"building": 620.0, &"store": 620.0}
const SLIDE_SECONDS := 0.2

## Menus whose features don't exist yet: a picture, and what they will do.
const COMING_LATER: Dictionary[StringName, Array] = {
	&"zombies": [preload("res://assets/sprites/zombies/tommy_grave.png"),
		"No zombies yet.\nSoon you'll grow your own army here."],
	&"invasion": [preload("res://assets/sprites/zombies/brutus_attack_1.png"),
		"Invasions are coming later.\nYou'll send your zombies to raid the neighbors."],
	&"closet": [preload("res://assets/sprites/farmer/farmer_idle_1.png"),
		"The closet is empty for now.\nOutfits for your farmer are coming later."],
	&"zompedia": [preload("res://assets/sprites/ui/thought_bubble.png"),
		"Nothing discovered yet.\nEvery zombie you grow will be listed here later."],
}

## The menu to open as soon as the farm appears, or empty.
static var opening: StringName = &""

var seeds := SeedPicker.new()
var building := BuildPicker.new()
var tools := ToolPicker.new()
var store := StorePicker.new()
## The menu that is open, or empty.
var current: StringName = &""

var _title := HudStyle.label("", 52)
var _pages: Dictionary[StringName, Control] = {}
var _slide: Tween
var _height := HEIGHT


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	var style := HudStyle.box(HudStyle.PANEL, HudStyle.BORDER, 10)
	style.corner_radius_bottom_left = 0
	style.corner_radius_bottom_right = 0
	style.border_width_bottom = 0
	add_theme_stylebox_override("panel", style)
	_title.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	_title.offset_top = 20
	add_child(_title)
	_add_close_button()
	_add_page(&"seeds", seeds)
	_add_page(&"building", building)
	_add_page(&"tools", tools)
	_add_page(&"store", store)
	for menu in COMING_LATER:
		_add_page(menu, _make_note(COMING_LATER[menu][0], COMING_LATER[menu][1]))
	_set_raised(0.0)
	hide()


func open(menu: StringName) -> void:
	current = menu
	var raised := -offset_top / _height
	_height = TALL.get(menu, HEIGHT)
	_set_raised(raised)
	_title.text = MenuIcons.TITLES[menu]
	for id in _pages:
		_pages[id].visible = id == menu
	show()
	_slide_to(1.0)


## Shows a message in place of the title until another menu opens.
func say(message: String) -> void:
	_title.text = message


func close() -> void:
	if current.is_empty():
		return
	current = &""
	_slide_to(0.0)
	_slide.tween_callback(hide)


func _slide_to(raised: float) -> void:
	if _slide:
		_slide.kill()
	_slide = create_tween()
	_slide.tween_method(_set_raised, -offset_top / _height, raised, SLIDE_SECONDS) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Places the menu between off screen (0) and fully open (1).
func _set_raised(raised: float) -> void:
	offset_top = -_height * raised
	offset_bottom = offset_top + _height


func _add_close_button() -> void:
	var button := Button.new()
	button.name = "Close"
	button.icon = preload("res://assets/sprites/ui/close.png")
	button.expand_icon = true
	button.focus_mode = FOCUS_NONE
	for style_name in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	add_child(button)
	button.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT)
	button.offset_left = -110
	button.offset_top = 20
	button.offset_right = -28
	button.offset_bottom = 102
	button.pressed.connect(close)


func _add_page(menu: StringName, content: Control) -> void:
	var page := CenterContainer.new()
	page.mouse_filter = MOUSE_FILTER_IGNORE
	page.add_child(content)
	add_child(page)
	page.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	page.offset_top = 110
	page.offset_bottom = -56
	_pages[menu] = page


func _make_note(picture: Texture2D, text: String) -> Control:
	var note := VBoxContainer.new()
	note.add_theme_constant_override("separation", 18)
	var art := TextureRect.new()
	art.texture = picture
	art.custom_minimum_size = Vector2(0, 190)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	note.add_child(art)
	note.add_child(HudStyle.label(text, 38))
	return note
