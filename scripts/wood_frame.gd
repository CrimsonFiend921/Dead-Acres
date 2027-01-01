class_name WoodFrame
extends RefCounted
## Jon's blank wooden frames behind the numbers at the top of the farm screen, at
## any length: the ends keep their shape and the middle is cut or stretched.

## How much of the picture's height each end takes.
const END := 0.5


static func draw(on: CanvasItem, frame: Texture2D, place: Rect2) -> void:
	var whole := frame.get_size()
	var zoom := place.size.y / whole.y
	var end := whole.y * END
	var middle := place.size.x - end * zoom * 2.0
	var shown := minf(middle / zoom, whole.x - end * 2.0)
	var parts := [[0.0, end, 0.0, end * zoom], [end, shown, end * zoom, middle], [whole.x - end, end, place.size.x - end * zoom, end * zoom]]
	for part: Array in parts:
		on.draw_texture_rect_region(frame, Rect2(place.position + Vector2(part[2], 0), Vector2(part[3], place.size.y)), Rect2(part[0], 0, part[1], whole.y))
