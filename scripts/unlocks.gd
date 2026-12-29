class_name Unlocks
extends RefCounted
## The level at which each crop, zombie, building, decoration and tool can first be bought
## or used.
## Anything not listed is there from the start. What a player already owns can
## always be used.

const LEVELS: Dictionary[StringName, int] = {
	&"grave": 2,
	&"shambo": 2,
	&"tommy": 3,
	&"corny": 4,
	&"punkin": 5,
	&"shroomy": 6,
	&"brutus": 8,
	&"corn": 2,
	&"well": 2,
	&"order_board": 2,
	&"hay_bale": 2,
	&"tomato": 3,
	&"strawberry": 3,
	&"melon": 3,
	&"grapes": 3,
	&"frost_cabbage": 3,
	&"scarecrow": 3,
	&"oak_tree": 3,
	&"silo": 4,
	&"dead_tree": 4,
	&"dog": 4,
	&"potato": 5,
	&"kitchen": 5,
	&"farmhouse": 6,
	&"harvest_all": 6,
	&"pumpkin": 7,
}


static func level_of(id: StringName) -> int:
	return LEVELS.get(id, 1)


## Everything that opens up at exactly this level.
static func at_level(level: int) -> Array[StringName]:
	return LEVELS.keys().filter(func(id: StringName) -> bool: return LEVELS[id] == level and Seasons.sells(id))
