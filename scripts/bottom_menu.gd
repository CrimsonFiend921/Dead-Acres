class_name BottomMenu
extends Control
## The farm stand that slides up from the bottom when the player taps an icon. It
## shows one page at a time and stays off screen the rest of the time.

## As wide as the stand gets, on a phone held upright and on one on its side.
const WIDEST := 1080.0
const WIDEST_SIDE := 1800.0
## From the edge of the stand to what is in it, on a phone on its side.
const SIDE_PADDING := 112.0
## Kept free above it, for the bars at the top.
const HEADROOM := 250.0
const SIDE_HEADROOM := 14.0
## Kept free beside it on a phone on its side, for the gold and for the mirror.
const GOLD_ROOM := 340.0
const MIRROR_ROOM := Mirror.SIZE.x + 40.0
const EDGE := 12.0
## Between the page and the stone base.
const FOOT := 22.0
const CLOSE_SIZE := 100.0
## The middle of the Close button, on the end of the beam: from the right and from the top,
## as parts of the height of the roof.
const CLOSE_AT := Vector2(0.24, 0.4)
const SLIDE_SECONDS := 0.2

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
var _pages: Dictionary[StringName, Control] = {}
var _slide: Tween
var _stall := Stall.new()
var _mirror := Mirror.new()
## Between off screen (0) and fully open (1).
var _raised := 0.0
var _is_wide := false
## The most height there is for a page.
var _room := 0.0


func _ready() -> void:
	# Before the pages come in, so that their pictures wait.
	hide()
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_stall)
	_add_close_button()
	_add_page(&"seeds", CardTabs.make_scroll(seeds))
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
	var tabs := _content(menu) as CardTabs
	if tabs and tabs.bar:
		tabs.choose(&"")
	_stall.menu = menu
	for id in _pages:
		_pages[id].visible = id == menu
	show()
	_fit()
	say(MenuIcons.TITLES[menu])
	_slide_to(1.0)


## Shows a message in place of the title until another menu opens.
func say(message: String) -> void:
	_stall.say(message)


func close() -> void:
	if current.is_empty():
		return
	current = &""
	_slide_to(0.0)
	_slide.tween_callback(hide)


## The title and the Close button, which nothing should cover.
func head_rects() -> Array[Rect2]:
	return [_stall.title.get_global_rect(), _close.get_global_rect()]


func close_spot() -> Rect2:
	return _close.get_global_rect().grow(-10)


## Where the stand is on the screen.
func stand_rect() -> Rect2:
	return _stall.get_global_rect()


func _slide_to(raised: float) -> void:
	if _slide:
		_slide.kill()
	_slide = create_tween()
	_slide.tween_method(_set_raised, _raised, raised, SLIDE_SECONDS) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Places the menu between off screen (0) and fully open (1).
func _set_raised(raised: float) -> void:
	_raised = raised
	offset_top = size.y * (1.0 - raised)
	offset_bottom = offset_top


## The phone turned.
func fit_screen() -> void:
	_is_wide = Shape.is_wide(self)
	_fit()


## Builds the stand around the page that is open, as large as that needs.
func _fit() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var screen := get_viewport_rect().size
	_stall.is_wide = _is_wide
	var room := Vector2(CardTabs.WIDTH, 0.0)
	if _is_wide:
		var insets := Shape.insets(self)
		var left := insets.x + (MIRROR_ROOM if _mirror.visible else EDGE)
		var free := screen.x - left - insets.y - GOLD_ROOM
		_stall.size.x = minf(free, WIDEST_SIDE)
		# In the middle of the screen, unless something is in the way there.
		_stall.position.x = clampf((screen.x - _stall.size.x) / 2.0, left, left + free - _stall.size.x)
		room.x = _stall.size.x - SIDE_PADDING * 2.0
	else:
		_stall.size.x = minf(screen.x, WIDEST)
		_stall.position.x = (screen.x - _stall.size.x) / 2.0
	var head := _stall.roof_height() + Stall.ROOF_GAP
	var foot := Stall.BASE_HEIGHT + FOOT
	room.y = screen.y - head - foot - (SIDE_HEADROOM if _is_wide else HEADROOM)
	_room = room.y
	var content := _content(current)
	var needed := room.y
	if content:
		content.call(&"fit", room, _is_wide)
		if not _is_wide:
			needed = minf(_pages[current].get_combined_minimum_size().y, room.y)
	_stall.size.y = head + needed + foot
	_stall.position.y = screen.y - _stall.size.y
	_stall.fit_title()
	_stall.queue_redraw()
	for page: Control in _pages.values():
		page.position = _stall.position + Vector2(0, head)
		page.size = Vector2(_stall.size.x, needed)
	_close.size = Vector2.ONE * CLOSE_SIZE
	_close.position = _stall.position + Vector2(_stall.size.x, _stall.roof_height() * CLOSE_AT.y) + Vector2(_stall.roof_height() * -CLOSE_AT.x, 0) - _close.size / 2.0
	_mirror.position = Vector2(_stall.position.x - Mirror.SIZE.x - 14.0, screen.y - Mirror.SIZE.y - 190.0) if _is_wide \
			else _stall.position + Vector2(24, -Mirror.SIZE.y - 34.0)
	_set_raised(_raised)


## What a page holds, or null.
func _content(menu: StringName) -> Control:
	if not _pages.has(menu):
		return null
	return seeds if menu == &"seeds" else _pages[menu].get_child(0)


func _add_close_button() -> void:
	var button := _close
	button.name = "Close"
	button.icon = preload("res://assets/sprites/ui/close.png")
	button.expand_icon = true
	button.focus_mode = FOCUS_NONE
	for style_name in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	add_child(button)
	button.pressed.connect(close)


func _add_page(menu: StringName, content: Control) -> void:
	var page := CenterContainer.new()
	# A tap beside the cards must not reach the farm.
	page.mouse_filter = MOUSE_FILTER_STOP
	page.add_child(content)
	add_child(page)
	_pages[menu] = page
	# Labels only know how many lines they take once they are laid out. The stand
	# follows, and a page that was too tall for a moment gets its height back.
	page.minimum_size_changed.connect(func() -> void:
		var least := minf(page.get_combined_minimum_size().y, _room)
		if current == menu and (page.size.y > _room + 1.0 or not _is_wide and absf(least - page.size.y) > 1.0):
			_fit.call_deferred())
