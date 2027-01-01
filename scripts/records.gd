class_name Records
extends RefCounted
## What the player has achieved on this farm, for the High Score screen.

const TITLES: Dictionary[StringName, String] = {
	&"gold_earned": "Gold earned",
	&"crops_harvested": "Crops harvested",
	&"zombies_grown": "Zombies grown",
	&"invasions_won": "Invasions won",
	&"best_loot": "Biggest loot",
	&"best_wave": "Best endless wave",
	&"raids_beaten": "Raids fought off",
	&"orders_filled": "Orders filled",
	&"dishes_cooked": "Dishes cooked",
	&"golden_crops": "Golden crops",
	&"prestiges": "Prestiges",
	&"harvest_moons": "Harvest moons",
	&"legend_stars": "Legend stars",
}

## Only counted for the goals, not shown on that screen.
const FOR_GOALS: Array[StringName] = [&"pumpkins_harvested", &"mutants_grown", &"bosses_beaten",
	&"unhurt_wins", &"shambo_wins", &"moves_used", &"presents_opened", &"neighbors_scared",
	&"crops_watered", &"challenge_days", &"wave_prizes", &"best_rank", &"errands_run",
	&"moon_gold", &"moon_growth", &"moon_strength"]

var _counts: Dictionary[StringName, int] = {}
## Invasions won on each neighbor's farm.
var _wins: Dictionary[StringName, int] = {}
## Wins on the highest rank that was open there, and the rank the player chose.
var _rank_wins: Dictionary[StringName, int] = {}
var _ranks: Dictionary[StringName, int] = {}
## Harvests of each crop.
var _crops: Dictionary[StringName, int] = {}


func count(id: StringName) -> int:
	return _counts.get(id, 0)


func add(id: StringName, amount := 1) -> void:
	_counts[id] = count(id) + amount


## For records that only the best result sets.
func beat(id: StringName, result: int) -> void:
	_counts[id] = maxi(count(id), result)


func crop_count(crop_id: StringName) -> int:
	return _crops.get(crop_id, 0)


func add_crop(crop_id: StringName, amount := 1) -> void:
	_crops[crop_id] = crop_count(crop_id) + amount
	add(&"crops_harvested", amount)


func wins_at(rival: StringName) -> int:
	return _wins.get(rival, 0)


func add_win(rival: StringName) -> void:
	_wins[rival] = wins_at(rival) + 1
	add(&"invasions_won")


func rank_wins(rival: StringName) -> int:
	return _rank_wins.get(rival, 0)


## Counts a win on a rank. Easier ranks don't open the next one.
func add_rank_win(rival: StringName, rank: int) -> void:
	if rank > 0 and rank == Rival.open_rank(rival, self):
		_rank_wins[rival] = rank_wins(rival) + 1


## The rank the player wants to fight there.
func rank_at(rival: StringName) -> int:
	return mini(_ranks.get(rival, 0), Rival.open_rank(rival, self))


## The next rank, and after the highest one that is open the first.
func next_rank(rival: StringName) -> void:
	_ranks[rival] = (rank_at(rival) + 1) % (Rival.open_rank(rival, self) + 1)


func to_save() -> Dictionary:
	return {"records": _counts, "wins_at": _wins, "crop_counts": _crops, "rank_wins": _rank_wins, "ranks": _ranks}


func restore(data: Dictionary) -> void:
	# Saves from before there were records only counted the crops planted.
	var saved: Dictionary = data.get("records", {"crops_harvested": data.get("crops_planted", 0)})
	for id: String in saved:
		if TITLES.has(id) or StringName(id) in FOR_GOALS:
			_counts[StringName(id)] = maxi(0, int(saved[id]))
	# Every new farm brought one moon before they were counted on their own.
	if count(&"prestiges") == 0 and count(&"harvest_moons") > 0:
		_counts[&"prestiges"] = count(&"harvest_moons")
	# Older saves come from when there was only the first farm.
	var wins: Dictionary = data.get("wins_at", {Rival.FIRST: count(&"invasions_won")})
	for id: String in wins:
		if Rival.ALL.has(id):
			_wins[StringName(id)] = maxi(0, int(wins[id]))
	for kept: Array in [["rank_wins", _rank_wins], ["ranks", _ranks]]:
		var numbers: Dictionary = data.get(kept[0], {})
		for id: String in numbers:
			if Rival.ALL.has(id):
				kept[1][StringName(id)] = maxi(0, int(numbers[id]))
	var crops: Dictionary = data.get("crop_counts", {})
	for id: String in crops:
		_crops[StringName(id)] = maxi(0, int(crops[id]))
