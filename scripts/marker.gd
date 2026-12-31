class_name Marker
extends Node2D
## Marks cells on the farm: the preview of something about to be placed, or
## the thing about to be removed.

const FREE := Color(0.75, 1.0, 0.45, 0.6)
const BLOCKED := Color(1.0, 0.25, 0.15, 0.6)
const PREVIEW_TINT := Color(1, 1, 1, 0.8)

const GLOW := Color(1.0, 0.87, 0.3, 0.45)

var cells := Rect2i()
## Cells that would help, or be helped by, what is being placed.
var glowing: Array[Vector2i] = []:
	set(value):
		glowing = value
		queue_redraw()

var _color := FREE
var _texture: Texture2D
var _texture_rect := Rect2()


## `texture` is the preview, drawn in `texture_rect` around the cells' center.
func mark(new_cells: Rect2i, color: Color, texture: Texture2D = null, texture_rect := Rect2()) -> void:
	cells = new_cells
	_color = color
	_texture = texture
	_texture_rect = texture_rect
	position = FarmMap.center_of(cells)
	queue_redraw()


func clear() -> void:
	cells = Rect2i()
	glowing = []
	queue_redraw()


func _draw() -> void:
	if not cells.has_area():
		return
	for cell in glowing:
		var tile := FarmMap.diamond(cell)
		draw_colored_polygon(Transform2D(0.0, -position) * tile, GLOW)
	var outline := FarmMap.diamond(-Vector2(cells.size - Vector2i.ONE) / 2.0, cells.size)
	if _texture:
		draw_texture_rect(_texture, _texture_rect, false, PREVIEW_TINT)
		SnowCover.lay(self, _texture, _texture_rect, PREVIEW_TINT)
	draw_colored_polygon(outline, _color if not _texture else Color(_color, 0.35))
	outline.append(outline[0])
	draw_polyline(outline, Color(_color, 1.0), 6.0, true)
