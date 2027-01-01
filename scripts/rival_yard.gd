class_name RivalYard
extends Control
## The neighbor's yard behind an invasion. Jon's painted picture where there is one
## for this neighbor and this side of the phone. Otherwise a stand-in put together
## from the asset pack.

## Named after the neighbor, and `_wide` for a phone on its side.
const PAINTED := "res://assets/backdrops/yard_%s%s.webp"

## Where the ground starts, as a part of the screen's height.
const HORIZON := 0.36
## The place that the pictures of the player's own farm leave for the barn: its foot
## and its width, as parts of the picture.
const HOME_BARN := Vector3(0.49, 0.518, 0.29)
const HOME_BARN_WIDE := Vector3(0.5, 0.56, 0.2)
const LOOKS: Dictionary[StringName, Dictionary] = {
	&"pete": {"sky": [Color("8fd3f2"), Color("e3f5e1")], "hills": [Color("8fbf5e"), Color("7fb34c")],
		"grass": Color("93c44c"), "patch": Color("8abb45"), "tuft": Color("5f9133"), "path": Color("c79a62")},
	&"plum": {"sky": [Color("b9a7e8"), Color("ffe3ea")], "hills": [Color("9a86c4"), Color("7fa869")],
		"grass": Color("86bb62"), "patch": Color("7bb05a"), "tuft": Color("4f8446"), "path": Color("b48bb0")},
	&"bristle": {"sky": [Color("f2925c"), Color("ffe2a0")], "hills": [Color("c4804e"), Color("b06c42")],
		"grass": Color("dcb263"), "patch": Color("d0a355"), "tuft": Color("a67c38"), "path": Color("a9713f")},
	&"brack": {"sky": [Color("7fb8b0"), Color("e0ecc0")], "hills": [Color("5f8a62"), Color("4f7a5a")],
		"grass": Color("7f9a52"), "patch": Color("6f8c4c"), "tuft": Color("4a6b38"), "path": Color("8a7a4a")},
}

const HOUSE := preload("res://assets/sprites/buildings/farmhouse.png")
const SILO := preload("res://assets/sprites/buildings/silo.png")
const TREE := preload("res://assets/sprites/decorations/oak_tree.png")
const FENCE := preload("res://assets/sprites/decorations/fence_gate.png")
const SCARECROW := preload("res://assets/sprites/buildings/scarecrow.png")
const BARN := preload("res://assets/sprites/buildings/barn_grand.png")
const WELL := preload("res://assets/sprites/buildings/well.png")
const BUSH := preload("res://assets/sprites/decorations/bush.png")
const ROCK := preload("res://assets/sprites/decorations/rock.png")
const DEAD_TREE := preload("res://assets/sprites/decorations/dead_spooky_tree.png")
const HAY := preload("res://assets/sprites/decorations/hay_bale.png")
## How much smaller the pictures that were redrawn sharper are drawn here.
const SHRINK: Dictionary[Texture2D, float] = {HOUSE: 0.504, SILO: 0.607, TREE: 0.504, SCARECROW: 0.642,
	WELL: 0.602, BUSH: 0.506, ROCK: 0.506, DEAD_TREE: 0.514, HAY: 0.505}
const PUMPKIN := preload("res://assets/sprites/crops/pumpkin_mature.png")
const POND := preload("res://assets/sprites/decorations/frog_pond.png")
const CORN := preload("res://assets/sprites/crops/corn_mature.png")


## Whose farm this is, from Rival.ALL.
var rival := Rival.FIRST
## The barn on the player's own farm.
var barn_level := 0


var _light := LampGlow.by_the_clock()
var _picture: Texture2D
var _picture_path := ""


func _init() -> void:
	add_child(_light)


func _draw() -> void:
	var picture := painted()
	if picture:
		# Fills the screen, and stays the same in the middle.
		var shown := size / maxf(size.x / picture.get_width(), size.y / picture.get_height())
		var part := Rect2((picture.get_size() - shown) / 2.0, shown)
		draw_texture_rect_region(picture, Rect2(Vector2.ZERO, size), part)
		var lit := [[picture, Rect2(-part.position * size.x / shown.x, picture.get_size() * size.x / shown.x)]]
		if rival == Raid.HOME:
			var barn := Barn.texture(barn_level)
			var spot := HOME_BARN_WIDE if size.x > size.y else HOME_BARN
			var zoom := size.x / shown.x
			_stand(barn, (Vector2(spot.x, spot.y) * picture.get_size() - part.position) * zoom,
				spot.z * picture.get_width() * zoom / barn.get_width() / Sprites.SHARP)
			var wide := spot.z * picture.get_width() * zoom
			var tall := wide * barn.get_height() / barn.get_width()
			var foot := (Vector2(spot.x, spot.y) * picture.get_size() - part.position) * zoom
			lit.append([barn, Rect2(foot - Vector2(wide / 2.0, tall), Vector2(wide, tall))])
		_light.put(lit)
		return
	_light.put([])
	var look := LOOKS[rival]
	var sky: Array = look["sky"]
	var ground := size.y * HORIZON
	draw_polygon([Vector2.ZERO, Vector2(size.x, 0), Vector2(size.x, ground), Vector2(0, ground)],
		[sky[0], sky[0], sky[1], sky[1]])
	draw_ellipse(Vector2(size.x * 0.2, ground + 60), maxf(620, size.x * 0.42), 250, look["hills"][0])
	draw_ellipse(Vector2(size.x * 0.9, ground + 70), maxf(560, size.x * 0.4), 210, look["hills"][1])
	draw_rect(Rect2(0, ground, size.x, size.y - ground), look["grass"])
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in int(size.x / 67.5):
		draw_ellipse(_spot(rng, ground), rng.randf_range(80, 220), rng.randf_range(24, 60), look["patch"])
	draw_ellipse(Vector2(size.x * 0.76, ground + 150), 190, 56, look["path"])
	var blades := PackedVector2Array()
	for i in int(size.x / 12.0):
		var spot := _spot(rng, ground)
		for tip: Vector2 in [Vector2(-12, -16), Vector2(12, -16), Vector2(0, -24)]:
			blades.append_array([spot, spot + tip])
	draw_multiline(blades, look["tuft"], 5.0)
	match rival:
		&"plum":
			_furnish_orchard(ground)
		&"bristle":
			_furnish_ranch(ground)
		&"brack":
			_furnish_swamp(ground)
		_:
			_furnish_farm(ground)


## The painted yard, or null.
func painted() -> Texture2D:
	var path := PAINTED % [rival, "_wide" if size.x > size.y else ""]
	if path != _picture_path:
		_picture_path = path
		_picture = load(path) if ResourceLoader.exists(path) else null
	return _picture


# The middle of every yard is kept clear for the fight.
func _furnish_farm(ground: float) -> void:
	_stand(TREE, Vector2(90, ground + 40), 3.0)
	_stand(SILO, Vector2(size.x * 0.47, ground + 50), 2.7)
	for x in range(0, int(size.x * 0.5), 200):
		_stand(FENCE, Vector2(x + 90, ground + 84), 1.9)
	_stand(HOUSE, Vector2(size.x * 0.76, ground + 130), 3.6)
	_stand(HAY, Vector2(size.x * 0.48, ground + 150), 1.7)
	var front := size.y - 250.0
	_stand(SCARECROW, Vector2(size.x - 110, front + 30), 2.0)
	for i in _across(180):
		_stand(PUMPKIN if i % 2 == 0 else CORN, Vector2(90 + i * 180, front + 110 + i % 2 * 40), 1.5)


func _furnish_orchard(ground: float) -> void:
	for i in _across(130) * 3 / 5:
		_stand(TREE, Vector2(60 + i * 130, ground + 30 + i % 2 * 46), 2.5 + i % 2 * 0.5)
	_stand(HOUSE, Vector2(size.x * 0.78, ground + 130), 3.4)
	_stand(WELL, Vector2(size.x * 0.5, ground + 150), 1.9)
	for i in _across(150) * 3 / 7:
		_stand(BUSH, Vector2(80 + i * 150, ground + 120), 1.6)
	var front := size.y - 250.0
	_stand(TREE, Vector2(size.x - 70, front + 150), 3.2)
	for i in _across(180):
		_stand(BUSH if i % 2 == 0 else PUMPKIN, Vector2(90 + i * 180, front + 110 + i % 2 * 40), 1.6)


func _furnish_ranch(ground: float) -> void:
	_stand(DEAD_TREE, Vector2(100, ground + 40), 3.0)
	_stand(SILO, Vector2(size.x * 0.3, ground + 50), 2.9)
	_stand(SILO, Vector2(size.x * 0.44, ground + 56), 2.5)
	for x in range(0, int(size.x * 0.5), 200):
		_stand(FENCE, Vector2(x + 90, ground + 96), 1.9)
	_stand(BARN, Vector2(size.x * 0.77, ground + 140), 0.85)
	_stand(HAY, Vector2(size.x * 0.5, ground + 160), 1.9)
	var front := size.y - 250.0
	_stand(DEAD_TREE, Vector2(size.x - 90, front + 60), 2.6)
	for i in _across(180):
		_stand(HAY if i % 2 == 0 else ROCK, Vector2(90 + i * 180, front + 110 + i % 2 * 40), 1.6)


func _furnish_swamp(ground: float) -> void:
	for i in _across(170) / 2 + 1:
		_stand(DEAD_TREE, Vector2(70 + i * 170, ground + 30 + i % 2 * 40), 2.4 + i % 2 * 0.6)
	for x in range(0, int(size.x * 0.5), 200):
		_stand(FENCE, Vector2(x + 90, ground + 96), 1.9)
	_stand(HOUSE, Vector2(size.x * 0.78, ground + 130), 3.2)
	_stand(POND, Vector2(size.x * 0.46, ground + 190), 1.9)
	var front := size.y - 250.0
	_stand(POND, Vector2(size.x - 130, front + 70), 1.8)
	for i in _across(180):
		_stand(BUSH if i % 2 == 0 else ROCK, Vector2(90 + i * 180, front + 110 + i % 2 * 40), 1.6)


## How many things fit side by side at this distance, up to the one in the corner.
func _across(apart: float) -> int:
	return maxi(5, int((size.x - 180.0) / apart))


func _spot(rng: RandomNumberGenerator, ground: float) -> Vector2:
	return Vector2(rng.randf_range(0, size.x), rng.randf_range(ground + 60, size.y))


## Draws a picture with its bottom center at `foot`.
func _stand(art: Texture2D, foot: Vector2, scaled: float) -> void:
	var drawn := art.get_size() * scaled * Sprites.SHARP * float(SHRINK.get(art, 1.0))
	draw_texture_rect(art, Rect2(foot - Vector2(drawn.x / 2.0, drawn.y), drawn), false)
