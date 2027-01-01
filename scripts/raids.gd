class_name Raids
extends RefCounted
## When a neighbor comes to raid the farm: about once a day, and only while the
## player is there.

const FROM_LEVEL := 16
const HOURS := Vector2(18, 30)

## When the next raid may come, or 0 before the first one is planned.
var next_at := 0.0


func is_due(level: int, records: Records) -> bool:
	return Unlocks.has(level, FROM_LEVEL) and records.count(&"invasions_won") > 0 and Time.get_unix_time_from_system() >= next_at


func plan_next() -> void:
	next_at = Time.get_unix_time_from_system() + randf_range(HOURS.x, HOURS.y) * 3600.0


## One of the neighbors that the player has beaten before.
func pick_neighbor(records: Records) -> StringName:
	var angry := Rival.ALL.keys().filter(func(id: StringName) -> bool: return records.wins_at(id) > 0)
	return Rival.FIRST if angry.is_empty() else angry.pick_random()


func to_save() -> Dictionary:
	return {"raid_at": next_at}


## A clock that was set back must not keep the neighbors away for months.
func restore(data: Dictionary) -> void:
	next_at = minf(data.get("raid_at", 0.0), Time.get_unix_time_from_system() + HOURS.y * 3600.0)
