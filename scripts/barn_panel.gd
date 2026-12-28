class_name BarnPanel
extends ColorRect
## Shows what the barn holds. Covers the screen; a tap anywhere closes it.

const ICON_SIZE := Vector2(130, 130)

var _count: Label
var _shelf: GridContainer


func _ready() -> void:
	hide()
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := HudStyle.box(HudStyle.CARD, HudStyle.BORDER, 10)
	style.set_content_margin_all(48)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 24)
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(rows)
	rows.add_child(HudStyle.label("Beginner barn", 60))
	_count = HudStyle.label("", 40)
	rows.add_child(_count)
	_shelf = GridContainer.new()
	_shelf.columns = 3
	_shelf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shelf.add_theme_constant_override("h_separation", 60)
	_shelf.add_theme_constant_override("v_separation", 24)
	rows.add_child(_shelf)
	rows.add_child(HudStyle.label("Tap to close", 32))


func open(barn: Barn, crop_ids: Array[StringName]) -> void:
	_count.text = "%d / %d crops stored" % [barn.stored(), barn.capacity()]
	for slot in _shelf.get_children():
		_shelf.remove_child(slot)
		slot.queue_free()
	for id in crop_ids:
		_shelf.add_child(_make_slot(id, barn.crops.get(id, 0)))
	show()


func _make_slot(crop_id: StringName, amount: int) -> Control:
	var slot := VBoxContainer.new()
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.modulate.a = 1.0 if amount > 0 else 0.4
	var icon := TextureRect.new()
	icon.texture = Sprites.crop_stages(crop_id)[Plot.Stage.HARVESTED]
	icon.custom_minimum_size = ICON_SIZE
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(icon)
	slot.add_child(HudStyle.label(str(amount), 44))
	return slot


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click and click.button_index == MOUSE_BUTTON_LEFT and not click.pressed:
		hide()
