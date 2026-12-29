class_name ActionBar
extends HBoxContainer
## Cancel, flip and confirm buttons, shown at the bottom of the screen while the
## player places or removes something.

signal confirmed
signal cancelled
signal flipped

const BUTTON_SIZE := Vector2(320, 128)

var _cancel: Button
var _flip: Button
var _confirm: Button


func _ready() -> void:
	_cancel = _add_button(HudStyle.CARD, cancelled)
	_flip = _add_button(HudStyle.CARD, flipped)
	_flip.text = "Flip"
	_confirm = _add_button(HudStyle.GO, confirmed)
	hide()


## Offers a way out, and a confirm button unless `confirm_text` is empty.
func show_choice(confirm_text: String, color := HudStyle.GO, enabled := true,
		can_flip := false, cancel_text := "Cancel") -> void:
	_cancel.text = cancel_text
	_flip.visible = can_flip
	_confirm.visible = not confirm_text.is_empty()
	_confirm.text = confirm_text
	_confirm.disabled = not enabled
	HudStyle.style_button(_confirm, color)
	show()


func confirm_spot() -> Vector2:
	if not _confirm.is_visible_in_tree() or _confirm.disabled:
		return Vector2.INF
	return _confirm.get_global_rect().position + Vector2(_confirm.size.x / 2.0, 0)


func _add_button(color: Color, pressed_signal: Signal) -> Button:
	var button := Button.new()
	button.custom_minimum_size = BUTTON_SIZE
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", HudStyle.text_size(42))
	HudStyle.color_text(button)
	HudStyle.style_button(button, color)
	button.pressed.connect(pressed_signal.emit)
	add_child(button)
	return button
