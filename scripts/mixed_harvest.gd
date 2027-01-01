class_name MixedHarvest
extends RefCounted
## Every different crop harvested today makes all harvests worth a bit more until
## midnight. On a larger farm it takes more than one plot of a crop.

const FROM_LEVEL := 4
const STEP := 0.03
const MOST := 10
## A crop counts after one harvest for so many plots, and never needs more than MOST_NEEDED.
const PLOTS := 20
const MOST_NEEDED := 20

## The day of these harvests, like "2026-12-28".
var day := ""
var _harvests: Dictionary[StringName, int] = {}
var _counted: Array[StringName] = []


static func needs(plots: int) -> int:
	return clampi(ceili(float(plots) / PLOTS), 1, MOST_NEEDED)


## Returns whether this harvest made the crop count.
func add(crop_id: StringName, plots: int) -> bool:
	if DailyReward.today() > day:
		day = DailyReward.today()
		_harvests.clear()
		_counted.clear()
	_harvests[crop_id] = _harvests.get(crop_id, 0) + 1
	if crop_id in _counted or _harvests[crop_id] < needs(plots):
		return false
	_counted.append(crop_id)
	return true


func count() -> int:
	return _counted.size() if day == DailyReward.today() else 0


## The part of a crop's price that every harvest pays on top.
func bonus() -> float:
	return STEP * mini(count(), MOST)


func text() -> String:
	return "Mixed harvest today: %d crops, %d%% more gold" % [count(), roundi(bonus() * 100.0)]


func to_save() -> Dictionary:
	return {"mixed_harvest": {"day": day, "harvests": _harvests, "counted": _counted}}


func restore(data: Dictionary) -> void:
	var saved: Dictionary = data.get("mixed_harvest", {})
	day = saved.get("day", "")
	_harvests.clear()
	_counted.clear()
	for id: String in saved.get("harvests", {}):
		_harvests[StringName(id)] = int(saved["harvests"][id])
	for id: String in saved.get("counted", []):
		_counted.append(StringName(id))
