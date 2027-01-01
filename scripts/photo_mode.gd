class_name PhotoMode
extends CanvasLayer
## The farm without its buttons, to take a picture of. The player can still look
## around. Afterwards the picture shows, and can be shared.

signal closed

const BUTTON := Vector2(470, 116)
const FLASH_SECONDS := 0.35
const FRAME := 26

var _sign := HudStyle.label("", 44)
var _badge := PrestigeBadge.new(130.0)
var _hint := Message.new()
var _buttons := HBoxContainer.new()
var _take := HudStyle.button("Take a picture", BUTTON, 40)
var _leave := HudStyle.button("Close", BUTTON, 40, HudStyle.CARD)
var _flash := ColorRect.new()
var _frame := PanelContainer.new()
var _photo := TextureRect.new()
var _is_showing := false


func _init(level: int, prestiges := 0) -> void:
	layer = 5
	_sign.text = "Dead Acres, level %d" % level
	if prestiges > 0:
		_sign.text += "\n" + Prestige.title(prestiges)
		_badge.show_count(prestiges)


func _ready() -> void:
	HudStyle.outline(_sign, 16)
	_sign.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_sign.offset_top = 90
	_sign.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_sign)
	_sign.add_child(_badge)
	_badge.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_badge.position = Vector2(_badge.position.x, _sign.get_combined_minimum_size().y + 6.0)
	var border := HudStyle.flat(HudStyle.CARD, HudStyle.BORDER, 8)
	border.set_content_margin_all(FRAME)
	_frame.add_theme_stylebox_override("panel", border)
	_frame.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_frame.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_frame.grow_vertical = Control.GROW_DIRECTION_BOTH
	_photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_frame.add_child(_photo)
	_frame.hide()
	add_child(_frame)
	add_child(_hint)
	_hint.sit_above(200)
	_hint.stays = true
	_hint.text = "Drag to look around, and pinch to come closer."
	_buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	_buttons.add_theme_constant_override("separation", 24)
	_buttons.add_child(_leave)
	_buttons.add_child(_take)
	add_child(_buttons)
	_buttons.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE)
	_buttons.position.y -= 50
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.modulate.a = 0.0
	add_child(_flash)
	_take.pressed.connect(_press)
	_leave.pressed.connect(back)


## Back to the farm for another picture, or out of here.
func back() -> void:
	if not _is_showing:
		closed.emit()
		return
	_is_showing = false
	_frame.hide()
	_sign.show()
	_take.show()
	_take.text = "Take a picture"
	_leave.text = "Close"
	_hint.text = "Drag to look around, and pinch to come closer."


func _press() -> void:
	if _is_showing:
		Photos.share()
	else:
		take()


## Without a screen there is nothing to take a picture of.
func take() -> void:
	_buttons.hide()
	_hint.hide()
	await RenderingServer.frame_post_draw
	var picture := get_viewport().get_texture().get_image()
	_buttons.show()
	_hint.show()
	Sound.play("wake")
	_flash.modulate.a = 1.0
	create_tween().tween_property(_flash, "modulate:a", 0.0, FLASH_SECONDS)
	var is_saved := Photos.save(picture)
	if picture:
		_photo.texture = ImageTexture.create_from_image(picture)
	var room := _flash.size
	_photo.custom_minimum_size = room * 0.68
	_is_showing = true
	_sign.hide()
	_frame.show()
	_leave.text = "Another one"
	_take.text = "Share"
	_take.visible = Photos.can_share()
	_hint.text = "It's in your gallery!" if is_saved else "Your phone couldn't save it. A screenshot works too!"
