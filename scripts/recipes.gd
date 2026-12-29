class_name Recipes
extends RefCounted
## What a kitchen makes out of crops from the barn. A dish sells for about twice
## as much as its crops and pays their XP again, but it takes a while. Starting values, to tune by playing.

## `gold` and `xp` are paid when the player takes the dish out.
const ALL: Dictionary[StringName, Dictionary] = {
	&"juice": {"title": "Carrot juice", "wants": {&"carrot": 5}, "seconds": 2 * 60.0, "gold": 22, "xp": 5},
	&"bread": {"title": "Sunflower bread", "wants": {&"sunflower": 4}, "seconds": 5 * 60.0, "gold": 50, "xp": 8},
	&"popcorn": {"title": "Popcorn", "wants": {&"corn": 4}, "seconds": 10 * 60.0, "gold": 78, "xp": 16},
	&"soup": {"title": "Tomato soup", "wants": {&"tomato": 4}, "seconds": 20 * 60.0, "gold": 140, "xp": 28},
	&"potato_pie": {"title": "Potato pie", "wants": {&"potato": 3}, "seconds": 45 * 60.0, "gold": 190, "xp": 36},
	&"stew": {"title": "Graveyard stew", "wants": {&"corn": 2, &"tomato": 2, &"potato": 2}, "seconds": 60 * 60.0, "gold": 245, "xp": 46},
	&"pumpkin_pie": {"title": "Pumpkin pie", "wants": {&"pumpkin": 3}, "seconds": 90 * 60.0, "gold": 360, "xp": 60},
	&"hot_chili": {"title": "Hot chili", "wants": {&"chili": 3, &"tomato": 2}, "seconds": 2 * 60 * 60.0, "gold": 540, "xp": 95},
	&"eggplant_bake": {"title": "Eggplant bake", "wants": {&"eggplant": 3, &"potato": 2}, "seconds": 3 * 60 * 60.0, "gold": 780, "xp": 135},
	&"garlic_bread": {"title": "Garlic bread", "wants": {&"garlic": 3, &"sunflower": 4}, "seconds": 4 * 60 * 60.0, "gold": 1000, "xp": 175},
}


static func title(id: StringName) -> String:
	return ALL[id]["title"]


static func picture(id: StringName) -> Texture2D:
	var path := "res://assets/sprites/dishes/%s.png" % id
	return load(path if ResourceLoader.exists(path) else "res://assets/standins/dishes/%s.svg" % id)


## The level at which the player can grow everything in it.
static func level_of(id: StringName) -> int:
	return ALL[id]["wants"].keys().map(Unlocks.level_of).max()


static func can_cook(id: StringName, barn: Barn) -> bool:
	if barn == null:
		return false
	var wants: Dictionary = ALL[id]["wants"]
	return wants.keys().all(func(crop: StringName) -> bool: return barn.crops.get(crop, 0) >= wants[crop])
