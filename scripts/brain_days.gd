class_name BrainDays
extends RefCounted
## Only the first few wins of a day bring brains. Without that, two brains for new
## energy would bring home ten more, over and over.

const WINS := 3

## The day of the last win with brains, like "2026-12-28", and how many it had.
var day := ""
var used := 0


## Turning the clock back gives none.
func left() -> int:
	return WINS if DailyReward.today() > day else maxi(0, WINS - used)


## Returns whether this win brings brains.
func use() -> bool:
	if left() == 0:
		return false
	if DailyReward.today() > day:
		day = DailyReward.today()
		used = 0
	used += 1
	return true


func to_save() -> Dictionary:
	return {"brain_days": {"day": day, "used": used}}


func restore(data: Dictionary) -> void:
	var saved: Dictionary = data.get("brain_days", {})
	day = saved.get("day", "")
	used = maxi(0, int(saved.get("used", 0)))
