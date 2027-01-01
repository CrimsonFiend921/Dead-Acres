class_name DecorSets
extends RefCounted
## Decorations that belong together. A whole set opens at one level, see Unlocks, and its
## pieces are bought one by one, see Prices. The last piece is the largest.
## A set stays out of the whole game until the picture of every piece is in
## assets/sprites/decorations/sets/, and its snow in assets/sprites/snow/.

const TAB := "Sets"
const ALL: Dictionary[StringName, Dictionary] = {
	&"set_harvest": {"title": "Harvest Corner", "pieces": [&"milk_cans", &"turnip_pile", &"corn_bundle", &"pie_stand", &"weather_vane", &"old_tractor"]},
	&"set_graveyard": {"title": "Graveyard Garden", "pieces": [&"skull_candles", &"old_tombstone", &"raven_perch", &"bone_bench", &"coffin_flowers", &"tiny_crypt"]},
	&"set_picnic": {"title": "Backyard Picnic", "pieces": [&"lawn_chair", &"cool_box", &"sun_umbrella", &"smoky_grill", &"picnic_table", &"slime_pool"]},
	&"set_witch": {"title": "Witch's Nook", "pieces": [&"toadstools", &"broom_rack", &"potion_shelf", &"crystal_ball", &"big_cauldron", &"crooked_hut"]},
	&"set_carnival": {"title": "Creaky Carnival", "pieces": [&"popcorn_cart", &"duck_game", &"strong_bell", &"jack_in_a_box", &"ticket_booth", &"ferris_wheel"]},
	&"set_royal": {"title": "Royal Crypt", "pieces": [&"royal_banner", &"golden_urn", &"knights_armor", &"jewel_chest", &"bone_throne", &"kings_tomb"]},
}

## Which set a piece is from.
static var _sets: Dictionary[StringName, StringName] = {}
static var _ready: Dictionary[StringName, bool] = {}


## The set this piece belongs to, or empty.
static func set_of(piece: StringName) -> StringName:
	if _sets.is_empty():
		for id in ALL:
			for other: StringName in ALL[id]["pieces"]:
				_sets[other] = id
	return _sets.get(piece, &"")


## Whether a set, or the set of a piece, has all its pictures. Everything else always does.
static func is_ready(id: StringName) -> bool:
	var found := id if ALL.has(id) else set_of(id)
	if found.is_empty():
		return true
	if not _ready.has(found):
		_ready[found] = ALL[found]["pieces"].all(func(piece: StringName) -> bool:
			return ResourceLoader.exists(Sprites.ROOT + Structure.CATALOG[piece]["art"]))
	return _ready[found]


static func title(id: StringName) -> String:
	return ALL[id]["title"]


## Its largest piece stands for the whole set.
static func picture(id: StringName) -> Texture2D:
	return Structure.texture(ALL[id]["pieces"][-1])


static func cheapest(id: StringName) -> int:
	return ALL[id]["pieces"].map(Prices.in_store).min()


## The pieces of every set that is in the game, in the order of their levels.
static func pieces() -> Array:
	var all := []
	for id in ALL:
		if is_ready(id):
			all.append_array(ALL[id]["pieces"])
	return all
