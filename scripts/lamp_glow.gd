class_name LampGlow
extends Node2D
## The glow of the lamps in a picture at night: a bright spot on the glass, and a soft ring of
## light around it. Every lamp has its own, as large as the lamp, so that the picture around
## it stays easy to see.

## Where the lamps are, by the name of the picture: x, y, half the height of the glass, and a
## color if it isn't warm yellow. Made by a script that the README of the art folder names.
const SPOTS := preload("res://assets/sprites/lamps.json")
const COLORS: Dictionary[String, Color] = {
	"": Color(1.0, 0.76, 0.36),
	"fire": Color(1.0, 0.56, 0.2),
	"green": Color(0.5, 1.0, 0.35),
	"red": Color(1.0, 0.3, 0.25),
	"blue": Color(0.3, 0.75, 1.0),
	"pink": Color(1.0, 0.5, 0.9),
}
## How far the spot and the ring reach, next to the glass, and how strong they are.
const SPOT := 1.9
const SPOT_LIGHT := 0.5
const RING := 5.5
const RING_LIGHT := 0.34

static var _shared: CanvasItemMaterial

## What it lies on, as [picture, where it was drawn]. A negative width mirrors it.
var _on: Array = []
## The one who carries the lamp, or null.
var _bearer: AnimatedSprite2D
var _shown: Texture2D


func _init() -> void:
	if _shared == null:
		_shared = CanvasItemMaterial.new()
		_shared.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = _shared
	set_process(false)


static func spots(art: Texture2D) -> Array:
	var path := art.resource_path.get_basename()
	# A zombie changed by a crop has its name only in its folder.
	var id := path.get_file() if not "/mixed/" in path else "%s_%s" % [path.get_base_dir().get_file(), path.get_file()]
	return SPOTS.data.get(id, [])


static func has(art: Texture2D) -> bool:
	return not spots(art).is_empty()


## The glow for something on the farm. `now` is the one it has, or null. By day there is none
## until the first evening.
static func of(thing: Node2D, now: LampGlow, darkness: float) -> LampGlow:
	if now == null and darkness > 0.0:
		now = LampGlow.new()
		thing.add_child(now)
		thing.queue_redraw()
	if now:
		now.light(darkness)
	return now


## One that looks at the clock by itself.
static func by_the_clock() -> LampGlow:
	var glow := LampGlow.new()
	glow.set_process(true)
	glow.light(Daylight.darkness())
	return glow


static func carries(character: StringName) -> bool:
	return SPOTS.data.has("%s_idle" % character)


## For a lamp in someone's hand. It follows every picture of the animation.
static func carried(bearer: AnimatedSprite2D) -> LampGlow:
	var glow := by_the_clock()
	glow._bearer = bearer
	return glow


func light(darkness: float) -> void:
	visible = darkness > 0.0
	modulate.a = darkness


func put(on: Array) -> void:
	if on != _on:
		_on = on
		queue_redraw()


func _process(_delta: float) -> void:
	light(Daylight.darkness())
	if _bearer == null or not visible:
		return
	var frame := _bearer.sprite_frames.get_frame_texture(_bearer.animation, _bearer.frame) as AtlasTexture
	if frame and frame.atlas != _shown:
		_shown = frame.atlas
		put([[_shown, Rect2(_bearer.offset + frame.margin.position, _shown.get_size())]])


func _draw() -> void:
	for lit: Array in _on:
		var art: Texture2D = lit[0]
		var rect: Rect2 = lit[1]
		var zoom := rect.size.abs() / art.get_size()
		for spot: Array in spots(art):
			var at := Vector2(spot[0], spot[1]) * zoom
			if rect.size.x < 0.0:
				at.x = -rect.size.x - at.x
			var color: Color = COLORS[spot[3] if spot.size() > 3 else ""]
			_shine(rect.position + at, spot[2] * zoom.y * RING, Color(color, RING_LIGHT))
			_shine(rect.position + at, spot[2] * zoom.y * SPOT, Color(color, SPOT_LIGHT))


func _shine(at: Vector2, reach: float, color: Color) -> void:
	draw_texture_rect(Plot.puff(), Rect2(at - Vector2.ONE * reach, Vector2.ONE * reach * 2.0), false, color)
