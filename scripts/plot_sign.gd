class_name PlotSign
extends Node2D
## Floats over a planted plot: how long the crop still needs, or a badge that
## says it is ripe. Drawn above everything else on the farm, so a barn or a
## tree in front never hides it.

## Beside the head of the crop, in the gap between it and the crops behind.
const RIPE_CENTER := Vector2(70, -96)
const RIPE_RADIUS := 21.0
const RIPE_ICON_SCALE := 0.6 * Sprites.SHARP
## The badge with a tip stands over things that have nothing behind them.
const BADGE_CENTER := Vector2(0, -192)
const BADGE_RADIUS := 27.0
const BADGE_TIP := 16.0
const ICON_SCALE := 0.78 * Sprites.SHARP
const BOB_HEIGHT := 7.0
const BOB_SECONDS := 1.4

const BAR := Rect2(-66, 38, 132, 20)
const BAR_BORDER := 5.0
const TIME_BASELINE := 30.0
const TIME_SIZE := 46
const TIME_OUTLINE := 14

const GROUP := &"plot_signs"

## The picture on the badge.
var icon: Texture2D = preload("res://assets/sprites/ui/check.png")

var has_tip := false

var _time := ""
var _progress := 0.0
var _is_ripe := false


func _init() -> void:
	add_to_group(GROUP)
	add_to_group(GROUP)
	z_index = 2
	# Signs stay bright at night.
	var bright := CanvasItemMaterial.new()
	bright.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = bright
	hide()


func _process(_delta: float) -> void:
	if _is_ripe:
		# Every badge bobs to the same clock, so a full field moves as one.
		var beat := Time.get_ticks_msec() / 1000.0 * TAU / BOB_SECONDS
		position.y = sin(beat) * BOB_HEIGHT


func show_time(seconds: int, progress: float) -> void:
	var time := brief_time(seconds)
	# A pixel of the bar is the smallest step worth redrawing for.
	if visible and not _is_ripe and time == _time and absf(progress - _progress) < 1.0 / BAR.size.x:
		return
	_is_ripe = false
	_time = time
	_progress = progress
	position.y = 0.0
	show()
	queue_redraw()


func show_ripe() -> void:
	_is_ripe = true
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
		draw_circle(RIPE_CENTER, RIPE_RADIUS + 5.0, HudStyle.TEXT, true, -1.0, true)
		draw_circle(RIPE_CENTER, RIPE_RADIUS, HudStyle.CARD, true, -1.0, true)
		var small := icon.get_size() * RIPE_ICON_SCALE
		draw_texture_rect(icon, Rect2(RIPE_CENTER - small / 2.0, small), false)
		return
	var tip := BADGE_CENTER + Vector2(0, BADGE_RADIUS + BADGE_TIP)
	var side := Vector2(BADGE_RADIUS * 0.55, BADGE_RADIUS * 0.75)
	for layer: Array in [[HudStyle.TEXT, 6.0], [HudStyle.CARD, 0.0]]:
		var color: Color = layer[0]
		var grow: float = layer[1]
		draw_colored_polygon(PackedVector2Array([
			BADGE_CENTER + side + Vector2(grow, 0),
			tip + Vector2(0, grow * 1.6),
			BADGE_CENTER + side * Vector2(-1, 1) - Vector2(grow, 0),
		]), color)
		draw_circle(BADGE_CENTER, BADGE_RADIUS + grow, color, true, -1.0, true)
	var size := icon.get_size() * ICON_SCALE
	draw_texture_rect(icon, Rect2(BADGE_CENTER - size / 2.0, size), false)


func _draw_time() -> void:
	draw_rect(BAR.grow(BAR_BORDER), HudStyle.TEXT)
	draw_rect(BAR, HudStyle.CARD)
	draw_rect(Rect2(BAR.position, BAR.size * Vector2(_progress, 1)), HudStyle.GO)
	var font := ThemeDB.fallback_font
	var corner := Vector2(BAR.position.x - 40, TIME_BASELINE)
	var width := BAR.size.x + 80
	draw_string_outline(font, corner, _time, HORIZONTAL_ALIGNMENT_CENTER, width, TIME_SIZE, TIME_OUTLINE, HudStyle.TEXT)
	draw_string(font, corner, _time, HORIZONTAL_ALIGNMENT_CENTER, width, TIME_SIZE, HudStyle.CARD)
