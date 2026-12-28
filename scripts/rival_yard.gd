class_name RivalYard
extends Control
## The neighbor's yard behind an invasion. A stand-in put together from the
## asset pack until there is a painted backdrop: draw that in place of this.

## Where the ground starts, as a part of the screen's height.
const HORIZON := 0.36
const SKY: Array[Color] = [Color("8fd3f2"), Color("e3f5e1")]
const HILLS: Array[Color] = [Color("8fbf5e"), Color("7fb34c")]
const GRASS := Color("93c44c")
const PATCH := Color("8abb45")
const TUFT := Color("5f9133")
const PATH := Color("c79a62")

const HOUSE := preload("res://assets/sprites/buildings/farmhouse.png")
const SILO := preload("res://assets/sprites/buildings/silo.png")
const TREE := preload("res://assets/sprites/decorations/oak_tree.png")
const FENCE := preload("res://assets/sprites/decorations/fence_gate.png")
const SCARECROW := preload("res://assets/sprites/buildings/scarecrow.png")
const HAY := preload("res://assets/sprites/decorations/hay_bale.png")
const PUMPKIN := preload("res://assets/sprites/crops/pumpkin_mature.png")
const CORN := preload("res://assets/sprites/crops/corn_mature.png")


func _draw() -> void:
	var ground := size.y * HORIZON
	draw_polygon([Vector2.ZERO, Vector2(size.x, 0), Vector2(size.x, ground), Vector2(0, ground)],
		[SKY[0], SKY[0], SKY[1], SKY[1]])
	draw_ellipse(Vector2(size.x * 0.2, ground + 60), 620, 250, HILLS[0])
	draw_ellipse(Vector2(size.x * 0.9, ground + 70), 560, 210, HILLS[1])
	draw_rect(Rect2(0, ground, size.x, size.y - ground), GRASS)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in 16:
		draw_ellipse(_spot(rng, ground), rng.randf_range(80, 220), rng.randf_range(24, 60), PATCH)
	draw_ellipse(Vector2(size.x * 0.76, ground + 150), 190, 56, PATH)
	var blades := PackedVector2Array()
	for i in 90:
		var spot := _spot(rng, ground)
		for tip: Vector2 in [Vector2(-12, -16), Vector2(12, -16), Vector2(0, -24)]:
			blades.append_array([spot, spot + tip])
	draw_multiline(blades, TUFT, 5.0)
	_stand(TREE, Vector2(90, ground + 40), 3.0)
	_stand(SILO, Vector2(size.x * 0.47, ground + 50), 2.7)
	for x in range(0, int(size.x * 0.5), 200):
		_stand(FENCE, Vector2(x + 90, ground + 84), 1.9)
	_stand(HOUSE, Vector2(size.x * 0.76, ground + 130), 3.6)
	_stand(HAY, Vector2(size.x * 0.48, ground + 150), 1.7)
	# The field in front is kept clear for the fight.
	var front := size.y - 250.0
	_stand(SCARECROW, Vector2(size.x - 110, front + 30), 2.0)
	for i in 5:
		_stand(PUMPKIN if i % 2 == 0 else CORN, Vector2(90 + i * 180, front + 110 + i % 2 * 40), 1.5)


func _spot(rng: RandomNumberGenerator, ground: float) -> Vector2:
	return Vector2(rng.randf_range(0, size.x), rng.randf_range(ground + 60, size.y))


## Draws a picture with its bottom center at `foot`.
func _stand(art: Texture2D, foot: Vector2, scaled: float) -> void:
	var drawn := art.get_size() * scaled
	draw_texture_rect(art, Rect2(foot - Vector2(drawn.x / 2.0, drawn.y), drawn), false)
