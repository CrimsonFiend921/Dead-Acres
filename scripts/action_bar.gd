class_name ActionBar
extends HBoxContainer
## Cancel, rotate, delete and confirm buttons, shown at the bottom of the screen
## while the player places or edits something.

signal confirmed
signal cancelled
signal rotated
signal deleted

const BUTTON_SIZE := Vector2(320, 128)
## With four buttons in a row.
const NARROW := 244.0

var _cancel: Button
var _rotate: Button
var _delete: Button
var _confirm: Button


func _ready() -> void:
	_cancel = _add_button(HudStyle.CARD, cancelled)
	_rotate = _add_button(HudStyle.CARD, rotated)
	_rotate.text = "Rotate"
	_delete = _add_button(HudStyle.STOP, deleted)
	_delete.text = "Delete"
	_confirm = _add_button(HudStyle.GO, confirmed)
	hide()


## Offers a way out, and a confirm button unless `confirm_text` is empty.
func show_choice(confirm_text: String, color := HudStyle.GO, enabled := true,
		can_rotate := false, cancel_text := "Cancel", can_delete := false) -> void:
	_cancel.text = cancel_text
	_rotate.visible = can_rotate
	_delete.visible = can_delete
	_confirm.visible = not confirm_text.is_empty()
	_confirm.text = confirm_text
	_confirm.disabled = not enabled
	HudStyle.style_button(_confirm, color)
	for button: Button in [_cancel, _rotate, _delete, _confirm]:
		button.custom_minimum_size.x = NARROW if can_rotate and can_delete else BUTTON_SIZE.x
	show()


func confirm_spot() -> Rect2:
	if not _confirm.is_visible_in_tree() or _confirm.disabled:
		return Pointer.NOWHERE
	return _confirm.get_global_rect()


## Where the player ends placing things.
func done_spot() -> Rect2:
	return _cancel.get_global_rect() if _cancel.is_visible_in_tree() else Pointer.NOWHERE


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
