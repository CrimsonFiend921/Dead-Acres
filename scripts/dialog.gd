class_name Dialog
extends ColorRect
## A panel in the middle of the screen over a dimmed background. A tap outside
## the panel or on its last button closes it. Dialogs add their parts to `rows`.

signal closed

const DIM := Color(0, 0, 0, 0.45)
const POP_SECONDS := 0.22
const LEAVE_SECONDS := 0.12

var rows := VBoxContainer.new()

var _tip := HudStyle.paragraph("", 32, 700.0)
var _title := HudStyle.label("", 60)
var _panel := PanelContainer.new()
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
	style.set_content_margin_all(40)
	_panel.add_theme_stylebox_override("panel", style)
	center.add_child(_panel)
	var parts := VBoxContainer.new()
	parts.add_theme_constant_override("separation", 24)
	_panel.add_child(parts)
	_title.text = title
	parts.add_child(_title)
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
