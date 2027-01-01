class_name CropOfDay
extends RefCounted
## Every day one crop sells for twice as much. It is never one of the two best, so
## that the seeds a player has outgrown are worth planting again.

const FROM_LEVEL := 4
const TIMES := 2
## Leaves out this many of the best crops, and picks from as many after them.
const TOO_GOOD := 2
const CHOICES := 5

## The day it was picked for, like "2026-12-28".
var day := ""
var crop: StringName = &""

## For tests: always this crop, or "none".
static var forced: StringName = &""


## Picks one for a new day, and returns whether it did. Turning the clock back gives none.
func renew(level: int) -> bool:
	if not forced.is_empty() or not Unlocks.has(level, FROM_LEVEL) or DailyReward.today() <= day:
		return false
	var crops := Rewards.best_crops(true).slice(TOO_GOOD, TOO_GOOD + CHOICES)
	# Not the same one twice in a row.
	if crops.size() > 1:
		crops.erase(crop)
	if crops.is_empty():
		return false
	day = DailyReward.today()
	crop = crops.pick_random()
	return true


## What sells for more right now, or nothing.
func now() -> StringName:
	if not forced.is_empty():
		return &"" if forced == &"none" else forced
	return crop if day == DailyReward.today() else &""


func to_save() -> Dictionary:
	return {"crop_of_day": {"day": day, "crop": crop}}


func restore(data: Dictionary) -> void:
	var saved: Dictionary = data.get("crop_of_day", {})
	day = saved.get("day", "")
	crop = StringName(saved.get("crop", ""))
	if not Prices.CROPS.has(crop):
		crop = &""
