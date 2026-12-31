class_name Dialog
extends ColorRect
## A panel in the middle of the screen over a dimmed background. A tap outside
## the panel or on its last button closes it. Dialogs add their parts to `rows`.
## On a phone on its side the button is at the top, and long dialogs scroll.

signal closed

const SIDE_CLOSE := 260.0
const DIM := Color(0, 0, 0, 0.45)
const POP_SECONDS := 0.22
const LEAVE_SECONDS := 0.12
## Kept free above and below the panel.
const EDGE := 38.0
const PADDING := 64.0
## Less at the top, where the sign keeps its distance anyway.
const PADDING_TOP := 58.0
## The signs for the title. In their pictures: `line` lies on the upper edge of the window,
## the title goes on `board`, and the part in the `middle` can get wider, unless it `is_fixed`. `head` sits in the
## middle, at this height, `feet` stand at the lower corners. `side` makes all of it smaller
## on a phone on its side.
const SIGNS: Dictionary[StringName, Dictionary] = {
	&"tall": {"art": preload("res://assets/sprites/stall/sign_tall.png"), "line": 136.0, "board": Rect2(118, 104, 440, 106), "middle": Vector2(273, 397), "side": 0.6},
	&"small": {"art": preload("res://assets/sprites/stall/sign_small.png"), "line": 90.0, "board": Rect2(68, 28, 384, 146), "middle": Vector2(126, 378), "side": 0.75, "tilt": -0.045},
	&"victory": {"art": preload("res://assets/sprites/stall/sign_victory.png"), "line": 215.0, "board": Rect2(119, 208, 425, 98), "middle": Vector2(290, 360), "side": 0.6,
		"head": preload("res://assets/sprites/stall/head_victory.png"), "head_at": 0.0,
		"feet": [preload("res://assets/sprites/stall/foot_victory_left.png"), preload("res://assets/sprites/stall/foot_victory_right.png")]},
	&"defeat": {"art": preload("res://assets/sprites/stall/sign_defeat.png"), "line": 215.0, "board": Rect2(119, 194, 425, 112), "middle": Vector2(290, 360), "side": 0.6,
		"head": preload("res://assets/sprites/stall/head_defeat.png"), "head_at": 0.0,
		"feet": [preload("res://assets/sprites/stall/foot_defeat_left.png"), preload("res://assets/sprites/stall/foot_defeat_right.png")]},
	&"level": {"art": preload("res://assets/sprites/stall/sign_level.png"), "line": 244.0, "board": Rect2(115, 206, 357, 124), "middle": Vector2(293, 294), "is_fixed": true, "side": 0.6},
	&"present": {"art": preload("res://assets/sprites/stall/sign_present.png"), "line": 56.0, "board": Rect2(104, 12, 387, 124), "middle": Vector2(210, 390), "side": 0.6,
		"head": preload("res://assets/sprites/stall/head_present.png"), "head_at": -178.0, "is_behind": true},
}
const TITLE_SIZE := 78.0
const HAND := preload("res://assets/sprites/stall/hand.png")
const HINGE := preload("res://assets/sprites/stall/hinge.png")
const WEB := preload("res://assets/sprites/stall/decor_web.png")
const BAT := preload("res://assets/sprites/stall/decor_bat.png")
const FLAGS := preload("res://assets/sprites/stall/decor_flags.png")
const SPIDER := preload("res://assets/sprites/stall/decor_spider.png")
const BONE := preload("res://assets/sprites/stall/bone.png")

var rows := VBoxContainer.new()

var _tip := HudStyle.paragraph("", 32, 700.0)
var _title := Stall.make_title()
## Keeps the room for the sign.
var _place := Control.new()
var _look: StringName
var _center := CenterContainer.new()
var _sign := Control.new()
var _panel := PanelContainer.new()
var _parts := VBoxContainer.new()
var _head := HBoxContainer.new()
var _scroll := ScrollContainer.new()
var _close: Button
var _pop: Tween
var _is_leaving := false


func _init(title := "", close_text := "Close", look: StringName = &"tall") -> void:
	_look = look
	color = DIM
	hide()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var center := _center
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	center.mouse_filter = MOUSE_FILTER_IGNORE
	center.grow_vertical = GROW_DIRECTION_BOTH
	add_child(center)
	_panel.draw.connect(_draw_things)
	center.add_child(_panel)
	var parts := _parts
	parts.add_theme_constant_override("separation", 24)
	_panel.add_child(parts)
	_title.text = title
	_place.size_flags_horizontal = SIZE_EXPAND_FILL
	_place.mouse_filter = MOUSE_FILTER_IGNORE
	_place.resized.connect(_fit_title)
	_sign.mouse_filter = MOUSE_FILTER_IGNORE
	_sign.draw.connect(_draw_sign)
	_place.add_child(_sign)
	_place.add_child(_title)
	_head.add_theme_constant_override("separation", 24)
	_head.add_child(_place)
	parts.add_child(_head)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.scroll_deadzone = 20
	var note := HudStyle.box(HudStyle.SELECTED, HudStyle.BORDER, 4)
	note.set_content_margin_all(16)
	_tip.add_theme_stylebox_override("normal", note)
	_tip.hide()
	parts.add_child(_tip)
	rows.add_theme_constant_override("separation", 20)
	parts.add_child(rows)
	var close := HudStyle.button(close_text, Vector2(0, 92), 38, HudStyle.PANEL)
	close.pressed.connect(dismiss)
	parts.add_child(close)
	_close = close
	rows.minimum_size_changed.connect(_fit_height)
	_tip.minimum_size_changed.connect(_fit_height)
	_panel.resized.connect(_shrink)


func _notification(what: int) -> void:
	# Not in _ready(), because some dialogs have their own.
	if what == NOTIFICATION_READY:
		get_viewport().size_changed.connect(_fit_screen)
		_fit_screen()
	if what == NOTIFICATION_PREDELETE and not _scroll.is_inside_tree() and is_instance_valid(_scroll) and _scroll.get_parent() == null:
		_scroll.free()


## Upright, everything is in one column. Sideways, there is little height.
func _fit_screen() -> void:
	var is_wide := Shape.is_wide(self)
	if is_wide == (_scroll.get_parent() != null):
		_fit_height()
		return
	if is_wide:
		_close.reparent(_head)
		_close.custom_minimum_size.x = SIDE_CLOSE
		_close.add_theme_font_size_override("font_size", HudStyle.fitting_size(_close.text, 38, SIDE_CLOSE - 48.0))
		_parts.add_child(_scroll)
		rows.reparent(_scroll)
		rows.size_flags_horizontal = SIZE_EXPAND_FILL
	else:
		rows.reparent(_parts)
		_parts.remove_child(_scroll)
		_close.reparent(_parts)
		_close.custom_minimum_size.x = 0.0
		_close.add_theme_font_size_override("font_size", HudStyle.text_size(38))
	_fit_title()
	_fit_height()


## A phone on its side has the wide window with the sign that goes with it.
func _sign_look() -> Dictionary:
	return SIGNS[&"small" if _look == &"tall" and _scroll.get_parent() != null else _look]


func _sign_zoom() -> float:
	return _sign_look()["side"] if _scroll.get_parent() != null else 1.0


## How far the sign and what sits on it stick out of the window at the top.
func _sign_out() -> float:
	if _title.text.is_empty():
		return 0.0
	var sign_look := _sign_look()
	return (sign_look["line"] + maxf(-sign_look.get("head_at", 0.0), 0.0)) * _sign_zoom()


## The longer the title, the wider its sign, up to the width of the panel.
func _fit_title() -> void:
	var is_wide := _scroll.get_parent() != null
	var window := Stall.box(&"window_small" if is_wide or _look == &"small" else &"window_tall", PADDING, PADDING)
	window.content_margin_top = PADDING_TOP
	_panel.add_theme_stylebox_override("panel", window)
	_center.offset_top = _sign_out()
	var sign_look := _sign_look()
	var zoom := _sign_zoom()
	var art: Texture2D = sign_look["art"]
	var board: Rect2 = sign_look["board"]
	var above: float = PADDING_TOP + sign_look["line"] * zoom
	var tall := art.get_height() * zoom
	var has_title := not _title.text.is_empty()
	_place.custom_minimum_size.y = maxf(tall - above, 0.0) if has_title else 0.0
	_place.visible = has_title or is_wide
	_sign.visible = has_title
	var wide := art.get_width() * zoom
	var room := board.size.x * zoom
	var letters := roundi(minf(TITLE_SIZE * lerpf(1.0, zoom, 0.7), board.size.y * zoom * 0.72))
	_title.uppercase = _title.text.length() <= Stall.LONGEST_TITLE
	var words := String(TranslationServer.translate(_title.text))
	if _title.uppercase:
		words = words.to_upper()
	var needed := ThemeDB.fallback_font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, letters).x + 40.0
	var more := clampf(needed - room, 0.0, maxf(_place.size.x + PADDING - wide, 0.0))
	if sign_look.has("is_fixed"):
		more = 0.0
	letters = mini(letters, floori(letters * (room + more) / needed))
	_title.add_theme_font_size_override("font_size", letters)
	_title.add_theme_constant_override("outline_size", maxi(roundi(letters * 0.2), 8))
	_sign.size = Vector2(wide + more, tall)
	_sign.position = Vector2((_place.size.x - _sign.size.x) / 2.0, -above)
	_title.size = Vector2(room + more, board.size.y * zoom)
	_title.position = _sign.position + board.position * zoom
	_title.pivot_offset = _title.size / 2.0
	_title.rotation = sign_look.get("tilt", 0.0)
	(_title.material as ShaderMaterial).set_shader_parameter("height", _title.size.y)
	_sign.queue_redraw()


## Only the middle of the sign gets wider.
func _draw_sign() -> void:
	var sign_look := _sign_look()
	var art: Texture2D = sign_look["art"]
	var middle: Vector2 = sign_look["middle"]
	var zoom := _sign_zoom()
	var is_behind: bool = sign_look.has("is_behind")
	if is_behind:
		_draw_head(sign_look, zoom)
	var parts := [Vector2(0, middle.x), middle, Vector2(middle.y, art.get_width())]
	var spots := [0.0, middle.x * zoom, _sign.size.x - (art.get_width() - middle.y) * zoom, _sign.size.x]
	for part in 3:
		_sign.draw_texture_rect_region(art, Rect2(spots[part], 0, spots[part + 1] - spots[part], _sign.size.y),
			Rect2(parts[part].x, 0, parts[part].y - parts[part].x, art.get_height()))
	if not is_behind:
		_draw_head(sign_look, zoom)


func _draw_head(sign_look: Dictionary, zoom: float) -> void:
	if not sign_look.has("head"):
		return
	var head: Texture2D = sign_look["head"]
	var room := head.get_size() * zoom
	_sign.draw_texture_rect(head, Rect2(Vector2((_sign.size.x - room.x) / 2.0, sign_look["head_at"] * zoom), room), false)


## What holds on to the window or stands at its foot. All of it stays off the inside.
func _draw_things() -> void:
	var size_now := _panel.size
	var sign_look := _sign_look()
	if sign_look.has("feet"):
		var left: Texture2D = sign_look["feet"][0]
		var right: Texture2D = sign_look["feet"][1]
		_panel.draw_texture(left, Vector2(-34, size_now.y + 30.0 - left.get_height()))
		_panel.draw_texture(right, Vector2(size_now.x + 34.0 - right.get_width(), size_now.y + 30.0 - right.get_height()))
	elif _scroll.get_parent() == null and _look != &"small":
		_panel.draw_texture(HAND, Vector2(-5, size_now.y * 0.76))
		for part: float in [0.2, 0.62]:
			_panel.draw_texture(HINGE, Vector2(1, size_now.y * part))
		_panel.draw_texture(WEB, Vector2(54, 46))
		if _look == &"tall":
			_panel.draw_texture(BAT, Vector2(size_now.x * 0.74, size_now.y - 14.0))
		elif _look == &"present":
			_panel.draw_texture(FLAGS, Vector2((size_now.x - FLAGS.get_width()) / 2.0, size_now.y - 26.0))
	else:
		_panel.draw_texture(BONE, Vector2(size_now.x * 0.22, size_now.y - 24.0))
		if _scroll.get_parent() == null:
			_panel.draw_texture(SPIDER, Vector2(size_now.x * 0.76, size_now.y - 4.0))


## On a short phone held upright, a long dialog gets smaller instead of scrolling.
func _shrink() -> void:
	_panel.pivot_offset = _panel.size / 2.0
	if visible and not _is_leaving and not (_pop and _pop.is_running()):
		_panel.scale = Vector2.ONE * _full_scale()


func _full_scale() -> float:
	if _scroll.get_parent() != null or not is_inside_tree():
		return 1.0
	return minf(1.0, (get_viewport_rect().size.y - _sign_out() - EDGE * 2.0) / maxf(_panel.size.y, 1.0))


## As high as what is in it, up to the height of the screen.
func _fit_height() -> void:
	if _scroll.get_parent() == null or not is_inside_tree():
		return
	var room := get_viewport_rect().size.y - _sign_out() - EDGE * 1.4 - PADDING - PADDING_TOP - _head.get_combined_minimum_size().y - 24.0
	if _tip.visible:
		room -= _tip.get_combined_minimum_size().y + 24.0
	var needed := rows.get_combined_minimum_size()
	var is_long := needed.y > room
	_scroll.custom_minimum_size = Vector2(needed.x + (24.0 if is_long else 0.0), minf(needed.y, room))
	if is_long:
		_let_drags_through(rows)


## A drag that starts on a button scrolls too.
static func _let_drags_through(node: Node) -> void:
	for child in node.get_children():
		if child is Control and child.mouse_filter == MOUSE_FILTER_STOP:
			child.mouse_filter = MOUSE_FILTER_PASS
		_let_drags_through(child)


func set_title(title: String) -> void:
	_title.text = title
	_fit_title()
	_fit_height()


## Explains the dialog under its title, or shows nothing for an empty text.
func set_tip(text: String) -> void:
	_tip.text = text
	_tip.visible = not text.is_empty()


func has_tip() -> bool:
	return _tip.visible


## The page that is open on top of this one, or null.
func top_page() -> Dialog:
	var pages := get_children().filter(func(child: Node) -> bool: return child is Dialog and child.visible)
	return null if pages.is_empty() else pages[-1]


func popup() -> void:
	_is_leaving = false
	modulate.a = 1.0
	mouse_behavior_recursive = MOUSE_BEHAVIOR_INHERITED
	if _pop:
		_pop.kill()
	show()
	_scroll.scroll_vertical = 0
	_fit_height()
	await get_tree().process_frame
	_panel.pivot_offset = _panel.size / 2.0
	_panel.scale = Vector2.ONE * 0.85
	if _pop:
		_pop.kill()
	_pop = create_tween()
	_pop.tween_property(_panel, "scale", Vector2.ONE * _full_scale(), POP_SECONDS) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func dismiss() -> void:
	if not visible or _is_leaving:
		return
	_is_leaving = true
	# Taps go to what is behind it right away.
	mouse_behavior_recursive = MOUSE_BEHAVIOR_DISABLED
	if _pop:
		_pop.kill()
	_pop = create_tween().set_parallel()
	_pop.tween_property(self, "modulate:a", 0.0, LEAVE_SECONDS)
	_pop.tween_property(_panel, "scale", Vector2.ONE * 0.9, LEAVE_SECONDS)
	_pop.chain().tween_callback(hide)
	closed.emit()


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click and click.button_index == MOUSE_BUTTON_LEFT and not click.pressed:
		dismiss()


## Another sign and other things around the window.
func set_look(look: StringName) -> void:
	_look = look
	_fit_title()
	_fit_height()
	_panel.queue_redraw()
