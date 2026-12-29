class_name Unlocks
extends RefCounted
## The level at which each crop, zombie, building, decoration and tool can first be bought
## or used.
## "land_9" is the land that makes the farm 9 x 9, and "barn_3" the barn at that
## place in Barn.LEVELS.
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
	&"farmhand": 10,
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
	&"zomb_gro": 4,
	&"dead_tree": 4,
	&"dog": 4,
	&"potato": 5,
	&"kitchen": 5,
	&"farmhouse": 6,
	&"harvest_all": 6,
	&"pumpkin": 7,
	&"greenhouse": 7,
	&"water_all": 9,
	&"lamp_post": 9,
	&"fountain": 10,
	&"chili": 11,
	&"training": 11,
	&"land_9": 12,
	&"wheelbarrow": 12,
	&"eggplant": 13,
	&"barn_3": 14,
	&"sentry_fence": 14,
	&"plant_all": 15,
	&"land_10": 16,
	&"garlic": 17,
	&"windmill": 18,
	&"topiary": 19,
	&"golden_shambo": 20,
}


static func level_of(id: StringName) -> int:
	return LEVELS.get(id, 1)


## The level for buying the land that makes the farm this big.
static func level_of_land(size: int) -> int:
	return level_of("land_%d" % size)


static func level_of_barn(barn_level: int) -> int:
	return level_of("barn_%d" % barn_level)


## Everything that opens up at exactly this level.
static func at_level(level: int) -> Array[StringName]:
	return LEVELS.keys().filter(func(id: StringName) -> bool: return LEVELS[id] == level and Seasons.sells(id))
