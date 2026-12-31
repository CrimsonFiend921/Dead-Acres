class_name Prices
extends RefCounted
## Prices in gold. Corpses have theirs in ZombieTypes, and barns in Barn. These are starting values to tune by
## playing. Carrots, plots and the barn stay free, so a player with no gold and
## nothing to sell can always grow some.

## What a new player starts with, and a farm saved before there was gold.
const STARTING_GOLD := 50

const FREE_SEED := &"carrot"
## The shop sells seeds in packs of this many.
const SEED_PACK := 5
## For one pack. Crops that take longer earn more for each second and each tap.
const SEED_PACKS: Dictionary[StringName, int] = {
	&"sunflower": 10,
	&"corn": 15,
	&"tomato": 25,
	&"potato": 40,
	&"pumpkin": 75,
	&"chili": 100,
	&"eggplant": 140,
	&"garlic": 200,
	&"artichoke": 250,
	&"beet": 300,
	&"pineapple": 400,
	&"ghost_pepper": 500,
	&"dragon_fruit": 600,
	&"strawberry": 30,
	&"melon": 30,
	&"grapes": 30,
	&"frost_cabbage": 30,
}

## What one stored crop sells for.
const CROPS: Dictionary[StringName, int] = {
	&"carrot": 2,
	&"sunflower": 6,
	&"corn": 10,
	&"tomato": 18,
	&"potato": 32,
	&"pumpkin": 60,
	&"chili": 80,
	&"eggplant": 112,
	&"garlic": 165,
	&"artichoke": 210,
	&"beet": 260,
	&"pineapple": 345,
	&"ghost_pepper": 440,
	&"dragon_fruit": 540,
	&"strawberry": 24,
	&"melon": 24,
	&"grapes": 24,
	&"frost_cabbage": 24,
	&"brain_berry": 220,
}

## Crops whose seeds nobody sells, and how many brains are in one.
const RARE: Dictionary[StringName, int] = {&"brain_berry": 1}

const STRUCTURES: Dictionary[StringName, int] = {
	&"farmhouse": 400,
	&"grave": 75,
	&"silo": 200,
	&"well": 100,
	&"kitchen": 250,
	&"greenhouse": 800,
	&"order_board": 50,
	&"fence": 5,
	&"corner": 5,
	&"corner_back": 5,
	&"corner_side": 5,
	&"gate": 15,
	&"flowers": 10,
	&"bush": 15,
	&"oak_tree": 40,
	&"dead_tree": 30,
	&"scarecrow": 50,
	&"hay_bale": 20,
	&"sign": 15,
	&"rock": 10,
	&"heart_balloons": 60,
	&"painted_eggs": 60,
	&"campfire": 60,
	&"jack_o_lantern": 60,
	&"lit_tree": 100,
	&"lamp_post": 150,
	&"fountain": 2000,
	&"wheelbarrow": 4000,
	&"sentry_fence": 5000,
	&"windmill": 12000,
	&"dog_house": 300,
	&"cat_house": 300,
	&"zombie_hotel": 1500000,
	&"topiary": 3000,
	&"golden_shambo": 50000,
}

## Above 1 while a booster for good prices is on, see Boosters.
static var boost := 1.0
## Sells for more today, see CropOfDay. Can be empty.
static var special: StringName = &""

## Used up on the farm, and sold in packs like seeds.
const SUPPLIES: Dictionary[StringName, int] = {&"zomb_gro": 75}
const DOG := &"dog"
## Animals move in with their house, one of each kind. See Pets.HOUSES.
const PETS: Array[StringName] = [DOG, Pets.CAT]


## What one stored crop sells for right now.
static func of_crop(id: StringName) -> int:
	return roundi(in_season(id) * boost * (CropOfDay.TIMES if id == special else 1))


## Its price with what the season does to it. Even a cheap crop gets at least one gold more.
static func in_season(id: StringName) -> int:
	return maxi(roundi(CROPS[id] * Seasons.SCARCE_PRICE), CROPS[id] + 1) if Seasons.is_scarce(id) else CROPS[id]


## What one purchase in the shop costs.
static func in_store(id: StringName) -> int:
	if SUPPLIES.has(id):
		return SUPPLIES[id]
	return roundi(SEED_PACKS[id] * FarmRules.effect("seeds")) if SEED_PACKS.has(id) else STRUCTURES[id]


## How many of it one purchase gives.
static func pack_size(id: StringName) -> int:
	return SEED_PACK if SEED_PACKS.has(id) or SUPPLIES.has(id) else 1
