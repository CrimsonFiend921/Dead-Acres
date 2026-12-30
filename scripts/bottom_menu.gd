class_name BottomMenu
extends Panel
## The menu that slides up from the bottom when the player taps an icon, or in
## from the right while the phone is on its side. It shows one page at a time and
## stays off screen the rest of the time.

## How much of the right side it covers has changed.
signal moved

const HEIGHT := 788.0
## Menus that need more room than the others.
const TALL: Dictionary[StringName, float] = {&"invasion": 1036.0, &"closet": 966.0, &"shop": 1016.0, &"store": 848.0, &"zombies": 908.0, &"upgrade": 1016.0}
## On a phone on its side.
const SIDE_WIDTH := 1080.0
const SLIDE_SECONDS := 0.2
const TITLE_SIZE := 52
## Between the Close button and as much room on the other side.
const TITLE_WIDTH := 830.0

## The menu to open as soon as the farm appears, or empty.
static var opening: StringName = &""

var seeds := SeedPicker.new()
var building := BuildPicker.new()
var tools := ToolPicker.new()
var shop := ShopPicker.new()
var store := StorePicker.new()
var zombies := ZombiePicker.new()
var zompedia := Zompedia.new()
var invasion := InvasionPicker.new()
var closet := ClosetPicker.new()
var upgrade := UpgradePicker.new()
## The menu that is open, or empty.
var current: StringName = &""

var _close := Button.new()
var _title := HudStyle.label("", TITLE_SIZE)
var _pages: Dictionary[StringName, Control] = {}
var _slide: Tween
var _mirror := Mirror.new()
var _height := HEIGHT
## Between off screen (0) and fully open (1).
var _raised := 0.0
var _is_wide := false
var _style := HudStyle.box(HudStyle.PANEL, HudStyle.BORDER, 10)


func _ready() -> void:
	# Before the pages come in, so that their pictures wait.
	hide()
	add_theme_stylebox_override("panel", _style)
	_title.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	_title.offset_top = 20
	add_child(_title)
	_add_close_button()
	_add_page(&"seeds", seeds)
	_add_page(&"building", building)
	_add_page(&"tools", tools)
	_add_page(&"shop", shop)
	_add_page(&"store", store)
	_add_page(&"zombies", zombies)
	_add_page(&"zompedia", zompedia)
	_add_page(&"invasion", invasion)
	_add_page(&"closet", closet)
	_add_page(&"upgrade", upgrade)
	add_child(_mirror)
	closet.tried_on.connect(_mirror.show_outfit)
	fit_screen()


func open(menu: StringName) -> void:
	current = menu
	_mirror.visible = menu == &"closet"
	var tabs := _pages[menu].get_child(0) as CardTabs
	if tabs and tabs.bar:
		tabs.choose(&"")
	_height = TALL.get(menu, HEIGHT)
	if menu == &"seeds":
		_height += seeds.extra_height()
	_set_raised(_raised)
	say(MenuIcons.TITLES[menu])
	for id in _pages:
		_pages[id].visible = id == menu
	show()
	_slide_to(1.0)


## Shows a message in place of the title until another menu opens.
func say(message: String) -> void:
	_title.add_theme_font_size_override("font_size", HudStyle.fitting_size(message, TITLE_SIZE, TITLE_WIDTH))
	_title.text = message


func close() -> void:
	if current.is_empty():
		return
	current = &""
	_slide_to(0.0)
	_slide.tween_callback(hide)


## The title and the Close button, which nothing should cover.
func head_rects() -> Array[Rect2]:
	var title := _title.get_global_rect()
	return [title.grow_individual(-title.size.x / 3.0, 0, -title.size.x / 3.0, 0), _close.get_global_rect()]


func close_spot() -> Rect2:
	return _close.get_global_rect().grow(-10)


func _slide_to(raised: float) -> void:
	if _slide:
		_slide.kill()
	_slide = create_tween()
	_slide.tween_method(_set_raised, _raised, raised, SLIDE_SECONDS) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Places the menu between off screen (0) and fully open (1).
func _set_raised(raised: float) -> void:
	_raised = raised
	if _is_wide:
		var width := _side_width()
		offset_left = -width * raised
		offset_right = offset_left + width
	else:
		offset_top = -_height * raised
		offset_bottom = offset_top + _height
	moved.emit()


## The part of the screen on the right that it covers.
func covered() -> float:
	return _side_width() * _raised if _is_wide else 0.0


func _side_width() -> float:
	return SIDE_WIDTH + Shape.insets(self).y


## Goes to the bottom of a phone held upright, and to the right of one on its side.
func fit_screen() -> void:
	_is_wide = Shape.is_wide(self)
	set_anchors_and_offsets_preset(PRESET_RIGHT_WIDE if _is_wide else PRESET_BOTTOM_WIDE)
	_style.corner_radius_bottom_left = _style.corner_radius_top_left if _is_wide else 0
	_style.corner_radius_bottom_right = 0
	_style.corner_radius_top_right = 0 if _is_wide else _style.corner_radius_top_left
	_style.border_width_bottom = 10 if _is_wide else 0
	_style.border_width_right = 0 if _is_wide else 10
	_mirror.position = Vector2(-Mirror.SIZE.x - 16.0, get_viewport_rect().size.y - Mirror.SIZE.y - 24.0) if _is_wide \
			else Vector2(24, -Mirror.SIZE.y - 16.0)
	_set_raised(_raised)


func _add_close_button() -> void:
	var button := _close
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
