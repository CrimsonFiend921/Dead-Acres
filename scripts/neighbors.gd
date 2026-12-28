class_name Neighbors
extends RefCounted
## How things on the farm help the plots around them. The layout of the farm is
## up to the player, so only what they placed counts.

## Two plots with the same crop side by side each earn this much extra gold.
const MATCH_BONUS := 0.1
## A scarecrow keeps the crows off, for this much extra gold.
const SCARECROW_BONUS := 0.2
## A crop planted near a well takes this much of its normal time.
const WELL_TIME := 0.75
## Wells and scarecrows reach this many tiles in every direction.
const REACH := 1

const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
## Buildings that help the plots in reach.
const HELPERS: Array[StringName] = [&"well", &"scarecrow"]


## Every cell a building on `cell` reaches, without its own.
static func in_reach(cell: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for col in range(-REACH, REACH + 1):
		for row in range(-REACH, REACH + 1):
			if col != 0 or row != 0:
				cells.append(cell + Vector2i(col, row))
	return cells


static func beside(cell: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for side in SIDES:
		cells.append(cell + side)
	return cells


## The cell of a building of this kind that reaches `cell`, or Ground.NO_CELL.
static func find_helper(structures: Dictionary[Vector2i, Structure], cell: Vector2i, id: StringName) -> Vector2i:
	for near in in_reach(cell):
		if structures.has(near) and structures[near].id == id:
			return near
	return Ground.NO_CELL
