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
const EDGE := 16.0
const PADDING := 40.0

var rows := VBoxContainer.new()

var _tip := HudStyle.paragraph("", 32, 700.0)
var _title := HudStyle.label("", 60)
var _panel := PanelContainer.new()
var _parts := VBoxContainer.new()
var _head := HBoxContainer.new()
var _scroll := ScrollContainer.new()
var _close: Button
var _pop: Tween
var _is_leaving := false


func _init(title := "", close_text := "Close") -> void:
	color = DIM
	hide()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	center.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(center)
	var style := HudStyle.box(HudStyle.CARD, HudStyle.BORDER, 10)
	style.set_content_margin_all(PADDING)
	_panel.add_theme_stylebox_override("panel", style)
	center.add_child(_panel)
	var parts := _parts
	parts.add_theme_constant_override("separation", 24)
	_panel.add_child(parts)
	_title.text = title
	_title.size_flags_horizontal = SIZE_EXPAND_FILL
	_head.add_theme_constant_override("separation", 24)
	_head.add_child(_title)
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
	_fit_height()


## As high as what is in it, up to the height of the screen.
func _fit_height() -> void:
	if _scroll.get_parent() == null or not is_inside_tree():
		return
	var room := get_viewport_rect().size.y - 2.0 * (EDGE + PADDING) - _head.get_combined_minimum_size().y - 24.0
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


## Explains the dialog under its title, or shows nothing for an empty text.
func set_tip(text: String) -> void:
	_tip.text = text
	_tip.visible = not text.is_empty()


func has_tip() -> bool:
	return _tip.visible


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
	_pop.tween_property(_panel, "scale", Vector2.ONE, POP_SECONDS) \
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
