class_name Structure
extends Node2D
## A building, fence, plant or decoration the player placed. The node's position
## is the center of its footprint.

## `scale` enlarges the sprite and `base` is where its bottom sits, below the
## center of the footprint. The middle of the picture is the middle of the footprint, and the
## walls run along the grid, two across for one down. The fences are stretched to follow the grid, so
## that pieces on neighboring cells line up.
const CATALOG: Dictionary[StringName, Dictionary] = {
	&"farmhouse": {"title": "House", "art": "buildings/farmhouse.png", "span": Vector2i(2, 2), "scale": Vector2(0.7894, 0.7894), "base": 107.0},
	&"silo": {"title": "Silo", "art": "buildings/silo.png", "scale": Vector2(0.7298, 0.7298), "base": 58.0},
	&"well": {"title": "Well", "art": "buildings/well.png", "scale": Vector2(0.6248, 0.6248), "base": 55.0},
	&"shop": {"title": "Shop", "art": "buildings/shop.png", "scale": Vector2(0.5, 0.5), "base": 60.0},
	&"kitchen": {"title": "Kitchen", "art": "buildings/kitchen.png", "scale": Vector2(0.5, 0.5), "base": 62.0},
	&"greenhouse": {"title": "Greenhouse", "art": "buildings/greenhouse.png", "span": Vector2i(2, 2), "scale": Vector2(0.6141, 0.6141), "base": 131.0},
	&"grave": {"title": "Grave", "art": "terrain/grave_plot_fresh.png", "scale": Vector2(0.4596, 0.4596), "base": 78.0},
	&"dog_house": {"title": "Dog house", "art": "buildings/dog_house.png", "scale": Vector2(0.472, 0.472), "base": 53.0,
		"looks": [[0.44, 62.0], [0.543, 72.0]]},
	&"cat_house": {"title": "Cat house", "art": "buildings/cat_house.png", "scale": Vector2(0.48, 0.48), "base": 53.0,
		"looks": [[0.404, 57.0], [0.526, 73.0]]},
	&"order_board": {"title": "Order board", "art": "buildings/order_board.png", "scale": Vector2(0.5263, 0.5263), "base": 65.0},
	&"sentry_fence": {"title": "Sentry fence", "art": "buildings/sentry_fence.png", "span": Vector2i(2, 2), "scale": Vector2(0.7076, 0.7076), "base": 140.0},
	&"zombie_hotel": {"title": "Zombie hotel", "art": "buildings/zombie_hotel.png", "span": Vector2i(3, 3), "scale": Vector2(0.8829, 0.8829), "base": 149.0},
	&"wheelbarrow": {"title": "Wheelbarrow", "art": "buildings/wheelbarrow.png", "scale": Vector2(0.62, 0.62), "base": 46.0},
	&"fence": {"title": "Fence", "art": "decorations/fence_straight.png", "scale": Vector2(0.966, 1.155), "base": 47.0},
	&"corner": {"title": "Front corner", "art": "decorations/fence_corner.png", "scale": Vector2(0.788, 0.856), "base": 7.0},
	&"corner_back": {"title": "Back corner", "art": "decorations/fence_corner_back.png", "scale": Vector2(0.4, 0.4), "base": 36.0},
	&"corner_side": {"title": "Side corner", "art": "decorations/fence_corner_side.png", "scale": Vector2(0.4, 0.4), "base": 36.0},
	&"gate": {"title": "Gate", "art": "decorations/fence_gate_side.png", "scale": Vector2(0.43, 0.43), "base": 26.0},
	&"flowers": {"title": "Flowers", "art": "decorations/flower_patches.png", "scale": Vector2(0.6300, 0.6300), "base": 76.8},
	&"bush": {"title": "Bush", "art": "decorations/bush.png", "scale": Vector2(0.5515, 0.5515), "base": 48.0},
	&"oak_tree": {"title": "Oak tree", "art": "decorations/oak_tree.png", "scale": Vector2(0.6825, 0.6825), "base": 42.0},
	&"dead_tree": {"title": "Dead tree", "art": "decorations/dead_spooky_tree.png", "scale": Vector2(0.6670, 0.6670), "base": 50.0},
	&"scarecrow": {"title": "Scarecrow", "art": "buildings/scarecrow.png", "scale": Vector2(0.6283, 0.6283), "base": 30.0},
	&"hay_bale": {"title": "Hay bale", "art": "decorations/hay_bale.png", "scale": Vector2(0.5515, 0.5515), "base": 55.0},
	&"sign": {"title": "Sign", "art": "decorations/wooden_sign.png", "scale": Vector2(0.997, 0.997), "base": 28.0},
	&"rock": {"title": "Rock", "art": "decorations/rock.png", "scale": Vector2(0.5250, 0.5250), "base": 48.0},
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
	&"trophy_bronze": {"title": "Bronze trophy", "art": "decorations/trophy_bronze.png", "scale": Vector2(0.5, 0.5), "base": 44.0},
	&"trophy_silver": {"title": "Silver trophy", "art": "decorations/trophy_silver.png", "scale": Vector2(0.5, 0.5), "base": 44.0},
	&"trophy_gold": {"title": "Gold trophy", "art": "decorations/trophy_gold.png", "scale": Vector2(0.5, 0.5), "base": 44.0},
	&"prize_pumpkin": {"title": "Prize pumpkin", "art": "decorations/prize_pumpkin.png", "scale": Vector2(0.5, 0.5), "base": 44.0},
	&"lucky_coin": {"title": "Lucky coin", "art": "decorations/lucky_coin.png", "scale": Vector2(0.52, 0.52), "base": 56.0},
	&"frog_pond": {"title": "Frog pond", "art": "decorations/frog_pond.png", "scale": Vector2(0.52, 0.52), "base": 52.0},
	&"moon_lamp": {"title": "Moon lamp", "art": "decorations/moon_lamp.png", "scale": Vector2(0.55, 0.55), "base": 40.0},
	&"victory_flag": {"title": "Victory flag", "art": "decorations/victory_flag.png", "scale": Vector2(0.55, 0.55), "base": 40.0},
	&"garden_gnome": {"title": "Garden gnome", "art": "decorations/garden_gnome.png", "scale": Vector2(0.3, 0.3), "base": 46.0},
	&"parcel_pile": {"title": "Parcel pile", "art": "decorations/parcel_pile.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	# The sets, see DecorSets. The sizes are a first guess until the pictures are in.
	&"milk_cans": {"title": "Milk cans", "art": "decorations/sets/milk_cans.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"turnip_pile": {"title": "Turnip pile", "art": "decorations/sets/turnip_pile.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"corn_bundle": {"title": "Corn bundle", "art": "decorations/sets/corn_bundle.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"pie_stand": {"title": "Pie stand", "art": "decorations/sets/pie_stand.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"weather_vane": {"title": "Weather vane", "art": "decorations/sets/weather_vane.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"old_tractor": {"title": "Old tractor", "art": "decorations/sets/old_tractor.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"skull_candles": {"title": "Skull candles", "art": "decorations/sets/skull_candles.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"old_tombstone": {"title": "Old tombstone", "art": "decorations/sets/old_tombstone.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"raven_perch": {"title": "Raven perch", "art": "decorations/sets/raven_perch.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"bone_bench": {"title": "Bone bench", "art": "decorations/sets/bone_bench.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"coffin_flowers": {"title": "Coffin flowers", "art": "decorations/sets/coffin_flowers.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"tiny_crypt": {"title": "Tiny crypt", "art": "decorations/sets/tiny_crypt.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"lawn_chair": {"title": "Lawn chair", "art": "decorations/sets/lawn_chair.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"cool_box": {"title": "Cool box", "art": "decorations/sets/cool_box.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"sun_umbrella": {"title": "Sun umbrella", "art": "decorations/sets/sun_umbrella.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"smoky_grill": {"title": "Smoky grill", "art": "decorations/sets/smoky_grill.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"picnic_table": {"title": "Picnic table", "art": "decorations/sets/picnic_table.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"slime_pool": {"title": "Slime pool", "art": "decorations/sets/slime_pool.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"toadstools": {"title": "Toadstools", "art": "decorations/sets/toadstools.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"broom_rack": {"title": "Broom rack", "art": "decorations/sets/broom_rack.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"potion_shelf": {"title": "Potion shelf", "art": "decorations/sets/potion_shelf.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"crystal_ball": {"title": "Crystal ball", "art": "decorations/sets/crystal_ball.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"big_cauldron": {"title": "Big cauldron", "art": "decorations/sets/big_cauldron.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"crooked_hut": {"title": "Crooked hut", "art": "decorations/sets/crooked_hut.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"popcorn_cart": {"title": "Popcorn cart", "art": "decorations/sets/popcorn_cart.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"duck_game": {"title": "Duck game", "art": "decorations/sets/duck_game.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"strong_bell": {"title": "Strong bell", "art": "decorations/sets/strong_bell.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"jack_in_a_box": {"title": "Jack in a box", "art": "decorations/sets/jack_in_a_box.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"ticket_booth": {"title": "Ticket booth", "art": "decorations/sets/ticket_booth.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"ferris_wheel": {"title": "Ferris wheel", "art": "decorations/sets/ferris_wheel.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"royal_banner": {"title": "Royal banner", "art": "decorations/sets/royal_banner.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"golden_urn": {"title": "Golden urn", "art": "decorations/sets/golden_urn.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"knights_armor": {"title": "Knight's armor", "art": "decorations/sets/knights_armor.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"jewel_chest": {"title": "Jewel chest", "art": "decorations/sets/jewel_chest.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"bone_throne": {"title": "Bone throne", "art": "decorations/sets/bone_throne.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
	&"kings_tomb": {"title": "King's tomb", "art": "decorations/sets/kings_tomb.png", "scale": Vector2(0.5, 0.5), "base": 48.0},
}

## Buildings are this much larger than in the CATALOG, to go with the farmer.
const BUILDINGS: Array[StringName] = [&"farmhouse", &"silo", &"well", &"shop", &"kitchen", &"greenhouse", &"grave", &"order_board",
	&"zombie_hotel", &"wheelbarrow", &"windmill"]
const BUILDING_SIZE := 1.14
## What shines in the dark: the middle of the light, from the center of the
## footprint, how far it reaches, and its color if it isn't LIGHT_COLOR.
const LIGHTS: Dictionary[StringName, Array] = {
	&"lamp_post": [Vector2(44, -128), 420.0],
	&"moon_lamp": [Vector2(44, -73), 420.0],
	&"campfire": [Vector2(0, -20), 380.0],
	&"jack_o_lantern": [Vector2(0, -14), 280.0],
	&"sentry_fence": [Vector2(0, -60), 560.0],
	&"kitchen": [Vector2(-44, -22), 180.0],
	&"shop": [Vector2(-108, -28), 300.0, Color(0.55, 1.0, 0.35, 0.6)],
	&"greenhouse": [Vector2(0, -60), 460.0],
	&"zombie_hotel": [Vector2(-60, -250), 760.0],
}
## The two halves of a gate between its posts, as parts of the picture's width.
const GATE_LEAVES := [0.17, 0.5, 0.83]
## How narrow an open half looks.
const GATE_SQUEEZE := 0.7
const GATE_SECONDS := 0.15

## The largest building: beds for more zombies, and the part of their time that the knocked out need there.
const HOTEL := &"zombie_hotel"
const HOTEL_ROOM := 10
const HOTEL_REST := 0.5

const LIGHT_COLOR := Color(1.0, 0.8, 0.42, 0.6)

## Won, never bought.
const WON: Array[StringName] = [&"trophy_bronze", &"trophy_silver", &"trophy_gold",
	&"prize_pumpkin", &"lucky_coin", &"frog_pond", &"moon_lamp", &"victory_flag", &"parcel_pile", &"garden_gnome"]

## What the buildings with a job do. The numbers are checked in tests/buying.gd.
const JOBS: Dictionary[StringName, String] = {
	&"well": "Crops you plant around it grow 25% faster.",
	&"scarecrow": "Harvests around it pay 20% extra gold.",
	&"windmill": "It grinds the flour, so your kitchens cook 25% faster.",
	&"wheelbarrow": "It carries bigger harvests: every fifth crop you pick brings one more.",
	&"zombie_hotel": "It has beds for 10 more zombies, and those who were knocked out get up in half the time.",
	&"silo": "It makes room for 50 more crops in your barn.",
}
## What the shop says about everything else that does something.
const USES: Dictionary[StringName, String] = {
	&"shop": "It sells seeds, buildings, decorations and land.",
	&"grave": "Bury a corpse in it, and a zombie for your army rises from it.",
	&"order_board": "Neighbors order crops here and pay half as much again as the barn does.",
	&"dog_house": "A dog moves in. It finds 3 treasures a day, and bites guards in invasions.",
	&"cat_house": "A cat moves in. It hisses at guards in invasions, so that they hit weaker.",
	&"kitchen": "It cooks crops into dishes that sell for about twice as much.",
	&"greenhouse": "It grows 5 crops of any season at once, all year long, in 30 minutes.",
	&"fence": "Nobody walks through it, so it keeps your zombies in or out.",
	&"corner": "It ties fences together. Nobody walks through it.",
	&"corner_back": "It ties fences together. Nobody walks through it.",
	&"corner_side": "It ties fences together. Nobody walks through it.",
	&"gate": "It opens for your farmer, your zombies and the dog.",
	&"sentry_fence": "Nosy neighbors run from it every 8 hours and drop gold. 2 raiders stay away. One is enough.",
}
const ONLY_PRETTY := "Only a decoration. It makes your farm look nice."
const ONLY_LIGHT := "Only a decoration. It shines at night."

## Buildings that do something when they are tapped.
const TAPPABLE: Array[StringName] = [&"shop", &"grave", &"order_board", &"kitchen", &"greenhouse", &"sentry_fence", &"dog_house", &"cat_house"]

var id: StringName
## How often it was upgraded, see Upgrades. For the house of a pet, see Pets.house_look().
var level := 0:
	set(value):
		level = clampi(value, 0, Upgrades.TOP if Upgrades.ALL.has(id) or Pets.HOUSES.has(id) else 0)
		queue_redraw()
## Only for gates.
var is_open := false:
	set(value):
		if is_open == value:
			return
		is_open = value
		if _swing:
			_swing.kill()
		_swing = create_tween()
		_swing.tween_method(func(part: float) -> void:
			_opened = part
			queue_redraw(), _opened, 1.0 if value else 0.0, GATE_SECONDS)
var cells: Rect2i
var flipped: bool:
	set(value):
		flipped = value
		_place_light()
		queue_redraw()

var _opened := 0.0
var _swing: Tween
var _bounce: Tween
var _light: Sprite2D


func _init(structure_id: StringName, covered: Rect2i, is_flipped: bool) -> void:
	id = structure_id
	cells = covered
	flipped = is_flipped
	position = FarmMap.center_of(cells)


## What it is good for, for the shop.
static func about(structure_id: StringName) -> String:
	if JOBS.has(structure_id):
		return JOBS[structure_id]
	if USES.has(structure_id):
		return USES[structure_id]
	var only := ONLY_LIGHT if LIGHTS.has(structure_id) else ONLY_PRETTY
	var of_set := DecorSets.set_of(structure_id)
	return only if of_set.is_empty() else "From the %s set. %s" % [DecorSets.title(of_set), only]


static func title(structure_id: StringName) -> String:
	return CATALOG[structure_id]["title"]


static func texture(structure_id: StringName, at_level := 0) -> Texture2D:
	var art: String = CATALOG[structure_id]["art"]
	return Sprites.texture(art if at_level == 0 else art.replace(".png", "_%d.png" % (at_level + 1)))


static func span(structure_id: StringName) -> Vector2i:
	return CATALOG[structure_id].get("span", Vector2i.ONE)


## What it does at its level, for a tap on it.
func job() -> String:
	return Upgrades.text(id, level) if level > 0 and Upgrades.ALL.has(id) else JOBS.get(id, "Tap the pencil under the Store to edit it.")


static func grown(structure_id: StringName) -> float:
	return BUILDING_SIZE if structure_id in BUILDINGS else 1.0


## A negative width mirrors the sprite in place. An upgraded building is as wide as
## the first one, however large its picture is, unless it has "looks" with a scale and a
## base of their own.
static func sprite_rect(structure_id: StringName, is_flipped: bool, at_level := 0) -> Rect2:
	var art := texture(structure_id, at_level).get_size()
	var size: Vector2 = art * (texture(structure_id).get_width() / art.x) * CATALOG[structure_id]["scale"] * grown(structure_id)
	var base: float = CATALOG[structure_id]["base"]
	if at_level > 0 and CATALOG[structure_id].has("looks"):
		var look: Array = CATALOG[structure_id]["looks"][at_level - 1]
		size = art * look[0]
		base = look[1]
	var corner := Vector2(-size.x / 2.0, base - size.y)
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
	var color: Color = LIGHTS[id][2] if LIGHTS[id].size() > 2 else LIGHT_COLOR
	_light.modulate = Color(color, color.a * darkness)
	_light.visible = darkness > 0.0


func _place_light() -> void:
	if _light:
		_light.position = LIGHTS[id][0] * grown(id) * Vector2(-1 if flipped else 1, 1)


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


## Whether someone is on the way through this gate.
func has_in_it(at: Vector2) -> bool:
	var away := at - position
	var way := Paths._to_points(away) / Paths.PARTS
	if flipped:
		way = Vector2(way.y, way.x)
	return absf(way.x) < 0.7 and absf(way.y) < 0.2


func _draw_gate() -> void:
	var art := texture(id)
	var size := art.get_size()
	var whole := sprite_rect(id, false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1 if flipped else 1, 1))
	var part := func(from: float, to: float, shown_from: float, shown_to: float) -> void:
		var shown := Rect2(whole.position + Vector2(whole.size.x * shown_from, 0), Vector2(whole.size.x * (shown_to - shown_from), whole.size.y))
		draw_texture_rect_region(art, shown, Rect2(size.x * from, 0, size.x * (to - from), size.y))
		SnowCover.lay_part(self, art, shown, size.x * from, size.x * to)
	var left: float = GATE_LEAVES[0]
	var middle: float = GATE_LEAVES[1]
	var right: float = GATE_LEAVES[2]
	var squeeze := (middle - left) * GATE_SQUEEZE * _opened
	part.call(middle, right, middle + squeeze, right)
	part.call(right, 1.0, right, 1.0)
	part.call(left, middle, left, middle - squeeze)
	part.call(0.0, left, 0.0, left)


func _draw() -> void:
	if _opened > 0.0:
		_draw_gate()
		return
	var art := texture(id, level)
	var rect := sprite_rect(id, flipped, level)
	draw_texture_rect(art, rect, false)
	SnowCover.lay(self, art, rect)
