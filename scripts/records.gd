class_name Records
extends RefCounted
## What the player has achieved on this farm, for the High Score screen.

const TITLES: Dictionary[StringName, String] = {
	&"gold_earned": "Gold earned",
	&"crops_harvested": "Crops harvested",
	&"zombies_grown": "Zombies grown",
	&"invasions_won": "Invasions won",
	&"best_loot": "Biggest loot",
	&"orders_filled": "Orders filled",
}

var _counts: Dictionary[StringName, int] = {}


func count(id: StringName) -> int:
	return _counts.get(id, 0)


func add(id: StringName, amount := 1) -> void:
	_counts[id] = count(id) + amount


## For records that only the best result sets.
func beat(id: StringName, result: int) -> void:
	_counts[id] = maxi(count(id), result)


func to_save() -> Dictionary:
	return {"records": _counts}


func restore(data: Dictionary) -> void:
	# Saves from before there were records only counted the crops planted.
	var saved: Dictionary = data.get("records", {"crops_harvested": data.get("crops_planted", 0)})
	for id: String in saved:
		if TITLES.has(id):
			_counts[StringName(id)] = maxi(0, int(saved[id]))
