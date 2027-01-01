class_name SnowCover
extends RefCounted
## The snow that lies on buildings and decorations in winter. It is a picture of its own for
## each of them, laid over the usual one, so nothing needs to be painted twice.

const ART := "res://assets/sprites/snow/%s"
## The snow pictures reach this many pixels further than what they lie on, to the top and to
## both sides. They end below the last bit of snow.
const MARGIN := 16.0


static func lies() -> bool:
	return Seasons.now() == &"winter"


## The snow for this picture, or null if there is none.
static func of(art: Texture2D) -> Texture2D:
	var path := ART % art.resource_path.get_file()
	return Sprites.texture(path) if ResourceLoader.exists(path) else null


## Covers `art`, which was drawn into `rect`. A negative width mirrors it, as for the art.
static func lay(on: CanvasItem, art: Texture2D, rect: Rect2, tint := Color.WHITE) -> void:
	if not lies():
		return
	var snow := of(art)
	if snow == null:
		return
	var zoom := rect.size.abs() / art.get_size()
	var size := snow.get_size() * zoom
	on.draw_texture_rect(snow, Rect2(rect.position - Vector2.ONE * MARGIN * zoom, size * Vector2(signf(rect.size.x), 1)), false, tint)


## Covers the part of `art` between two columns, which was drawn into `rect`.
static func lay_part(on: CanvasItem, art: Texture2D, rect: Rect2, from: float, to: float) -> void:
	if not lies():
		return
	var snow := of(art)
	if snow == null:
		return
	var zoom := rect.size / Vector2(to - from, art.get_height())
	# The outer parts have the snow that hangs over the edge.
	var left := 0.0 if from <= 0.0 else from + MARGIN
	var right := float(snow.get_width()) if to >= art.get_width() else to + MARGIN
	on.draw_texture_rect_region(snow,
		Rect2(rect.position + Vector2(left - MARGIN - from, -MARGIN) * zoom, Vector2(right - left, snow.get_height()) * zoom),
		Rect2(left, 0, right - left, snow.get_height()))
