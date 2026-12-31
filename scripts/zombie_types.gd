class_name ZombieTypes
extends RefCounted
## Every kind of zombie and every mutation, with starting values to tune by
## playing. The keys match the pictures in assets/sprites/zombies/.

const FARMHAND := &"farmhand"
const SEED_GROWTH := 1.5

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
	&"tommy": {"title": "Tommy", "price": 40, "seconds": 5 * 60.0, "xp": 9,
		"health": 55, "damage": 12, "speed": 1.1, "pause": 1.0, "reach": 1.0,
		"ability": "Splat: every hit also splashes those behind.",
		"move": "Tomato burst", "move_text": "splashes everyone around",
		"job": "Waters each crop once, so it ripens sooner."},
	&"corny": {"title": "Corny", "price": 60, "seconds": 10 * 60.0, "xp": 14,
		"health": 45, "damage": 13, "speed": 1.0, "pause": 1.2, "reach": 3.2,
		"ability": "Popcorn: throws kernels from far away.",
		"move": "Popcorn storm", "move_text": "hits four guards from afar",
		"job": "Plants the chosen seed in plowed plots."},
	&"punkin": {"title": "Punkin", "price": 100, "seconds": 20 * 60.0, "xp": 22,
		"health": 130, "damage": 12, "speed": 0.85, "pause": 1.1, "reach": 1.0,
		"ability": "Hard head: takes a third less damage.",
		"move": "Pumpkin shield", "move_text": "halves the harm to all zombies for 5 seconds",
		"job": "Guards the field: harvests pay 10% extra gold."},
	&"shroomy": {"title": "Shroomy", "price": 150, "seconds": 40 * 60.0, "xp": 32,
		"health": 75, "damage": 20, "speed": 1.15, "pause": 0.9, "reach": 1.0,
		"ability": "Night owl: hits half again as hard after dark.",
		"move": "Spore cloud", "move_text": "puts guards close by to sleep for 3 seconds",
		"job": "Tends the graves: new corpses rise 10% sooner."},
	&"brutus": {"title": "Brutus", "price": 300, "seconds": 2 * 60 * 60.0, "xp": 60,
		"health": 220, "damage": 32, "speed": 0.7, "pause": 1.5, "reach": 1.2,
		"ability": "Big fists: knocks guards back.",
		"move": "Ground pound", "move_text": "hurts everyone close by and throws them back",
		"job": "Plows empty plots."},
	# Grown from a seed, see price().
	&"farmhand": {"title": "Farmhand", "price": 500, "seconds": 3 * 60 * 60.0, "xp": 90,
		"health": 160, "damage": 26, "speed": 1.05, "pause": 1.0, "reach": 1.8,
		"ability": "Long fork: also stabs whoever stands right behind.",
		"move": "Fork charge", "move_text": "stabs everyone in front",
		"job": "Does it all: plows, plants and harvests."},
	# These never leave their soil. They push it along.
	&"sprig": {"title": "Sprig", "price": 450, "seconds": 60 * 60.0, "xp": 70,
		"health": 140, "damage": 16, "speed": 1.0, "pause": 1.0, "reach": 1.0,
		"ability": "Fresh: every hit heals the zombie who needs it most.",
		"move": "Spring rain", "move_text": "gives every zombie a quarter of its health back",
		"job": "Crops you plant grow 5% faster."},
	&"rooty": {"title": "Rooty", "price": 700, "seconds": 2 * 60 * 60.0, "xp": 85,
		"health": 130, "damage": 24, "speed": 1.6, "pause": 0.8, "reach": 1.0,
		"ability": "Ambush: hits twice as hard while a guard is unhurt.",
		"move": "Ankle bite", "move_text": "pops up under the toughest guard and bites hard",
		"job": "Digs up seeds: every tenth harvest gives one back."},
	&"cobb": {"title": "Cobb", "price": 1000, "seconds": 3 * 60 * 60.0, "xp": 110,
		"health": 115, "damage": 20, "speed": 0.9, "pause": 1.4, "reach": 3.6,
		"ability": "Double pop: throws kernels at two guards at once.",
		"move": "Big pop", "move_text": "hits every guard on the field",
		"job": "Harvests ripe crops and plants the chosen seed."},
	&"beamer": {"title": "Beamer", "price": 1500, "seconds": 4 * 60 * 60.0, "xp": 140,
		"health": 210, "damage": 30, "speed": 0.9, "pause": 1.0, "reach": 1.3,
		"ability": "Sunny side: hits half again as hard by day.",
		"move": "Bright light", "move_text": "dazzles every guard for 2 seconds",
		"job": "Cheers for you: harvests give 10% more XP."},
	&"wisp": {"title": "Wisp", "price": 5000, "seconds": 6 * 60 * 60.0, "xp": 220,
		"health": 200, "damage": 34, "speed": 1.2, "pause": 0.9, "reach": 1.2,
		"ability": "Half a ghost: every third hit goes right through it.",
		"move": "Haunt", "move_text": "scares all guards, who hit half as hard for 6 seconds",
		"job": "Haunts the field: golden crops come up half again as often."},
}

## How many of each kind the smallest farm has room for, and how many times the land has to
## grow until it has room for one more. Common zombies need less of it than strong ones.
const ROOM: Dictionary[StringName, Array] = {
	&"shambo": [4, 1], &"tommy": [3, 1], &"corny": [3, 1], &"punkin": [2, 1], &"shroomy": [2, 2],
	&"brutus": [1, 2], &"farmhand": [1, 2], &"sprig": [1, 2], &"rooty": [1, 2], &"cobb": [1, 3],
	&"beamer": [1, 3], &"wisp": [1, 4],
}

## What growing beside a crop can do to a zombie. The numbers multiply its own.
const MUTATIONS: Dictionary[StringName, Dictionary] = {
	&"carrot": {"title": "Crunchy", "text": "25% faster", "speed": 1.25, "tint": Color("ffc79a")},
	&"sunflower": {"title": "Sunny", "text": "10% faster and stronger", "speed": 1.1, "damage": 1.1, "tint": Color("fff08a")},
	&"corn": {"title": "Buttery", "text": "20% stronger", "damage": 1.2, "tint": Color("ffe9a8")},
	&"tomato": {"title": "Juicy", "text": "20% more health", "health": 1.2, "tint": Color("ffa8b4")},
	&"potato": {"title": "Spuddy", "text": "35% more health, a little slower", "health": 1.35, "speed": 0.9, "tint": Color("d9b98c")},
	&"pumpkin": {"title": "Glowing", "text": "15% more health and stronger", "health": 1.15, "damage": 1.15, "tint": Color("ffb35c")},
	&"strawberry": {"title": "Sweet", "text": "20% faster, 10% more health", "speed": 1.2, "health": 1.1, "tint": Color("ffb0c0")},
	&"melon": {"title": "Splashy", "text": "30% more health", "health": 1.3, "tint": Color("b8f0a0")},
	&"grapes": {"title": "Fizzy", "text": "15% faster and stronger", "speed": 1.15, "damage": 1.15, "tint": Color("d8b0ff")},
	&"frost_cabbage": {"title": "Frosty", "text": "20% stronger, 10% more health", "damage": 1.2, "health": 1.1, "tint": Color("b0e4ff")},
	&"chili": {"title": "Fiery", "text": "30% stronger", "damage": 1.3, "tint": Color("ff9a80")},
	&"eggplant": {"title": "Velvety", "text": "45% more health", "health": 1.45, "tint": Color("c9a0e8")},
	&"garlic": {"title": "Stinky", "text": "25% more health, 20% stronger", "health": 1.25, "damage": 1.2, "tint": Color("f0ead0")},
	&"beet": {"title": "Beefy", "text": "50% more health, 15% stronger", "health": 1.5, "damage": 1.15, "tint": Color("f59ab8")},
	&"ghost_pepper": {"title": "Ghostly", "text": "35% faster, 40% stronger", "speed": 1.35, "damage": 1.4, "tint": Color("cfe6ff")},
	&"brain_berry": {"title": "Brainy", "text": "25% more health, faster and stronger", "health": 1.25, "speed": 1.25, "damage": 1.25, "tint": Color("ffa8dc")},
}
## What a changed zombie wears, set on its head like the hats in Outfit.CLOTHES.
const CROP_HATS: Dictionary[StringName, Dictionary] = {
	&"carrot": {"art": preload("res://assets/sprites/hats/crop_carrot.png"),
		"front": preload("res://assets/sprites/hats/crop_carrot_front.png"), "seat": Vector2(198, 235), "size": 0.84},
	&"sunflower": {"art": preload("res://assets/sprites/hats/crop_sunflower.png"),
		"front": preload("res://assets/sprites/hats/crop_sunflower_front.png"), "seat": Vector2(203, 154), "size": 0.79},
	&"corn": {"art": preload("res://assets/sprites/hats/crop_corn.png"),
		"front": preload("res://assets/sprites/hats/crop_corn_front.png"), "seat": Vector2(185, 207), "size": 0.95},
	&"tomato": {"art": preload("res://assets/sprites/hats/crop_tomato.png"),
		"front": preload("res://assets/sprites/hats/crop_tomato_front.png"), "seat": Vector2(151, 147), "size": 0.64},
	&"potato": {"art": preload("res://assets/sprites/hats/crop_potato.png"),
		"front": preload("res://assets/sprites/hats/crop_potato_front.png"), "seat": Vector2(155, 151), "size": 0.65},
	&"pumpkin": {"art": preload("res://assets/sprites/hats/crop_pumpkin.png"),
		"front": preload("res://assets/sprites/hats/crop_pumpkin_front.png"), "seat": Vector2(155, 136), "size": 0.62},
	&"strawberry": {"art": preload("res://assets/sprites/hats/crop_strawberry.png"),
		"front": preload("res://assets/sprites/hats/crop_strawberry_front.png"), "seat": Vector2(178, 205), "size": 0.67},
	&"melon": {"art": preload("res://assets/sprites/hats/crop_melon.png"),
		"front": preload("res://assets/sprites/hats/crop_melon_front.png"), "seat": Vector2(157, 130), "size": 0.61},
	&"grapes": {"art": preload("res://assets/sprites/hats/crop_grapes.png"),
		"front": preload("res://assets/sprites/hats/crop_grapes_front.png"), "seat": Vector2(150, 154), "size": 0.72},
	&"frost_cabbage": {"art": preload("res://assets/sprites/hats/crop_frost_cabbage.png"),
		"front": preload("res://assets/sprites/hats/crop_frost_cabbage_front.png"), "seat": Vector2(173, 151), "size": 0.69},
	&"chili": {"art": preload("res://assets/sprites/hats/crop_chili.png"),
		"front": preload("res://assets/sprites/hats/crop_chili_front.png"), "seat": Vector2(172, 175), "size": 0.65},
	&"eggplant": {"art": preload("res://assets/sprites/hats/crop_eggplant.png"),
		"front": preload("res://assets/sprites/hats/crop_eggplant_front.png"), "seat": Vector2(166, 228), "size": 0.69},
	&"garlic": {"art": preload("res://assets/sprites/hats/crop_garlic.png"),
		"front": preload("res://assets/sprites/hats/crop_garlic_front.png"), "seat": Vector2(169, 215), "size": 0.67},
	&"beet": {"art": preload("res://assets/sprites/hats/crop_beet.png"),
		"front": preload("res://assets/sprites/hats/crop_beet_front.png"), "seat": Vector2(188, 277), "size": 0.76},
	&"ghost_pepper": {"art": preload("res://assets/sprites/hats/crop_ghost_pepper.png"),
		"front": preload("res://assets/sprites/hats/crop_ghost_pepper_front.png"), "seat": Vector2(219, 214), "size": 0.73},
	&"brain_berry": {"art": preload("res://assets/sprites/hats/crop_brain_berry.png"),
		"front": preload("res://assets/sprites/hats/crop_brain_berry_front.png"), "seat": Vector2(183, 199), "size": 0.73},
}
## How likely a crop beside the grave changes a zombie.
const MUTATION_CHANCE := 0.5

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
	&"beet": {"text": "+70% health", "health": 1.7},
	&"ghost_pepper": {"text": "Hits much faster", "pause": 0.55},
	&"brain_berry": {"text": "+70% damage", "damage": 1.7},
}


## How many zombies of this kind a farm of this size has room for.
static func most(type: StringName, farm_size: int) -> int:
	@warning_ignore("integer_division")
	return ROOM[type][0] + Land.steps(farm_size) / ROOM[type][1]


## What the next one costs, when the player has bought `bought` farmhand seeds.
## Each seed costs half as much again as the one before.
static func price(type: StringName, bought: int) -> int:
	var first: int = ALL[type]["price"]
	return first if type != FARMHAND else roundi(first * pow(SEED_GROWTH, bought) / 10.0) * 10


static func title(type: StringName) -> String:
	return ALL[type]["title"]


static func portrait(type: StringName) -> Texture2D:
	return Sprites.texture("zombies/portrait_%s.png" % type)


static func picture(type: StringName, pose := "idle") -> Texture2D:
	return Sprites.texture("zombies/%s_%s.png" % [type, pose])
