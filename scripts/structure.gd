class_name Structure
extends Node2D
## A building, fence, plant or decoration the player placed. The node's position
## is the center of its footprint.

## `scale` enlarges the sprite and `base` is where its bottom sits, below the
## center of the footprint. The fences are stretched to follow the grid, so
## that pieces on neighboring cells line up.
const CATALOG: Dictionary[StringName, Dictionary] = {
	&"farmhouse": {"title": "House", "art": "buildings/farmhouse.png", "span": Vector2i(2, 2), "scale": Vector2(1.575, 1.575), "base": 135.0},
	&"silo": {"title": "Silo", "art": "buildings/silo.png", "scale": Vector2(1.208, 1.208), "base": 58.0},
	&"well": {"title": "Well", "art": "buildings/well.png", "scale": Vector2(1.05, 1.05), "base": 55.0},
	&"kitchen": {"title": "Kitchen", "art": "buildings/kitchen.png", "scale": Vector2(0.5, 0.5), "base": 62.0},
	&"greenhouse": {"title": "Greenhouse", "art": "buildings/greenhouse.png", "span": Vector2i(2, 2), "scale": Vector2(1.1, 1.1), "base": 126.0},
	&"grave": {"title": "Grave", "art": "terrain/grave_plot_fresh.png", "scale": Vector2(0.5635, 0.5635), "base": 78.0},
	&"order_board": {"title": "Order board", "art": "buildings/order_board.png", "scale": Vector2(0.6, 0.6), "base": 33.0},
	&"sentry_fence": {"title": "Sentry fence", "art": "buildings/sentry_fence.png", "span": Vector2i(2, 2), "scale": Vector2(1.1, 1.1), "base": 128.0},
	&"wheelbarrow": {"title": "Wheelbarrow", "art": "buildings/wheelbarrow.png", "scale": Vector2(0.62, 0.62), "base": 46.0},
	&"fence": {"title": "Fence", "art": "decorations/fence_straight.png", "scale": Vector2(0.966, 1.155), "base": 47.0},
	&"corner": {"title": "Front corner", "art": "decorations/fence_corner.png", "scale": Vector2(0.788, 0.856), "base": 7.0},
	&"corner_back": {"title": "Back corner", "art": "decorations/fence_corner_back.png", "scale": Vector2(0.4, 0.4), "base": 36.0},
	&"corner_side": {"title": "Side corner", "art": "decorations/fence_corner_side.png", "scale": Vector2(0.4, 0.4), "base": 36.0},
	&"gate": {"title": "Gate", "art": "decorations/fence_gate_side.png", "scale": Vector2(0.43, 0.43), "base": 26.0},
	&"flowers": {"title": "Flowers", "art": "decorations/flower_patches.png", "scale": Vector2(1.26, 1.26), "base": 68.0},
	&"bush": {"title": "Bush", "art": "decorations/bush.png", "scale": Vector2(1.103, 1.103), "base": 48.0},
	&"oak_tree": {"title": "Oak tree", "art": "decorations/oak_tree.png", "scale": Vector2(1.365, 1.365), "base": 42.0},
	&"dead_tree": {"title": "Dead tree", "art": "decorations/dead_spooky_tree.png", "scale": Vector2(1.312, 1.312), "base": 50.0},
	&"scarecrow": {"title": "Scarecrow", "art": "buildings/scarecrow.png", "scale": Vector2(0.997, 0.997), "base": 30.0},
	&"hay_bale": {"title": "Hay bale", "art": "decorations/hay_bale.png", "scale": Vector2(1.103, 1.103), "base": 55.0},
	&"sign": {"title": "Sign", "art": "decorations/wooden_sign.png", "scale": Vector2(0.997, 0.997), "base": 28.0},
	&"rock": {"title": "Rock", "art": "decorations/rock.png", "scale": Vector2(1.05, 1.05), "base": 48.0},
	&"heart_balloons": {"title": "Balloon bunch", "art": "decorations/heart_balloons.png", "scale": Vector2(0.5, 0.5), "base": 36.0},
	&"painted_eggs": {"title": "Egg nest", "art": "decorations/painted_eggs.png", "scale": Vector2(0.5, 0.5), "base": 50.0},
	&"campfire": {"title": "Campfire", "art": "decorations/campfire.png", "scale": Vector2(0.5, 0.5), "base": 52.0},
	&"jack_o_lantern": {"title": "Lantern", "art": "decorations/jack_o_lantern.png", "scale": Vector2(0.5, 0.5), "base": 46.0},
	&"lit_tree": {"title": "Lit tree", "art": "decorations/lit_tree.png", "scale": Vector2(0.5, 0.5), "base": 44.0},
	&"lamp_post": {"title": "Lamp post", "art": "decorations/lamp_post.png", "scale": Vector2(0.5, 0.5), "base": 34.0},
	&"fountain": {"title": "Fountain", "art": "decorations/fountain.png", "scale": Vector2(0.5, 0.5), "base": 54.0},
	&"windmill": {"title": "Windmill", "art": "buildings/windmill.png", "scale": Vector2(0.5, 0.5), "base": 58.0},
	&"topiary": {"title": "Fancy bush", "art": "decorations/topiary.png", "scale": Vector2(0.5, 0.5), "base": 42.0},
	&"golden_shambo": {"title": "Gold Shambo", "art": "decorations/golden_shambo.png", "scale": Vector2(0.5, 0.5), "base": 50.0},
	&"trophy_bronze": {"title": "Bronze trophy", "art": "decorations/trophy_bronze.png", "scale": Vector2(0.68, 0.68), "base": 44.0},
	&"trophy_silver": {"title": "Silver trophy", "art": "decorations/trophy_silver.png", "scale": Vector2(0.68, 0.68), "base": 44.0},
	&"trophy_gold": {"title": "Gold trophy", "art": "decorations/trophy_gold.png", "scale": Vector2(0.68, 0.68), "base": 44.0},
}

## What shines in the dark: the middle of the light, from the center of the
## footprint, and how far it reaches.
const LIGHTS: Dictionary[StringName, Array] = {
	&"lamp_post": [Vector2(44, -128), 420.0],
	&"campfire": [Vector2(0, -20), 380.0],
	&"jack_o_lantern": [Vector2(0, -14), 280.0],
	&"sentry_fence": [Vector2(0, -60), 560.0],
	&"kitchen": [Vector2(-44, -22), 180.0],
	&"greenhouse": [Vector2(0, -40), 460.0],
}
const LIGHT_COLOR := Color(1.0, 0.8, 0.42, 0.6)

## What the buildings with a job do.
const JOBS: Dictionary[StringName, String] = {
	&"well": "Crops you plant around it grow 25% faster.",
	&"scarecrow": "Harvests around it pay 20% extra gold.",
	&"windmill": "It grinds the flour, so your kitchens cook 25% faster.",
	&"wheelbarrow": "It carries bigger harvests: every fifth crop you pick brings one more.",
	&"silo": "It makes room for 50 more crops in your barn.",
}

## Buildings that do something when they are tapped.
const TAPPABLE: Array[StringName] = [&"grave", &"order_board", &"kitchen", &"greenhouse", &"sentry_fence"]

var id: StringName
var cells: Rect2i
var flipped: bool:
	set(value):
		flipped = value
		_place_light()
		queue_redraw()

var _bounce: Tween
var _light: Sprite2D


func _init(structure_id: StringName, covered: Rect2i, is_flipped: bool) -> void:
	id = structure_id
	cells = covered
	flipped = is_flipped
	position = FarmMap.center_of(cells)
	material = FarmSky.caps()


static func title(structure_id: StringName) -> String:
	return CATALOG[structure_id]["title"]


static func texture(structure_id: StringName) -> Texture2D:
	return Sprites.texture(CATALOG[structure_id]["art"])


static func span(structure_id: StringName) -> Vector2i:
	return CATALOG[structure_id].get("span", Vector2i.ONE)


## A negative width mirrors the sprite in place.
static func sprite_rect(structure_id: StringName, is_flipped: bool) -> Rect2:
	var size: Vector2 = texture(structure_id).get_size() * CATALOG[structure_id]["scale"]
	var corner := Vector2(-size.x / 2.0, CATALOG[structure_id]["base"] - size.y)
	return Rect2(corner, size * Vector2(-1 if is_flipped else 1, 1))


## Lights up what shines, from 0 by day to 1 at night.
func glow(darkness: float) -> void:
	if not LIGHTS.has(id):
		return
	if _light == null:
		_light = Sprite2D.new()
		_light.texture = Plot.puff()
		_place_light()
		_light.scale = Vector2.ONE * LIGHTS[id][1] / _light.texture.get_width()
		var added := CanvasItemMaterial.new()
		added.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_light.material = added
		add_child(_light)
	_light.modulate = Color(LIGHT_COLOR, LIGHT_COLOR.a * darkness)
	_light.visible = darkness > 0.0


func _place_light() -> void:
	if _light:
		_light.position = LIGHTS[id][0] * Vector2(-1 if flipped else 1, 1)


## A squash, as an answer to a tap.
func wobble() -> void:
	if _bounce:
		_bounce.kill()
	scale = Vector2(1.08, 0.88)
	_bounce = create_tween()
	_bounce.tween_property(self, "scale", Vector2.ONE, 0.45) \
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## Shows a picture over the building for a moment.
func _pop(texture_shown: Texture2D) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = texture_shown
	sprite.scale = Vector2.ONE * 2.6 * Sprites.SHARP
	sprite.position.y = -40.0
	sprite.z_index = 1
	add_child(sprite)
	var tween := sprite.create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.5).set_delay(0.3)
	tween.tween_callback(sprite.queue_free)


func _draw() -> void:
	draw_texture_rect(texture(id), sprite_rect(id, flipped), false)
