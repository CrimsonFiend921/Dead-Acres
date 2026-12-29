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
## The first of each kind is free and shows the farmer's pictures unchanged.
## `gold` or `brains` is the price. Hats have a picture, the rest a color.
const CLOTHES: Dictionary[StringName, Dictionary] = {
	&"hat_farm": {"kind": &"hat", "title": "Farm cap", "picture": preload("res://assets/standins/hats/farm_cap.png")},
	&"hat_straw": {"kind": &"hat", "title": "Straw hat", "gold": 80, "art": preload("res://assets/standins/hats/straw.png")},
	&"hat_cap": {"kind": &"hat", "title": "Red cap", "gold": 80, "art": preload("res://assets/standins/hats/cap.svg")},
	&"hat_party": {"kind": &"hat", "title": "Party hat", "gold": 200, "art": preload("res://assets/standins/hats/party.svg")},
	&"hat_pumpkin": {"kind": &"hat", "title": "Pumpkin", "gold": 400, "art": preload("res://assets/standins/hats/pumpkin.svg")},
	&"hat_top": {"kind": &"hat", "title": "Top hat", "gold": 800, "art": preload("res://assets/standins/hats/top_hat.svg")},
	&"hat_crown": {"kind": &"hat", "title": "Crown", "brains": 10, "art": preload("res://assets/standins/hats/crown.svg")},
	&"hat_chef": {"kind": &"hat", "title": "Chef hat", "gold": 150, "art": preload("res://assets/standins/hats/chef.svg")},
	&"hat_cowboy": {"kind": &"hat", "title": "Cowboy hat", "gold": 500, "art": preload("res://assets/standins/hats/cowboy.svg")},
	&"hat_flowers": {"kind": &"hat", "title": "Flower crown", "gold": 300, "art": preload("res://assets/standins/hats/flowers.svg")},
	&"hat_hearts": {"kind": &"hat", "title": "Heart band", "gold": 150, "art": preload("res://assets/standins/hats/hearts.svg")},
	&"hat_bunny": {"kind": &"hat", "title": "Bunny ears", "gold": 150, "art": preload("res://assets/standins/hats/bunny.svg")},
	&"hat_sunny": {"kind": &"hat", "title": "Sun hat", "gold": 150, "art": preload("res://assets/standins/hats/sunny.svg")},
	&"hat_witch": {"kind": &"hat", "title": "Witch hat", "gold": 150, "art": preload("res://assets/standins/hats/witch.svg")},
	&"hat_cozy": {"kind": &"hat", "title": "Cozy hat", "gold": 150, "art": preload("res://assets/standins/hats/cozy.svg")},
	&"shirt_farm": {"kind": &"shirt", "title": "Farm plaid", "color": Color("d8403a"), "pattern": "plaid", "second": Color("7c1f22")},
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

var _owned: Array[StringName] = []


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
	return not CLOTHES[id].has("gold") and not CLOTHES[id].has("brains")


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


## Hats the player owns that a zombie can wear too.
func hats() -> Array[StringName]:
	return _owned.filter(func(id: StringName) -> bool: return CLOTHES[id]["kind"] == &"hat")


func owns(id: StringName) -> bool:
	return is_free(id) or id in _owned


func is_worn(id: StringName) -> bool:
	return worn[CLOTHES[id]["kind"]] == id


func add(id: StringName) -> void:
	_owned.append(id)


func wear(id: StringName) -> void:
	worn[CLOTHES[id]["kind"]] = id
	changed.emit()


func to_save() -> Dictionary:
	return {"farmer": person, "clothes": _owned, "worn": worn}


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
	changed.emit()
