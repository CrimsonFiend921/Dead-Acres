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
	&"dishes_cooked": "Dishes cooked",
}

## Only counted for the goals, not shown on that screen.
const FOR_GOALS: Array[StringName] = [&"pumpkins_harvested", &"mutants_grown", &"bosses_beaten",
	&"unhurt_wins", &"shambo_wins", &"moves_used", &"presents_opened", &"neighbors_scared"]

var _counts: Dictionary[StringName, int] = {}
## Invasions won on each neighbor's farm.
var _wins: Dictionary[StringName, int] = {}


func count(id: StringName) -> int:
	return _counts.get(id, 0)


func add(id: StringName, amount := 1) -> void:
	_counts[id] = count(id) + amount


## For records that only the best result sets.
func beat(id: StringName, result: int) -> void:
	_counts[id] = maxi(count(id), result)


func wins_at(rival: StringName) -> int:
	return _wins.get(rival, 0)


func add_win(rival: StringName) -> void:
	_wins[rival] = wins_at(rival) + 1
	add(&"invasions_won")


func to_save() -> Dictionary:
	return {"records": _counts, "wins_at": _wins}


func restore(data: Dictionary) -> void:
	# Saves from before there were records only counted the crops planted.
	var saved: Dictionary = data.get("records", {"crops_harvested": data.get("crops_planted", 0)})
	for id: String in saved:
		if TITLES.has(id) or StringName(id) in FOR_GOALS:
			_counts[StringName(id)] = maxi(0, int(saved[id]))
	# Older saves come from when there was only the first farm.
	var wins: Dictionary = data.get("wins_at", {Rival.FIRST: count(&"invasions_won")})
	for id: String in wins:
		if Rival.ALL.has(id):
			_wins[StringName(id)] = maxi(0, int(wins[id]))
