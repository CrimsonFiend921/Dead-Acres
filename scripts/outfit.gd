class_name Outfit
extends RefCounted
## What the farmer wears, and which clothes the player owns. Every kind starts
## with the clothes from the farmer's own pictures.

signal changed

## The order of the tabs in the Closet.
const KINDS: Dictionary[StringName, String] = {
	&"hat": "Hats", &"shirt": "Shirts", &"overalls": "Overalls", &"tool": "Tools",
}
## The first of each kind is free and shows the farmer's pictures unchanged.
## `gold` or `brains` is the price. Hats have a picture, the rest a color.
const CLOTHES: Dictionary[StringName, Dictionary] = {
	&"hat_straw": {"kind": &"hat", "title": "Straw hat"},
	&"hat_cap": {"kind": &"hat", "title": "Red cap", "gold": 80, "art": preload("res://assets/standins/hats/cap.svg")},
	&"hat_party": {"kind": &"hat", "title": "Party hat", "gold": 200, "art": preload("res://assets/standins/hats/party.svg")},
	&"hat_pumpkin": {"kind": &"hat", "title": "Pumpkin", "gold": 400, "art": preload("res://assets/standins/hats/pumpkin.svg")},
	&"hat_top": {"kind": &"hat", "title": "Top hat", "gold": 800, "art": preload("res://assets/standins/hats/top_hat.svg")},
	&"hat_crown": {"kind": &"hat", "title": "Crown", "brains": 10, "art": preload("res://assets/standins/hats/crown.svg")},
	&"shirt_cream": {"kind": &"shirt", "title": "Cream", "color": Color("d8c39a")},
	&"shirt_red": {"kind": &"shirt", "title": "Red", "gold": 60, "color": Color("dc4a3c")},
	&"shirt_green": {"kind": &"shirt", "title": "Lime", "gold": 60, "color": Color("a6d63c")},
	&"shirt_blue": {"kind": &"shirt", "title": "Sky", "gold": 120, "color": Color("6cc8f0")},
	&"shirt_pink": {"kind": &"shirt", "title": "Pink", "gold": 120, "color": Color("ff8fc4")},
	&"shirt_black": {"kind": &"shirt", "title": "Midnight", "gold": 250, "color": Color("4b4660")},
	&"overalls_denim": {"kind": &"overalls", "title": "Denim", "color": Color("5d86a8")},
	&"overalls_brown": {"kind": &"overalls", "title": "Mud", "gold": 100, "color": Color("a5713f")},
	&"overalls_green": {"kind": &"overalls", "title": "Forest", "gold": 100, "color": Color("4f9a55")},
	&"overalls_red": {"kind": &"overalls", "title": "Barn red", "gold": 200, "color": Color("c9463a")},
	&"overalls_purple": {"kind": &"overalls", "title": "Grape", "gold": 200, "color": Color("9a55cc")},
	&"overalls_gold": {"kind": &"overalls", "title": "Golden", "brains": 6, "color": Color("ffcb3d")},
	&"tool_iron": {"kind": &"tool", "title": "Iron", "color": Color("9aa0a8")},
	&"tool_copper": {"kind": &"tool", "title": "Copper", "gold": 100, "color": Color("e08a52")},
	&"tool_mint": {"kind": &"tool", "title": "Mint", "gold": 200, "color": Color("7fe8c0")},
	&"tool_ruby": {"kind": &"tool", "title": "Ruby", "gold": 400, "color": Color("ff5a78")},
	&"tool_gold": {"kind": &"tool", "title": "Gold", "gold": 1000, "color": Color("ffcf3a")},
	&"tool_brain": {"kind": &"tool", "title": "Brainy", "brains": 5, "color": Color("ff9fc0")},
}

## What is worn, for each kind.
var worn: Dictionary[StringName, StringName] = {}

var _owned: Array[StringName] = []


func _init() -> void:
	for kind in KINDS:
		worn[kind] = of_kind(kind)[0]


static func of_kind(kind: StringName) -> Array[StringName]:
	return CLOTHES.keys().filter(func(id: StringName) -> bool: return CLOTHES[id]["kind"] == kind)


static func is_free(id: StringName) -> bool:
	return not CLOTHES[id].has("gold") and not CLOTHES[id].has("brains")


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
	return {"clothes": _owned, "worn": worn}


func restore(data: Dictionary) -> void:
	for id: String in data.get("clothes", []):
		if CLOTHES.has(id):
			_owned.append(StringName(id))
	for id: String in data.get("worn", {}).values():
		if CLOTHES.has(id) and owns(StringName(id)):
			worn[CLOTHES[id]["kind"]] = StringName(id)
	changed.emit()
