class_name Scenery
extends Node2D
## Everything standing around the farm: buildings behind it, the fence, hedge,
## and flowers along its edges, and wild growth on land not yet cleared.
## Sorted by depth together with the plots.

const SPRITE_SCALE := 1.95
const FENCE := preload("res://assets/sprites/decorations/fence_straight.png")
const BUSH := preload("res://assets/sprites/decorations/bush.png")
const FLOWERS := preload("res://assets/sprites/decorations/flower_patches.png")
const ROCK := preload("res://assets/sprites/decorations/rock.png")
const OAK := preload("res://assets/sprites/decorations/oak_tree.png")
const SPOOKY_TREE := preload("res://assets/sprites/decorations/dead_spooky_tree.png")

## The farm only grows toward the front, so these cells behind it stay free.
const LANDMARKS: Dictionary[Vector2, Texture2D] = {
	Vector2(-1.7, 1.2): preload("res://assets/sprites/buildings/barn.png"),
	Vector2(-2.3, -0.3): preload("res://assets/sprites/buildings/silo.png"),
	Vector2(1.0, -1.8): preload("res://assets/sprites/buildings/farmhouse.png"),
	Vector2(-1.3, -1.3): preload("res://assets/sprites/buildings/well.png"),
	Vector2(2.6, -1.3): preload("res://assets/sprites/buildings/scarecrow.png"),
	Vector2(-1.2, 2.5): preload("res://assets/sprites/decorations/hay_bale.png"),
	Vector2(-3.6, -2.2): OAK,
	Vector2(-2.4, -3.6): SPOOKY_TREE,
	Vector2(-4.4, -0.4): OAK,
	Vector2(-0.4, -4.2): OAK,
	Vector2(-3.4, 2.4): SPOOKY_TREE,
	Vector2(3.4, -3.2): OAK,
	Vector2(-2.4, 4.6): OAK,
	Vector2(5.2, -2.2): SPOOKY_TREE,
	Vector2(-2.2, 7.0): SPOOKY_TREE,
	Vector2(7.4, -2.4): OAK,
}
const WILD: Array[Texture2D] = [BUSH, ROCK, OAK, BUSH, SPOOKY_TREE, ROCK]
const WILD_REACH := 18

## Moves the edging just outside the outermost cells.
const MARGIN := 0.12

var _around_farm: Array[Node] = []


func _ready() -> void:
	for cell in LANDMARKS:
		_stand(LANDMARKS[cell], cell)


## Puts the edging around a farm of `size` by `size` cells.
func surround(size: int) -> void:
	for node in _around_farm:
		node.queue_free()
	_around_farm.clear()
	var near := -0.5 - MARGIN
	var far := size - 0.5 + MARGIN
	for i in size:
		_around_farm.append(_fence(Vector2(near, i)))
		_around_farm.append(_fence(Vector2(far, i)))
		for step: float in [-0.25, 0.25]:
			_around_farm.append(_stand(BUSH, Vector2(i + step, near), 1.7))
			_around_farm.append(_stand(FLOWERS, Vector2(i + step, far + 0.12), 0.95))
	_grow_wild(size)


## Scatters wild growth, always in the same places, over uncleared cells.
func _grow_wild(size: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for col in WILD_REACH:
		for row in WILD_REACH:
			var grows := rng.randf() < 0.2
			var spot := Vector2(col, row) + Vector2(rng.randf_range(-0.3, 0.3), rng.randf_range(-0.3, 0.3))
			var plant := WILD[rng.randi() % WILD.size()]
			if grows and maxi(col, row) > size:
				_around_farm.append(_stand(plant, spot))


## Adds a sprite whose bottom center stands on `cell`.
func _stand(texture: Texture2D, cell: Vector2, sprite_scale := SPRITE_SCALE) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.offset = -Vector2(texture.get_width() / 2.0, texture.get_height() - 8.0)
	sprite.scale = Vector2.ONE * sprite_scale
	sprite.position = FarmMap.to_world(cell)
	add_child(sprite)
	return sprite


## One fence panel along the edge of a cell, running with the rows.
func _fence(cell: Vector2) -> Sprite2D:
	var sprite := _stand(FENCE, cell)
	# The panel's own slope is a little flatter than the grid's.
	sprite.offset = -Vector2(50, 58)
	sprite.scale = Vector2(1.77, 1.95)
	return sprite
