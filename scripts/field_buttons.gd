class_name FieldButtons
extends HBoxContainer
## The one-tap buttons on the farm, see Shortcuts: one for each job the player owns, or a
## single wide one for the whole round once it is all three.

signal pressed(id: StringName)

const SIZE := Vector2(148, 164)
const WIDE := Vector2(476, 164)
const GAP := 16
const PICTURE_SIZE := Vector2(104, 104)
const PALE := 0.55

var _buttons: Dictionary[StringName, Button] = {}
var _counts: Dictionary[StringName, Label] = {}


func _init() -> void:
	add_theme_constant_override("separation", GAP)
	mouse_filter = MOUSE_FILTER_IGNORE
	for id in Shortcuts.JOBS:
		var button := _make(id, SIZE)
		var picture := HudStyle.picture(Shortcuts.picture(id), PICTURE_SIZE)
		picture.position = Vector2(22, 14)
		button.add_child(picture)
		var count := HudStyle.label("", 36)
		HudStyle.outline(count, 12)
		count.position = Vector2(14, SIZE.y - 60)
		button.add_child(count)
		_counts[id] = count
	var round_button := _make(Shortcuts.BUNDLE, WIDE)
	var parts := VBoxContainer.new()
	parts.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 12)
	parts.mouse_filter = MOUSE_FILTER_IGNORE
	parts.alignment = BoxContainer.ALIGNMENT_CENTER
	parts.add_theme_constant_override("separation", 2)
	round_button.add_child(parts)
	var pictures := HBoxContainer.new()
	pictures.alignment = BoxContainer.ALIGNMENT_CENTER
	pictures.mouse_filter = MOUSE_FILTER_IGNORE
	pictures.add_theme_constant_override("separation", 24)
	parts.add_child(pictures)
	for id in Shortcuts.JOBS:
		pictures.add_child(HudStyle.picture(Shortcuts.picture(id), Vector2(84, 84)))
	parts.add_child(HudStyle.label("Do the round", 34))


func show_owned(shortcuts: Shortcuts) -> void:
	var has_all := shortcuts.has(Shortcuts.BUNDLE)
	for id in _buttons:
		_buttons[id].visible = has_all if id == Shortcuts.BUNDLE else not has_all and shortcuts.has(id)
	size.x = 0.0


## `counts` has how many plots each job could do right now.
func show_work(counts: Dictionary[StringName, int]) -> void:
	for id in Shortcuts.JOBS:
		_counts[id].text = str(counts[id]) if counts[id] > 0 else ""
		_enable(_buttons[id], counts[id] > 0)
	_enable(_buttons[Shortcuts.BUNDLE], counts.values().max() > 0)


func _enable(button: Button, is_on: bool) -> void:
	button.disabled = not is_on
	for child: Control in button.get_children():
		child.modulate.a = 1.0 if is_on else PALE


func _make(id: StringName, room: Vector2) -> Button:
	var button := HudStyle.button("", room, 34, HudStyle.GO if id == Shortcuts.BUNDLE else HudStyle.CARD)
	button.name = String(id).capitalize()
	button.pressed.connect(pressed.emit.bind(id))
	button.hide()
	add_child(button)
	_buttons[id] = button
	return button
