class_name FarmMap
extends RefCounted
## Converts between farm cells and world positions on the isometric grid.
## Cell (0, 0) is the back corner and never moves. Columns run down and to the
## right, rows run down and to the left.

const TILE := Vector2(284, 150)


static func to_world(cell: Vector2) -> Vector2:
	return Vector2(cell.x - cell.y, cell.x + cell.y) * TILE / 2.0


static func to_cell(point: Vector2) -> Vector2i:
	var across := point / (TILE / 2.0)
	return Vector2i((Vector2(across.y + across.x, across.y - across.x) / 2.0).round())


## Corners of the diamond covering `span` cells whose back cell is `cell`.
static func diamond(cell: Vector2, span := Vector2.ONE) -> PackedVector2Array:
	var back := cell - Vector2(0.5, 0.5)
	return PackedVector2Array([
		to_world(back), to_world(back + Vector2(span.x, 0)),
		to_world(back + span), to_world(back + Vector2(0, span.y)),
	])


## Center of a square farm of `size` by `size` cells.
static func middle(size: float) -> Vector2:
	return to_world(Vector2.ONE * (size - 1.0) / 2.0)


## Center of a block of cells.
static func center_of(cells: Rect2i) -> Vector2:
	return to_world(Vector2(cells.position) + Vector2(cells.size - Vector2i.ONE) / 2.0)
