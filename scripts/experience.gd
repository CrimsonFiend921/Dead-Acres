class_name Experience
extends RefCounted
## The player's level and the experience points (XP) toward the next one.
## What each level unlocks is in Unlocks.

signal changed

## XP for harvesting one crop. Like the prices, these are starting values.
const CROPS: Dictionary[StringName, int] = {
	&"carrot": 1,
	&"sunflower": 2,
	&"corn": 4,
	&"tomato": 7,
	&"potato": 12,
	&"pumpkin": 20,
	&"strawberry": 9,
	&"melon": 9,
	&"grapes": 9,
	&"frost_cabbage": 9,
	&"chili": 27,
	&"eggplant": 38,
	&"garlic": 55,
	&"artichoke": 70,
	&"beet": 85,
	&"pineapple": 112,
	&"ghost_pepper": 140,
	&"dragon_fruit": 170,
	&"brain_berry": 70,
}
## XP needed to go from level 1 to 2, from 2 to 3, and so on.
const TO_NEXT: Array[int] = [10, 25, 60, 130, 230, 380, 600, 900, 1300,
	1800, 2500, 3400, 4500, 6000, 8000, 10500, 13500, 17000, 21000]
## After those, every level needs this much more than the one before.
const LATE_STEP := 150
## From this level on farms get much larger, so the levels grow by this much more.
const LARGE_FARMS := 40
const LARGE_STEP := 5000
const MAX_LEVEL := 100
## What the player is called, from this level on.
const RANKS: Dictionary[int, String] = {
	1: "Greenhorn",
	4: "Crop Keeper",
	7: "Grave Digger",
	10: "Zombie Wrangler",
	13: "Brain Farmer",
	16: "Night Rancher",
	20: "Harvest Boss",
	30: "Moonlight Farmer",
	40: "Zombie Tamer",
	50: "Brain Baron",
	60: "Tomb Keeper",
	70: "Undead Rancher",
	80: "Master of the Dead",
	90: "Pride of the Valley",
	100: "Legend of Dead Acres",
}
## Every second level gives a brain, and every tenth one gives more.
const REWARD_STEP := 2
const BIG_STEP := 10
const BIG_BRAINS := 3

## The part of the usual XP a level takes, see Prestige.
static var part := 1.0

var level := 1
## Points earned since the last level.
var points := 0
## After the last level, XP goes on to legend stars. Records counts them and the farm sets this.
var stars := 0


## At the last level: the new stars that the points are enough for.
func take_stars() -> int:
	if level < MAX_LEVEL:
		return 0
	var needed := to_next(MAX_LEVEL)
	@warning_ignore("integer_division")
	var earned := points / needed
	points %= needed
	return earned


## Returns true if the points brought the player to a new level.
func earn(amount: int) -> bool:
	var before := level
	points += amount
	_level_up()
	changed.emit()
	return level > before


## The XP that brings a player from this level to the one after it.
static func to_next(from: int) -> int:
	var points := TO_NEXT[from - 1] if from <= TO_NEXT.size() else TO_NEXT[-1] + (from - TO_NEXT.size()) * LATE_STEP + maxi(0, from - LARGE_FARMS) * LARGE_STEP
	return points if part == 1.0 else roundi(points * part / 10.0) * 10


static func rank(at_level: int) -> String:
	var title := ""
	for from in RANKS:
		if at_level >= from:
			title = RANKS[from]
	return title


static func brains(for_level: int) -> int:
	if for_level % REWARD_STEP != 0:
		return 0
	return BIG_BRAINS if for_level % BIG_STEP == 0 else 1


## The next level after this one that brings something, or 0 after the last.
static func next_reward(after: int) -> int:
	return after + REWARD_STEP - after % REWARD_STEP if after < MAX_LEVEL else 0


## The points it takes from here to the highest level.
func missing() -> int:
	var total := -points
	for at_level in range(level, MAX_LEVEL):
		total += to_next(at_level)
	return maxi(0, total)


## How far the player is toward the next level, from 0 to 1.
func progress() -> float:
	return minf(1.0, float(points) / to_next(level))


## "Level 3: 20 / 60", and with legend stars "Legend 2: 12k / 333k".
func title() -> String:
	var needed := to_next(level)
	if needed < 100000:
		return "Level %d: %s / %s" % [level, HudStyle.number(points), HudStyle.number(needed)]
	# The last levels take so much that only the thousands fit.
	@warning_ignore("integer_division")
	return "%s %d: %s / %s" % ["Legend" if stars > 0 else "Level", stars if stars > 0 else level, "%dk" % (points / 1000), "%dk" % (needed / 1000)]


func to_save() -> Dictionary:
	return {"level": level, "xp": points, "early_level": Unlocks.early_level}


## Saves from before there were levels start at level 1.
func restore(data: Dictionary) -> void:
	level = clampi(int(data.get("level", 1)), 1, MAX_LEVEL)
	Unlocks.early_level = int(data.get("early_level", level if level > 1 else 0))
	points = maxi(0, int(data.get("xp", 0)))
	_level_up()
	changed.emit()


func _level_up() -> void:
	while level < MAX_LEVEL and points >= to_next(level):
		points -= to_next(level)
		level += 1
