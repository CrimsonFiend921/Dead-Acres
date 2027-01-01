class_name Unlocks
extends RefCounted
## The level at which each crop, zombie, building, decoration and tool can first be bought
## or used.
## "land_9" is the land that makes the farm 9 x 9, and "barn_3" the barn at that
## place in Barn.LEVELS.
## An upgrade such as "kitchen_2" is the second level of that building, see Upgrades.
## "farmhand_2" allows a second farmhand, see ZombieTypes.most().
## Anything not listed is there from the start. What a player already owns can
## always be used. New things come at every second level only, like the rewards.

const LEVELS: Dictionary[StringName, int] = {
	&"grave": 2,
	&"shambo": 2,
	&"drizzle": 4,
	&"pip": 6,
	&"boots": 8,
	&"tank": 10,
	&"gloves": 12,
	&"soft_graves": 16,
	&"rake": 26,
	&"mort": 10,
	&"brutus": 14,
	&"farmhand": 18,
	&"sprig": 20,
	&"brain_berry": 28,
	&"corn": 2,
	&"well": 2,
	&"order_board": 2,
	&"hay_bale": 2,
	&"tomato": 4,
	&"strawberry": 4,
	&"melon": 4,
	&"grapes": 4,
	&"frost_cabbage": 4,
	&"scarecrow": 4,
	&"oak_tree": 4,
	&"silo": 6,
	&"zomb_gro": 6,
	&"dead_tree": 6,
	&"dog_house": 6,
	&"cat_house": 6,
	&"potato": 8,
	&"kitchen": 8,
	&"farmhouse": 10,
	&"harvest_all": 10,
	&"pumpkin": 12,
	&"greenhouse": 12,
	&"water_all": 16,
	&"lamp_post": 16,
	&"fountain": 18,
	&"chili": 20,
	&"training": 14,
	&"land_9": 22,
	&"wheelbarrow": 22,
	&"eggplant": 24,
	&"barn_3": 26,
	&"sentry_fence": 26,
	&"plant_all": 28,
	&"land_10": 30,
	&"garlic": 32,
	&"windmill": 34,
	&"topiary": 36,
	&"rich_soil": 36,
	&"artichoke": 38,
	&"golden_shambo": 40,
	&"land_12": 40,
	&"well_2": 42,
	&"kitchen_2": 44,
	&"beet": 46,
	&"greenhouse_2": 46,
	&"land_14": 46,
	&"sentry_fence_2": 48,
	&"golden_soil": 50,
	&"brack": 50,
	&"prestige": 50,
	&"land_16": 52,
	&"well_3": 54,
	&"kitchen_3": 58,
	&"land_18": 58,
	&"errands": 60,
	&"greenhouse_3": 62,
	&"pineapple": 62,
	&"land_20": 64,
	&"sentry_fence_3": 66,
	&"ghost_pepper": 70,
	&"land_22": 70,
	&"land_24": 76,
	&"dragon_fruit": 80,
	&"land_26": 82,
	&"land_28": 88,
	&"zombie_hotel": 90,
	&"land_30": 94,
	&"land_32": 100,
	&"farmhand_2": 38,
	&"farmhand_3": 58,
	&"farmhand_4": 78,
	&"farmhand_5": 100,
	&"set_harvest": 8,
	&"set_graveyard": 14,
	&"set_picnic": 24,
	&"set_witch": 34,
	&"set_carnival": 56,
	&"set_royal": 74,
}


## New since then, so nobody had them.
const SINCE: Array[StringName] = [&"cat_house", &"sprig", &"artichoke", &"pineapple", &"dragon_fruit", &"zombie_hotel", &"brain_berry", &"beet", &"ghost_pepper",
	&"errands", &"brack", &"prestige", &"rich_soil", &"golden_soil", &"boots", &"gloves", &"rake", &"tank", &"soft_graves",
	&"land_12", &"land_14", &"land_16", &"land_18", &"land_20", &"land_22",
	&"land_24", &"land_26", &"land_28", &"land_30", &"land_32",
	&"farmhand_2", &"farmhand_3", &"farmhand_4", &"farmhand_5",
	&"set_harvest", &"set_graveyard", &"set_picnic", &"set_witch", &"set_carnival", &"set_royal",
	&"well_2", &"well_3", &"kitchen_2", &"kitchen_3", &"greenhouse_2", &"greenhouse_3", &"sentry_fence_2", &"sentry_fence_3"]

## Until version 0.56 there was something new at every level up to 20. Whoever got it
## by then keeps it: this is the level they had when that changed, or 0.
static var early_level := 0


## A piece of a set opens with its set.
static func level_of(id: StringName) -> int:
	if not DecorSets.set_of(id).is_empty():
		id = DecorSets.set_of(id)
	var level: int = LEVELS.get(id, 1)
	return 1 if early_level > 0 and _early_level_of(id) <= early_level else level


## The same for what isn't in the list, such as raids.
static func has(level: int, from: int) -> bool:
	return level >= from or early_level >= from / 2 + 1


## Where it was until version 0.56.
static func _early_level_of(id: StringName) -> int:
	return 99 if id in SINCE else mini(LEVELS.get(id, 1) / 2 + 1, 20)


static func level_of_barn(barn_level: int) -> int:
	return level_of("barn_%d" % barn_level)


## Everything that opens up at exactly this level.
static func at_level(level: int) -> Array[StringName]:
	return LEVELS.keys().filter(func(id: StringName) -> bool: return level_of(id) == level and _is_there(id))


## What the list says about a level that is behind the player, also for those who
## had some of it earlier.
static func listed_at(level: int) -> Array[StringName]:
	return LEVELS.keys().filter(func(id: StringName) -> bool: return LEVELS[id] == level and _is_there(id))


static func _is_there(id: StringName) -> bool:
	return DecorSets.is_ready(id) and Seasons.sells(id) and (not Pets.HOUSES.has(id) or Pets.is_ready(Pets.HOUSES[id]))
