class_name GoldCounter
extends PanelContainer
## How much gold or how many brains the player has, at the top right of the farm
## screen, on a wooden frame that grows with the number. A tap opens the Store.

signal tapped

const FRAME := preload("res://assets/sprites/hud/counter.png")
## The frame starts under the picture, which is taller than the frame.
const FRAME_LEFT := 30.0
const FRAME_INSET := 6.0
const PICTURE_SIZE := Vector2(84, 84)

@export var picture: Texture2D = preload("res://assets/sprites/hud/coin.png")

var _amount := HudStyle.label("", 44)
var _shown := -1
var _bounce: Tween
var _count: Tween
## Counts up to the amount after gold comes in.
var _counted := 0:
	set(value):
		_counted = value
		_amount.text = HudStyle.number(value)

const COUNT_SECONDS := 0.6


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	var style := StyleBoxEmpty.new()
	style.content_margin_right = 28
	add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	row.add_child(HudStyle.picture(picture, PICTURE_SIZE))
	HudStyle.outline(_amount, 12)
	row.add_child(_amount)
	add_child(row)


## Leads to the Store.
func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click and click.button_index == MOUSE_BUTTON_LEFT and not click.pressed:
		tapped.emit()


func _draw() -> void:
	WoodFrame.draw(self, FRAME, Rect2(FRAME_LEFT, FRAME_INSET, size.x - FRAME_LEFT, size.y - FRAME_INSET * 2.0))


func show_amount(amount: int) -> void:
	if amount == _shown:
		return
	var is_first := _shown < 0
	_shown = amount
	if _count:
		_count.kill()
	if is_first or amount < _counted:
		_counted = amount
	else:
		_count = create_tween()
		_count.tween_property(self, "_counted", amount, COUNT_SECONDS).set_ease(Tween.EASE_OUT)
	if is_first:
		return
	if _bounce:
		_bounce.kill()
	pivot_offset = size / 2.0
	scale = Vector2.ONE * 1.15
	_bounce = create_tween()
	_bounce.tween_property(self, "scale", Vector2.ONE, 0.3) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
