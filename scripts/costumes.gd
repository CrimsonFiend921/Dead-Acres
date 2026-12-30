class_name Costumes
extends RefCounted
## Whole costumes for the farmer, from the hat to the boots. Each has its own pictures of
## the man and the woman, and one purchase covers both. They are only a look.

## Takes a costume off again.
const NONE := &"no_costume"
## `brains` is the price: these have to be saved up for. `paid` is the item in PaidItems
## for the ones that will cost real money. One without pictures isn't shown.
const ALL: Dictionary[StringName, Dictionary] = {
	&"zombie": {"title": "Zombie", "brains": 150},
	&"ghost": {"title": "Ghost", "brains": 200},
	&"demon": {"title": "Demon", "brains": 250},
	&"reaper": {"title": "Grim reaper", "brains": 300},
	&"gold": {"title": "Gold", "paid": &"golden_farmer"},
	&"vampire": {"title": "Vampire", "paid": &"vampire_farmer"},
}

## For the tests: as if everything were drawn. The plain farmer stands in.
static var all_drawn := false


static func is_drawn(id: StringName) -> bool:
	return all_drawn or Outfit.PEOPLE.all(func(person: StringName) -> bool: return _has_pictures(id, person))


static func _has_pictures(id: StringName, person: StringName) -> bool:
	return Sprites.manifest()["animations"].has("%s_%s_idle" % [id, person])


static func drawn() -> Array[StringName]:
	var all: Array[StringName] = []
	all.assign(ALL.keys().filter(is_drawn))
	return all


## The name of the pictures of a person in a costume, or without one, for Sprites.
static func character(id: StringName, person: StringName) -> String:
	return "%s_%s" % [id, person] if ALL.has(id) and _has_pictures(id, person) else String(person)


static func portrait(id: StringName, person: StringName) -> Texture2D:
	return Sprites.texture(Sprites.manifest()["animations"][character(id, person) + "_idle"]["frames"][0])
