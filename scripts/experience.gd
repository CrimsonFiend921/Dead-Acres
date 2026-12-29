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
}
## XP needed to go from level 1 to 2, from 2 to 3, and so on.
const TO_NEXT: Array[int] = [10, 25, 60, 130, 230, 380, 600, 900, 1300,
	1800, 2500, 3400, 4500, 6000, 8000, 10500, 13500, 17000, 21000]
## What the player is called, from this level on.
const RANKS: Dictionary[int, String] = {
	1: "Greenhorn",
	4: "Crop Keeper",
	7: "Grave Digger",
	10: "Zombie Wrangler",
	13: "Brain Farmer",
	16: "Night Rancher",
	20: "Legend of Dead Acres",
}
## Every new level gives a brain, and every fifth one gives more.
const BIG_STEP := 5
const BIG_BRAINS := 3

static var max_level := TO_NEXT.size() + 1

var level := 1
## Points earned since the last level.
var points := 0


## Returns true if the points brought the player to a new level.
func earn(amount: int) -> bool:
	var before := level
	points += amount
	_level_up()
	changed.emit()
	return level > before


static func rank(at_level: int) -> String:
	var title := ""
	for from in RANKS:
		if at_level >= from:
			title = RANKS[from]
	return title


static func brains(for_level: int) -> int:
	return BIG_BRAINS if for_level % BIG_STEP == 0 else 1


## The points it takes from here to the highest level.
func missing() -> int:
	var total := -points
	for at_level in range(level, max_level):
		total += TO_NEXT[at_level - 1]
	return maxi(0, total)


## How far the player is toward the next level, from 0 to 1.
func progress() -> float:
	return 1.0 if level == max_level else float(points) / TO_NEXT[level - 1]


## "Level 3: 20 / 60", or only the level once there is nothing left to earn.
func title() -> String:
	return "Level %d" % level if level == max_level else "Level %d: %d / %d" % [level, points, TO_NEXT[level - 1]]


func to_save() -> Dictionary:
	return {"level": level, "xp": points}


## Saves from before there were levels start at level 1.
func restore(data: Dictionary) -> void:
	level = clampi(int(data.get("level", 1)), 1, max_level)
	points = maxi(0, int(data.get("xp", 0)))
	_level_up()
	changed.emit()


func _level_up() -> void:
	while level < max_level and points >= TO_NEXT[level - 1]:
		points -= TO_NEXT[level - 1]
		level += 1
	if level == max_level:
		points = 0
