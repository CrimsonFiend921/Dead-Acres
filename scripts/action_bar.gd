class_name ActionBar
extends HBoxContainer
## The row of buttons above the seed cards. It offers the farm's tools, or
## asks the player to confirm or cancel what they are doing.

signal barn_pressed
signal remove_pressed
signal confirmed
signal cancelled

const BUTTON_SIZE := Vector2(324, 104)

var _barn: Button
var _remove: Button
var _cancel: Button
var _confirm: Button


func _ready() -> void:
	_barn = _add_button(HudStyle.CARD, barn_pressed)
	_barn.text = "Build barn"
	_remove = _add_button(HudStyle.CARD, remove_pressed)
	_remove.text = "Remove"
	_cancel = _add_button(HudStyle.CARD, cancelled)
	_cancel.text = "Cancel"
	_confirm = _add_button(HudStyle.GO, confirmed)
	show_tools(true, false)


func show_tools(can_build_barn: bool, can_remove: bool) -> void:
	_barn.visible = can_build_barn
	_remove.visible = can_remove
	_cancel.visible = false
	_confirm.visible = false


## Offers Cancel, and a confirm button unless `confirm_text` is empty.
func show_choice(confirm_text: String, color := HudStyle.GO, enabled := true) -> void:
	_barn.visible = false
	_remove.visible = false
	_cancel.visible = true
	_confirm.visible = not confirm_text.is_empty()
	_confirm.text = confirm_text
	_confirm.disabled = not enabled
	_style(_confirm, color)


func _add_button(color: Color, pressed_signal: Signal) -> Button:
	var button := Button.new()
	button.custom_minimum_size = BUTTON_SIZE
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 38)
	HudStyle.color_text(button)
	_style(button, color)
	button.pressed.connect(pressed_signal.emit)
	add_child(button)
	return button


func _style(button: Button, color: Color) -> void:
	for style_name in ["normal", "hover"]:
		button.add_theme_stylebox_override(style_name, HudStyle.box(color, HudStyle.BORDER, 6))
	button.add_theme_stylebox_override("pressed", HudStyle.box(color.darkened(0.12), HudStyle.TEXT, 8))
	button.add_theme_stylebox_override("disabled", HudStyle.box(Color(color, 0.5), Color(HudStyle.BORDER, 0.5), 6))
