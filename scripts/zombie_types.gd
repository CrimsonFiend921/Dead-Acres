class_name ZombieTypes
extends RefCounted
## Every kind of zombie and every mutation, with starting values to tune by
## playing. The keys match the pictures in assets/sprites/zombies/.

const FARMHAND := &"farmhand"
## Each one the player already has makes the next one cost this much more.
const FARMHAND_STEP := 250
## The most there can ever be, with one more at each of the levels of these unlocks.
const MORE_FARMHANDS: Array[StringName] = [&"farmhand_2", &"farmhand_3", &"farmhand_4", &"farmhand_5"]

## `price` is the corpse, in gold, and `seconds` how long it lies in the grave.
## `pause` is the time between two hits, and `reach` how far they go, in tiles
## of the invasion. `move` is what a tap does in battle once the zombie is
## charged. `job` is what the zombie does as a helper on the farm.
const ALL: Dictionary[StringName, Dictionary] = {
	&"shambo": {"title": "Shambo", "price": 20, "seconds": 2 * 60.0, "xp": 5,
		"health": 60, "damage": 10, "speed": 1.0, "pause": 1.0, "reach": 1.0,
		"ability": "Steady: never gets distracted.",
		"move": "Battle cry", "move_text": "wakes everyone and makes them angry",
		"job": "Harvests ripe crops, one at a time."},
	&"drizzle": {"title": "Drizzle", "price": 40, "seconds": 5 * 60.0, "xp": 9,
		"health": 60, "damage": 12, "speed": 1.1, "pause": 1.0, "reach": 1.0,
		"ability": "Soaking wet: every hit also splashes those behind.",
		"move": "Big splash", "move_text": "splashes everyone around",
		"job": "Waters each crop once, so it ripens sooner."},
	&"pip": {"title": "Pip", "price": 60, "seconds": 10 * 60.0, "xp": 14,
		"health": 50, "damage": 14, "speed": 1.0, "pause": 1.2, "reach": 3.2,
		"ability": "Good aim: throws seeds from far away.",
		"move": "Seed storm", "move_text": "hits four guards from afar",
		"job": "Plants the chosen seed in plowed plots."},
	&"mort": {"title": "Mort", "price": 150, "seconds": 40 * 60.0, "xp": 32,
		"health": 75, "damage": 20, "speed": 1.15, "pause": 0.9, "reach": 1.0,
		"ability": "Night owl: hits half again as hard after dark.",
		"move": "Grave fog", "move_text": "puts guards close by to sleep for 3 seconds",
		"job": "Tends the graves: new corpses rise 10% sooner."},
	&"brutus": {"title": "Brutus", "price": 300, "seconds": 2 * 60 * 60.0, "xp": 60,
		"health": 220, "damage": 32, "speed": 0.7, "pause": 1.5, "reach": 1.2,
		"ability": "Big fists: knocks guards back.",
		"move": "Ground pound", "move_text": "hurts everyone close by and throws them back",
		"job": "Plows empty plots."},
	# Each one costs more than the last, see price().
	&"farmhand": {"title": "Farmhand", "price": 500, "seconds": 3 * 60 * 60.0, "xp": 90,
		"health": 200, "damage": 26, "speed": 1.05, "pause": 1.0, "reach": 1.8,
		"ability": "Long fork: also stabs whoever stands right behind.",
		"move": "Fork charge", "move_text": "stabs everyone in front",
		"job": "Does it all: plows, plants and harvests."},
	&"sprig": {"title": "Sprig", "price": 450, "seconds": 60 * 60.0, "xp": 70,
		"health": 140, "damage": 16, "speed": 1.0, "pause": 1.0, "reach": 1.0,
		"ability": "Fresh: every hit heals the zombie who needs it most.",
		"move": "Spring rain", "move_text": "gives every zombie a quarter of its health back",
		"job": "Feeds each growing crop once, so it ripens sooner."},
}

## How many of each kind the smallest farm has room for, and how many times the land has to
## grow until it has room for one more. Common zombies need less of it than strong ones.
## The farmhand is missing here: how many there can be depends on the level, see most().
const ROOM: Dictionary[StringName, Array] = {
	&"shambo": [4, 1], &"drizzle": [3, 1], &"pip": [3, 1], &"mort": [2, 1],
	&"brutus": [1, 2], &"sprig": [1, 2],
}

## Kinds there were until version 1.0.9, and what they are now: mostly a zombie changed by the crop
## they looked like. One that another crop had changed keeps that change.
const FORMER: Dictionary[StringName, Array] = {
	&"tommy": [&"drizzle", &"tomato"], &"corny": [&"pip", &"corn"], &"punkin": [&"brutus", &"pumpkin"],
	&"rooty": [&"sprig", &"carrot"], &"cobb": [&"farmhand", &"corn"], &"beamer": [&"sprig", &"sunflower"],
	&"wisp": [&"farmhand", &"ghost_pepper"],
	# Half a mushroom already, so no other crop fitted it.
	&"shroomy": [&"mort", &""],
}

## What growing beside a crop can do to a zombie. The numbers multiply its own. In the order
## of their levels: the later a crop, the stronger the zombies it makes. `job` is what such a
## zombie does as a helper besides the job of its kind.
const MUTATIONS: Dictionary[StringName, Dictionary] = {
	&"carrot": {"title": "Crunchy", "text": "25% faster", "speed": 1.25,
		"job": "every tenth harvest gives a seed back"},
	&"sunflower": {"title": "Sunny", "text": "10% faster and stronger", "speed": 1.1, "damage": 1.1,
		"job": "harvests give 10% more XP"},
	&"corn": {"title": "Buttery", "text": "20% stronger", "damage": 1.2},
	&"tomato": {"title": "Juicy", "text": "20% more health", "health": 1.2},
	&"strawberry": {"title": "Sweet", "text": "20% faster, 15% more health", "speed": 1.2, "health": 1.15},
	&"melon": {"title": "Splashy", "text": "25% more health", "health": 1.25},
	&"grapes": {"title": "Fizzy", "text": "15% faster and stronger", "speed": 1.15, "damage": 1.15},
	&"frost_cabbage": {"title": "Frosty", "text": "15% stronger, 10% more health", "damage": 1.15, "health": 1.1},
	&"potato": {"title": "Spuddy", "text": "45% more health, a little slower", "health": 1.45, "speed": 0.9},
	&"pumpkin": {"title": "Glowing", "text": "20% more health and stronger", "health": 1.2, "damage": 1.2,
		"job": "harvests pay 10% extra gold"},
	&"chili": {"title": "Fiery", "text": "50% stronger", "damage": 1.5},
	&"eggplant": {"title": "Velvety", "text": "60% more health", "health": 1.6},
	&"brain_berry": {"title": "Brainy", "text": "25% more health, faster and stronger", "health": 1.25, "speed": 1.25, "damage": 1.25},
	&"garlic": {"title": "Stinky", "text": "40% more health, 30% stronger", "health": 1.4, "damage": 1.3},
	&"artichoke": {"title": "Armored", "text": "60% more health, 25% stronger", "health": 1.6, "damage": 1.25},
	&"beet": {"title": "Beefy", "text": "70% more health, 30% stronger", "health": 1.7, "damage": 1.3},
	&"pineapple": {"title": "Spiky", "text": "50% more health, 60% stronger", "health": 1.5, "damage": 1.6},
	&"ghost_pepper": {"title": "Ghostly", "text": "35% faster, 40% more health, 60% stronger", "speed": 1.35, "health": 1.4, "damage": 1.6,
		"job": "golden crops come up half again as often"},
	&"dragon_fruit": {"title": "Fierce", "text": "25% faster, 75% more health and stronger", "speed": 1.25, "health": 1.75, "damage": 1.75},
}
## How likely a crop beside the grave changes a zombie.
const MUTATION_CHANCE := 0.2

## What a crop does for the zombie that eats it, in its next invasion.
const MEALS: Dictionary[StringName, Dictionary] = {
	&"carrot": {"text": "+30% speed", "speed": 1.3},
	&"potato": {"text": "+30% health", "health": 1.3},
	&"corn": {"text": "+30% damage", "damage": 1.3},
	&"pumpkin": {"text": "-25% harm", "armor": 0.75},
	&"tomato": {"text": "Hits faster", "pause": 0.75},
	&"sunflower": {"text": "Stays focused", "focus": true},
	&"strawberry": {"text": "+45% speed", "speed": 1.45},
	&"melon": {"text": "+40% health", "health": 1.4},
	&"grapes": {"text": "+40% damage", "damage": 1.4},
	&"frost_cabbage": {"text": "-35% harm", "armor": 0.65},
	&"chili": {"text": "+55% damage", "damage": 1.55},
	&"eggplant": {"text": "+55% health", "health": 1.55},
	&"garlic": {"text": "-45% harm", "armor": 0.55},
	&"artichoke": {"text": "-55% harm", "armor": 0.45},
	&"beet": {"text": "+70% health", "health": 1.7},
	&"pineapple": {"text": "+85% damage", "damage": 1.85},
	&"ghost_pepper": {"text": "Hits much faster", "pause": 0.55},
	&"dragon_fruit": {"text": "+100% health", "health": 2.0},
	&"brain_berry": {"text": "+70% damage", "damage": 1.7},
}


## What the zombie does as a helper: the job of its kind, and that of its crop.
static func jobs(type: StringName, mutation: StringName) -> String:
	var job: String = ALL[type]["job"]
	var extra: String = MUTATIONS.get(mutation, {}).get("job", "")
	return job if extra.is_empty() else "%s Also: %s." % [job, extra]


## How many zombies of this kind a farm of this size has room for. Farmhands are limited by
## the player's level instead: one at first, and five at the last level.
static func most(type: StringName, farm_size: int, level: int) -> int:
	if type == FARMHAND:
		return 1 + MORE_FARMHANDS.filter(func(id: StringName) -> bool: return Unlocks.level_of(id) <= level).size()
	@warning_ignore("integer_division")
	return ROOM[type][0] + Land.steps(farm_size) / ROOM[type][1]


## The level that allows one more than `has` farmhands, or 0 for no more.
static func next_farmhand_level(has: int) -> int:
	return 0 if has > MORE_FARMHANDS.size() else Unlocks.level_of(MORE_FARMHANDS[maxi(has, 1) - 1])


## What the next one costs for a player who has `has` of them now. Only farmhands get dearer,
## and one that takes the place of another costs the same again.
static func price(type: StringName, has: int) -> int:
	var first: int = ALL[type]["price"]
	return first if type != FARMHAND else first + FARMHAND_STEP * has


## What comes back when one is let go. It never depends on what was paid or what became
## of the zombie, and is far less than any costs, so growing them for it loses gold.
static func farewell_gold(type: StringName) -> int:
	return int(ALL[type]["price"]) / 4


static func title(type: StringName) -> String:
	return ALL[type]["title"]


## A plaque is at most this high for its width, with the leaves that stand out at its top.
const PLAQUE_HEIGHT := 1.32


## Where a plaque goes in a box of this size: all equally wide, with their name plates on one line.
static func plaque_place(plaque: Texture2D, box: Rect2) -> Rect2:
	var width := minf(box.size.x, box.size.y / PLAQUE_HEIGHT)
	var size := Vector2(width, width * plaque.get_height() / plaque.get_width())
	return Rect2(box.position + Vector2((box.size.x - width) / 2.0, box.size.y - size.y), size)


static func portrait(type: StringName) -> Texture2D:
	return Sprites.texture("zombies/portrait_%s.png" % type)


static func picture(type: StringName, pose := "idle") -> Texture2D:
	return Sprites.texture("zombies/%s_%s.png" % [type, pose])
