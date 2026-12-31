class_name Outfit
extends RefCounted
## Who the farmer is, what the farmer wears, and which clothes the player owns.
## Every kind starts with the clothes from the farmer's own pictures.

signal changed

const PEOPLE: Array[StringName] = [&"man", &"woman"]

## The order of the tabs in the Closet.
const KINDS: Dictionary[StringName, String] = {
	&"hat": "Hats", &"shirt": "Shirts", &"overalls": "Overalls", &"tool": "Tools",
}
## The first of each kind is free and shows the farmer's pictures unchanged. The
## ones that end in "none" take that kind off. Long johns cover the shirt.
## `gold` or `brains` is the price. Hats have a picture, the rest a color.
## `front` is the part of a hat in front of the head, `seat` the point in it that
## sits on top of the head, and `size` how large it is drawn,
## so that its opening is as wide as a person's head. A hat with a `crop` isn't for sale: the
## player wins it by planting that crop for the first time, and zombies changed by it wear it.
const CLOTHES: Dictionary[StringName, Dictionary] = {
	&"hat_farm": {"kind": &"hat", "title": "Farm cap", "picture": preload("res://assets/sprites/hats/farm_cap.png")},
	&"hat_none": {"kind": &"hat", "title": "No hat", "picture": preload("res://assets/sprites/hats/none.png")},
	&"hat_straw": {"kind": &"hat", "title": "Straw hat", "gold": 80, "art": preload("res://assets/sprites/hats/straw.png"),
		"front": preload("res://assets/sprites/hats/straw_front.png"), "seat": Vector2(228, 90), "size": 0.65},
	&"hat_cap": {"kind": &"hat", "title": "Red cap", "gold": 80, "art": preload("res://assets/sprites/hats/cap.png"),
		"front": preload("res://assets/sprites/hats/cap_front.png"), "seat": Vector2(154, 133), "size": 0.63},
	&"hat_party": {"kind": &"hat", "title": "Party hat", "gold": 200, "art": preload("res://assets/sprites/hats/party.png"),
		"front": preload("res://assets/sprites/hats/party_front.png"), "seat": Vector2(122, 282), "size": 0.53},
	&"hat_pumpkin": {"kind": &"hat", "title": "Pumpkin", "gold": 400, "art": preload("res://assets/sprites/hats/pumpkin.png"),
		"front": preload("res://assets/sprites/hats/pumpkin_front.png"), "seat": Vector2(194, 202), "size": 0.88},
	&"hat_top": {"kind": &"hat", "title": "Top hat", "gold": 800, "art": preload("res://assets/sprites/hats/top_hat.png"),
		"front": preload("res://assets/sprites/hats/top_hat_front.png"), "seat": Vector2(184, 159), "size": 0.77},
	&"hat_crown": {"kind": &"hat", "title": "Crown", "brains": 10, "art": preload("res://assets/sprites/hats/crown.png"),
		"front": preload("res://assets/sprites/hats/crown_front.png"), "seat": Vector2(196, 164), "size": 0.55},
	&"hat_chef": {"kind": &"hat", "title": "Chef hat", "gold": 150, "art": preload("res://assets/sprites/hats/chef.png"),
		"front": preload("res://assets/sprites/hats/chef_front.png"), "seat": Vector2(213, 184), "size": 0.67},
	&"hat_cowboy": {"kind": &"hat", "title": "Cowboy hat", "gold": 500, "art": preload("res://assets/sprites/hats/cowboy.png"),
		"front": preload("res://assets/sprites/hats/cowboy_front.png"), "seat": Vector2(227, 93), "size": 0.72},
	&"hat_flowers": {"kind": &"hat", "title": "Flower crown", "gold": 300, "art": preload("res://assets/sprites/hats/flowers.png"),
		"front": preload("res://assets/sprites/hats/flowers_front.png"), "seat": Vector2(188, 37), "size": 0.56},
	&"hat_hearts": {"kind": &"hat", "title": "Heart band", "gold": 150, "art": preload("res://assets/sprites/hats/hearts.png"),
		"front": preload("res://assets/sprites/hats/hearts_front.png"), "seat": Vector2(158, 189), "size": 0.73},
	&"hat_bunny": {"kind": &"hat", "title": "Bunny ears", "gold": 150, "art": preload("res://assets/sprites/hats/bunny.png"),
		"front": preload("res://assets/sprites/hats/bunny_front.png"), "seat": Vector2(141, 225), "size": 0.73},
	&"hat_sunny": {"kind": &"hat", "title": "Sun hat", "gold": 150, "art": preload("res://assets/sprites/hats/sunny.png"),
		"front": preload("res://assets/sprites/hats/sunny_front.png"), "seat": Vector2(202, 78), "size": 0.75},
	&"hat_witch": {"kind": &"hat", "title": "Witch hat", "gold": 150, "art": preload("res://assets/sprites/hats/witch.png"),
		"front": preload("res://assets/sprites/hats/witch_front.png"), "seat": Vector2(213, 136), "size": 0.83},
	&"hat_cozy": {"kind": &"hat", "title": "Cozy hat", "gold": 150, "art": preload("res://assets/sprites/hats/cozy.png"),
		"front": preload("res://assets/sprites/hats/cozy_front.png"), "seat": Vector2(135, 144), "size": 0.64},
	&"crop_carrot": {"kind": &"hat", "title": "Carrot hat", "crop": &"carrot", "art": preload("res://assets/sprites/hats/crop_carrot.png"),
		"front": preload("res://assets/sprites/hats/crop_carrot_front.png"), "seat": Vector2(198, 235), "size": 0.84},
	&"crop_sunflower": {"kind": &"hat", "title": "Sunflower hat", "crop": &"sunflower", "art": preload("res://assets/sprites/hats/crop_sunflower.png"),
		"front": preload("res://assets/sprites/hats/crop_sunflower_front.png"), "seat": Vector2(203, 154), "size": 0.79},
	&"crop_corn": {"kind": &"hat", "title": "Corn hat", "crop": &"corn", "art": preload("res://assets/sprites/hats/crop_corn.png"),
		"front": preload("res://assets/sprites/hats/crop_corn_front.png"), "seat": Vector2(185, 207), "size": 0.95},
	&"crop_tomato": {"kind": &"hat", "title": "Tomato hat", "crop": &"tomato", "art": preload("res://assets/sprites/hats/crop_tomato.png"),
		"front": preload("res://assets/sprites/hats/crop_tomato_front.png"), "seat": Vector2(151, 147), "size": 0.64},
	&"crop_potato": {"kind": &"hat", "title": "Potato hat", "crop": &"potato", "art": preload("res://assets/sprites/hats/crop_potato.png"),
		"front": preload("res://assets/sprites/hats/crop_potato_front.png"), "seat": Vector2(155, 151), "size": 0.65},
	&"crop_pumpkin": {"kind": &"hat", "title": "Pumpkin hat", "crop": &"pumpkin", "art": preload("res://assets/sprites/hats/crop_pumpkin.png"),
		"front": preload("res://assets/sprites/hats/crop_pumpkin_front.png"), "seat": Vector2(155, 136), "size": 0.62},
	&"crop_strawberry": {"kind": &"hat", "title": "Strawberry hat", "crop": &"strawberry", "art": preload("res://assets/sprites/hats/crop_strawberry.png"),
		"front": preload("res://assets/sprites/hats/crop_strawberry_front.png"), "seat": Vector2(178, 205), "size": 0.67},
	&"crop_melon": {"kind": &"hat", "title": "Melon hat", "crop": &"melon", "art": preload("res://assets/sprites/hats/crop_melon.png"),
		"front": preload("res://assets/sprites/hats/crop_melon_front.png"), "seat": Vector2(157, 130), "size": 0.61},
	&"crop_grapes": {"kind": &"hat", "title": "Grape hat", "crop": &"grapes", "art": preload("res://assets/sprites/hats/crop_grapes.png"),
		"front": preload("res://assets/sprites/hats/crop_grapes_front.png"), "seat": Vector2(150, 154), "size": 0.72},
	&"crop_frost_cabbage": {"kind": &"hat", "title": "Cabbage hat", "crop": &"frost_cabbage", "art": preload("res://assets/sprites/hats/crop_frost_cabbage.png"),
		"front": preload("res://assets/sprites/hats/crop_frost_cabbage_front.png"), "seat": Vector2(173, 151), "size": 0.69},
	&"crop_chili": {"kind": &"hat", "title": "Chili hat", "crop": &"chili", "art": preload("res://assets/sprites/hats/crop_chili.png"),
		"front": preload("res://assets/sprites/hats/crop_chili_front.png"), "seat": Vector2(172, 175), "size": 0.65},
	&"crop_eggplant": {"kind": &"hat", "title": "Eggplant hat", "crop": &"eggplant", "art": preload("res://assets/sprites/hats/crop_eggplant.png"),
		"front": preload("res://assets/sprites/hats/crop_eggplant_front.png"), "seat": Vector2(166, 228), "size": 0.69},
	&"crop_garlic": {"kind": &"hat", "title": "Garlic hat", "crop": &"garlic", "art": preload("res://assets/sprites/hats/crop_garlic.png"),
		"front": preload("res://assets/sprites/hats/crop_garlic_front.png"), "seat": Vector2(169, 215), "size": 0.67},
	&"crop_beet": {"kind": &"hat", "title": "Beet hat", "crop": &"beet", "art": preload("res://assets/sprites/hats/crop_beet.png"),
		"front": preload("res://assets/sprites/hats/crop_beet_front.png"), "seat": Vector2(188, 277), "size": 0.76},
	&"crop_ghost_pepper": {"kind": &"hat", "title": "Ghost pepper hat", "crop": &"ghost_pepper", "art": preload("res://assets/sprites/hats/crop_ghost_pepper.png"),
		"front": preload("res://assets/sprites/hats/crop_ghost_pepper_front.png"), "seat": Vector2(219, 214), "size": 0.73},
	&"crop_brain_berry": {"kind": &"hat", "title": "Brain berry hat", "crop": &"brain_berry", "art": preload("res://assets/sprites/hats/crop_brain_berry.png"),
		"front": preload("res://assets/sprites/hats/crop_brain_berry_front.png"), "seat": Vector2(183, 199), "size": 0.73},
	&"crop_artichoke": {"kind": &"hat", "title": "Artichoke hat", "crop": &"artichoke", "art": preload("res://assets/sprites/hats/crop_artichoke.png"),
		"front": preload("res://assets/sprites/hats/crop_artichoke_front.png"), "seat": Vector2(173, 151), "size": 0.69},
	&"crop_pineapple": {"kind": &"hat", "title": "Pineapple hat", "crop": &"pineapple", "art": preload("res://assets/sprites/hats/crop_pineapple.png"),
		"front": preload("res://assets/sprites/hats/crop_pineapple_front.png"), "seat": Vector2(178, 205), "size": 0.67},
	&"crop_dragon_fruit": {"kind": &"hat", "title": "Dragon fruit hat", "crop": &"dragon_fruit", "art": preload("res://assets/sprites/hats/crop_dragon_fruit.png"),
		"front": preload("res://assets/sprites/hats/crop_dragon_fruit_front.png"), "seat": Vector2(166, 228), "size": 0.69},
	&"shirt_farm": {"kind": &"shirt", "title": "Farm plaid", "color": Color("d8403a"), "pattern": "plaid", "second": Color("7c1f22")},
	&"shirt_none": {"kind": &"shirt", "title": "Undershirt", "color": Color("efe4cc")},
	&"shirt_cream": {"kind": &"shirt", "title": "Cream", "gold": 60, "color": Color("d8c39a")},
	&"shirt_red": {"kind": &"shirt", "title": "Red", "gold": 60, "color": Color("dc4a3c")},
	&"shirt_green": {"kind": &"shirt", "title": "Lime", "gold": 60, "color": Color("a6d63c")},
	&"shirt_blue": {"kind": &"shirt", "title": "Sky", "gold": 120, "color": Color("6cc8f0")},
	&"shirt_pink": {"kind": &"shirt", "title": "Pink", "gold": 120, "color": Color("ff8fc4")},
	&"shirt_black": {"kind": &"shirt", "title": "Midnight", "gold": 250, "color": Color("4b4660")},
	&"shirt_stripes": {"kind": &"shirt", "title": "Stripes", "gold": 300, "color": Color("f4ecd8"), "pattern": "stripes", "second": Color("d8483c")},
	&"shirt_plaid": {"kind": &"shirt", "title": "Plaid", "gold": 400, "color": Color("6fbf62"), "pattern": "plaid", "second": Color("2c5a3a")},
	&"shirt_dots": {"kind": &"shirt", "title": "Dots", "gold": 400, "color": Color("5ac0a8"), "pattern": "dots", "second": Color("fff6d8")},
	&"overalls_denim": {"kind": &"overalls", "title": "Denim", "color": Color("5d86a8")},
	&"overalls_none": {"kind": &"overalls", "title": "Long johns", "picture": preload("res://assets/sprites/hats/long_johns.png")},
	&"overalls_brown": {"kind": &"overalls", "title": "Mud", "gold": 100, "color": Color("a5713f")},
	&"overalls_green": {"kind": &"overalls", "title": "Forest", "gold": 100, "color": Color("4f9a55")},
	&"overalls_red": {"kind": &"overalls", "title": "Barn red", "gold": 200, "color": Color("c9463a")},
	&"overalls_purple": {"kind": &"overalls", "title": "Grape", "gold": 200, "color": Color("9a55cc")},
	&"overalls_gold": {"kind": &"overalls", "title": "Golden", "brains": 6, "color": Color("ffcb3d")},
	&"overalls_stripes": {"kind": &"overalls", "title": "Railroad", "gold": 300, "color": Color("dfe6ee"), "pattern": "stripes", "second": Color("4a6fa0")},
	&"overalls_dots": {"kind": &"overalls", "title": "Ladybug", "gold": 400, "color": Color("e5483c"), "pattern": "dots", "second": Color("3a2a30")},
	&"overalls_rainbow": {"kind": &"overalls", "title": "Rainbow", "brains": 8, "color": Color.WHITE, "pattern": "rainbow", "second": Color.WHITE},
	&"tool_iron": {"kind": &"tool", "title": "Iron", "color": Color("9aa0a8")},
	&"tool_copper": {"kind": &"tool", "title": "Copper", "gold": 100, "color": Color("e08a52")},
	&"tool_mint": {"kind": &"tool", "title": "Mint", "gold": 200, "color": Color("7fe8c0")},
	&"tool_ruby": {"kind": &"tool", "title": "Ruby", "gold": 400, "color": Color("ff5a78")},
	&"tool_gold": {"kind": &"tool", "title": "Gold", "gold": 1000, "color": Color("ffcf3a")},
	&"tool_brain": {"kind": &"tool", "title": "Brainy", "brains": 5, "color": Color("ff9fc0")},
	&"tool_ice": {"kind": &"tool", "title": "Ice", "gold": 600, "color": Color("a8e4ff")},
	&"tool_slime": {"kind": &"tool", "title": "Slime", "gold": 600, "color": Color("a8e83c")},
	&"tool_rainbow": {"kind": &"tool", "title": "Rainbow", "brains": 8, "color": Color.WHITE, "pattern": "rainbow", "second": Color.WHITE},
}

const PATTERNS: Array[String] = ["stripes", "plaid", "dots", "rainbow"]

## One of PEOPLE, or empty until the player has chosen.
var person: StringName = &""
## What is worn, for each kind.
var worn: Dictionary[StringName, StringName] = {}
## One of Costumes.ALL over all of that, or empty.
var costume: StringName = &""

var _owned: Array[StringName] = []
var _costumes: Array[StringName] = []


func _init() -> void:
	for kind in KINDS:
		worn[kind] = of_kind(kind)[0]


## Everyone starts as the first one until the player has chosen.
func person_shown() -> StringName:
	return PEOPLE[0] if person.is_empty() else person


func be(someone: StringName) -> void:
	person = someone
	changed.emit()


static func of_kind(kind: StringName) -> Array[StringName]:
	return CLOTHES.keys().filter(func(id: StringName) -> bool: return CLOTHES[id]["kind"] == kind)


static func is_free(id: StringName) -> bool:
	return ["gold", "brains", "crop"].all(func(way: String) -> bool: return not CLOTHES[id].has(way))


## The hat that planting this crop wins.
static func crop_hat(crop: StringName) -> StringName:
	return StringName("crop_" + crop)


## Paints a pattern on grey clothes, or null for plain ones. `cell` is the size
## of one repeat, in pixels of the picture.
static func fabric(id: StringName, cell: float) -> ShaderMaterial:
	var about := CLOTHES[id]
	if not about.has("pattern"):
		return null
	var painted := ShaderMaterial.new()
	painted.shader = preload("res://assets/shaders/fabric.gdshader")
	painted.set_shader_parameter("pattern", PATTERNS.find(about["pattern"]))
	painted.set_shader_parameter("second", about["second"])
	painted.set_shader_parameter("cell", cell)
	return painted


## Hats the player owns that a zombie can wear too. Those of the crops are for farmers.
func hats() -> Array[StringName]:
	return _owned.filter(func(id: StringName) -> bool: return CLOTHES[id]["kind"] == &"hat" and not CLOTHES[id].has("crop"))


func owns(id: StringName) -> bool:
	if id == Costumes.NONE or Costumes.ALL.has(id):
		return id == Costumes.NONE or id in _costumes
	return is_free(id) or id in _owned


func is_worn(id: StringName) -> bool:
	if not CLOTHES.has(id):
		return costume == (&"" if id == Costumes.NONE else id)
	return costume.is_empty() and worn[CLOTHES[id]["kind"]] == id


func add(id: StringName) -> void:
	(_costumes if Costumes.ALL.has(id) else _owned).append(id)


## Clothes take the costume off.
func wear(id: StringName) -> void:
	_put_on(id)
	changed.emit()


func _put_on(id: StringName) -> void:
	costume = id if Costumes.ALL.has(id) else &""
	if CLOTHES.has(id):
		worn[CLOTHES[id]["kind"]] = id


## A copy with one more thing on, to look at.
func with(id: StringName) -> Outfit:
	var copy := Outfit.new()
	copy.person = person
	copy.worn = worn.duplicate()
	copy._put_on(id)
	return copy


func to_save() -> Dictionary:
	return {"farmer": person, "clothes": _owned, "worn": worn, "costumes": _costumes, "costume": costume}


func restore(data: Dictionary) -> void:
	person = data.get("farmer", "")
	if person not in PEOPLE:
		person = &""
	for id: String in data.get("clothes", []):
		if CLOTHES.has(id):
			_owned.append(StringName(id))
	for id: String in data.get("worn", {}).values():
		if CLOTHES.has(id) and owns(StringName(id)):
			worn[CLOTHES[id]["kind"]] = StringName(id)
	for id: String in data.get("costumes", []):
		if Costumes.ALL.has(StringName(id)):
			_costumes.append(StringName(id))
	var last := StringName(data.get("costume", ""))
	costume = last if last in _costumes and Costumes.is_drawn(last) else &""
	changed.emit()
