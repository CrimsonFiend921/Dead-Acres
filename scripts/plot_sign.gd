class_name PlotSign
extends Node2D
## Floats over a planted plot: how long the crop still needs, or a badge that
## says it is ripe. Drawn above everything else on the farm, so a barn or a
## tree in front never hides it.

## Beside the head of the crop, in the gap between it and the crops behind.
const RIPE_CENTER := Vector2(61, -70)
const RIPE_SIZE := 58.0
## The badge with a tip stands over things that have nothing behind them.
const BADGE_CENTER := Vector2(0, -185)
const BADGE_SIZE := 116.0
const BADGE_TIP := 16.0
const WOOD := Color("9a4f2e")
const BOB_HEIGHT := 7.0
const BOB_SECONDS := 1.4

const BAR := Rect2(-66, 38, 132, 20)
const BAR_BORDER := 5.0
const TIME_BASELINE := 30.0
const TIME_SIZE := 46
const TIME_OUTLINE := 14
## The clock beside the bar. Its hand goes around once until the crop is ripe.
const CLOCK := preload("res://assets/sprites/hud/timer.png")
const CLOCK_SCALE := 0.36
const CLOCK_CORNER := Vector2(-124, -26)
const CLOCK_FACE := Vector2(91, 144)
const CLOCK_HAND := 50.0

## Every badge bobs to the same clock, so a full field moves as one.
const BOB := preload("res://assets/shaders/bob.gdshader")
const GROUP := &"plot_signs"

## The badge, a round wooden sign.
var icon: Texture2D = preload("res://assets/sprites/hud/ripe.png")

var has_tip := false

var _time := ""
var _progress := 0.0
var _is_ripe := false

static var _still: CanvasItemMaterial
static var _bobbing: ShaderMaterial


func _init() -> void:
	add_to_group(GROUP)
	add_to_group(GROUP)
	z_index = 2
	# Signs stay bright at night. All of them share this, so that they are drawn at once.
	if _still == null:
		_still = CanvasItemMaterial.new()
		_still.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		_bobbing = ShaderMaterial.new()
		_bobbing.shader = BOB
		_bobbing.set_shader_parameter("height", BOB_HEIGHT)
		_bobbing.set_shader_parameter("seconds", BOB_SECONDS)
	material = _still
	hide()


func show_time(seconds: int, progress: float) -> void:
	var time := brief_time(seconds)
	# A pixel of the bar is the smallest step worth redrawing for.
	if visible and not _is_ripe and time == _time and absf(progress - _progress) < 1.0 / BAR.size.x:
		return
	_is_ripe = false
	_time = time
	_progress = progress
	material = _still
	show()
	queue_redraw()


func show_ripe() -> void:
	_is_ripe = true
	material = _bobbing
	show()
	queue_redraw()


## Short enough to fit over one plot: "45s", "12m", "2h 5m".
static func brief_time(seconds: int) -> String:
	if seconds < 60:
		return "%ds" % seconds
	var minutes := ceili(seconds / 60.0)
	if minutes < 60:
		return "%dm" % minutes
	@warning_ignore("integer_division")
	var hours := minutes / 60
	return "%dh" % hours if minutes % 60 == 0 else "%dh %dm" % [hours, minutes % 60]


func _draw() -> void:
	if _is_ripe:
		_draw_badge()
	else:
		_draw_time()


func _draw_badge() -> void:
	if not has_tip:
		draw_texture_rect(icon, Rect2(RIPE_CENTER - Vector2.ONE * RIPE_SIZE / 2.0, Vector2.ONE * RIPE_SIZE), false)
		return
	var low := BADGE_CENTER + Vector2(0, BADGE_SIZE * 0.42)
	for layer: Array in [[HudStyle.TEXT, 5.0], [WOOD, 0.0]]:
		var grow: float = layer[1]
		draw_colored_polygon(PackedVector2Array([
			low + Vector2(20 + grow, 0), low + Vector2(0, BADGE_TIP + 8 + grow * 1.6), low - Vector2(20 + grow, 0)]), layer[0])
	draw_texture_rect(icon, Rect2(BADGE_CENTER - Vector2.ONE * BADGE_SIZE / 2.0, Vector2.ONE * BADGE_SIZE), false)


func _draw_time() -> void:
	draw_rect(BAR.grow(BAR_BORDER), HudStyle.TEXT)
	draw_rect(BAR, HudStyle.CARD)
	draw_rect(Rect2(BAR.position, BAR.size * Vector2(_progress, 1)), HudStyle.GO)
	var font := ThemeDB.fallback_font
	var corner := Vector2(BAR.position.x - 40, TIME_BASELINE)
	var width := BAR.size.x + 80
	draw_string_outline(font, corner, _time, HORIZONTAL_ALIGNMENT_CENTER, width, TIME_SIZE, TIME_OUTLINE, HudStyle.TEXT)
	draw_string(font, corner, _time, HORIZONTAL_ALIGNMENT_CENTER, width, TIME_SIZE, HudStyle.CARD)
	draw_texture_rect(CLOCK, Rect2(CLOCK_CORNER, CLOCK.get_size() * CLOCK_SCALE), false)
	var face := CLOCK_CORNER + CLOCK_FACE * CLOCK_SCALE
	draw_line(face, face + Vector2.UP.rotated(_progress * TAU) * CLOCK_HAND * CLOCK_SCALE, HudStyle.TEXT, 5.0, true)
	draw_circle(face, 4.0, HudStyle.TEXT, true, -1.0, true)
