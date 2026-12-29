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
}
## XP needed to go from level 1 to 2, from 2 to 3, and so on.
const TO_NEXT: Array[int] = [10, 25, 60, 130, 230, 380, 600, 900, 1300]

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
