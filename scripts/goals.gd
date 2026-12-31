class_name Goals
extends RefCounted
## Things to work towards, with gold and brains to collect. Every goal has a few
## steps, and the next step shows once the one before is collected. All
## starting values, to tune by playing.

## `text` is the goal, with room for the number. `record` is what Records counts,
## or `crop` the one whose harvests count.
## `from` is what the player needs for it, so that nothing asks for what is still
## locked.
## Every step is a number to reach, then the gold and the brains it pays.
const ALL: Dictionary[StringName, Dictionary] = {
	&"harvest": {"text": "Harvest %d crops", "record": &"crops_harvested",
		"steps": [[25, 40, 0], [100, 100, 1], [500, 300, 2], [2000, 1000, 5], [10000, 10000, 10], [30000, 50000, 20]]},
	&"pumpkins": {"text": "Harvest %d pumpkins", "record": &"pumpkins_harvested", "from": &"pumpkin",
		"steps": [[10, 100, 0], [100, 400, 2], [500, 1200, 5]]},
	&"artichokes": {"text": "Harvest %d artichokes", "crop": &"artichoke", "from": &"artichoke",
		"steps": [[25, 1500, 1], [150, 6000, 4], [750, 20000, 8]]},
	&"pineapples": {"text": "Harvest %d pineapples", "crop": &"pineapple", "from": &"pineapple",
		"steps": [[25, 3000, 2], [150, 12000, 5], [750, 35000, 10]]},
	&"dragon_fruits": {"text": "Harvest %d dragon fruits", "crop": &"dragon_fruit", "from": &"dragon_fruit",
		"steps": [[25, 5000, 3], [150, 20000, 8], [750, 60000, 15]]},
	&"gold": {"text": "Earn %d gold", "record": &"gold_earned",
		"steps": [[500, 0, 1], [2500, 0, 2], [10000, 0, 4], [50000, 0, 10], [500000, 0, 15], [2000000, 0, 20], [5000000, 0, 30]]},
	&"orders": {"text": "Fill %d orders", "record": &"orders_filled", "from": &"order_board",
		"steps": [[3, 60, 0], [15, 200, 1], [50, 600, 3], [200, 10000, 8], [600, 40000, 15]]},
	&"dishes": {"text": "Cook %d dishes", "record": &"dishes_cooked", "from": &"kitchen",
		"steps": [[3, 80, 0], [20, 300, 1], [100, 1000, 4], [400, 20000, 10]]},
	&"zombies": {"text": "Grow %d zombies", "record": &"zombies_grown", "from": &"grave",
		"steps": [[3, 50, 0], [10, 150, 1], [30, 400, 2], [100, 1200, 5], [250, 15000, 10]]},
	&"mutants": {"text": "Grow %d mutated zombies", "record": &"mutants_grown", "from": &"grave",
		"steps": [[1, 50, 1], [3, 200, 1], [10, 600, 3]]},
	&"invasions": {"text": "Win %d invasions", "record": &"invasions_won", "from": &"grave",
		"steps": [[1, 50, 0], [10, 250, 2], [30, 700, 3], [100, 2000, 8], [300, 15000, 12], [800, 50000, 20]]},
	&"bosses": {"text": "Beat %d bosses", "record": &"bosses_beaten", "from": &"grave",
		"steps": [[1, 150, 1], [5, 400, 2], [25, 1500, 5], [150, 20000, 12]]},
	&"unhurt": {"text": "Win %d times with nobody knocked out", "record": &"unhurt_wins", "from": &"grave",
		"steps": [[1, 80, 0], [10, 300, 2], [30, 800, 4]]},
	&"shambos": {"text": "Win %d times with only Shambos", "record": &"shambo_wins", "from": &"grave",
		"steps": [[1, 100, 1], [5, 300, 2]]},
	&"moves": {"text": "Use %d special moves", "record": &"moves_used", "from": &"grave",
		"steps": [[10, 80, 0], [50, 250, 1], [250, 800, 3], [1500, 10000, 8]]},
	&"errands": {"text": "Finish %d errands", "record": &"errands_run", "from": &"errands",
		"steps": [[3, 5000, 1], [30, 20000, 5], [150, 60000, 15]]},
	&"presents": {"text": "Open %d daily presents", "record": &"presents_opened",
		"steps": [[3, 60, 0], [14, 250, 2], [60, 1000, 5], [180, 15000, 12], [365, 50000, 25]]},
}

## The least gold for an extra round, in crops.
const EXTRA_CROPS := 15
## Nobody gets this far. It keeps a broken save from asking for a number too large.
const MOST_EXTRA := 30

var _records: Records
## Steps already collected for each goal.
var _collected: Dictionary[StringName, int] = {}


func _init(records: Records) -> void:
	_records = records


func step(id: StringName) -> int:
	return _collected.get(id, 0)


## After the last step the number doubles again and again. 0 for the steps above.
func extra_round(id: StringName) -> int:
	return maxi(0, step(id) - ALL[id]["steps"].size() + 1)


## The number, gold and brains of the step the player works on. An extra round pays what
## the last step did, or as much as some of the best crop is worth.
func current(id: StringName) -> Array:
	var steps: Array = ALL[id]["steps"]
	var extra := extra_round(id)
	if extra == 0:
		return steps[step(id)]
	var last: Array = steps[-1]
	return [last[0] << extra, maxi(last[1], Rewards.crops_worth(EXTRA_CROPS)) if last[1] > 0 else 0, last[2]]


func title(id: StringName) -> String:
	var needed: int = current(id)[0]
	var text: String = ALL[id]["text"].replace("%d", "%s") % HudStyle.number(needed)
	if needed == 1:
		for plural: Array in [["1 mutated zombies", "a mutated zombie"], ["1 invasions", "an invasion"],
				["1 bosses", "a boss"], ["1 times", "once"]]:
			text = text.replace(plural[0], plural[1])
	return text


func count(id: StringName) -> int:
	var about := ALL[id]
	return mini(_records.crop_count(about["crop"]) if about.has("crop") else _records.count(about["record"]), current(id)[0])


func is_reached(id: StringName) -> bool:
	return count(id) >= current(id)[0]


func reached() -> Array[StringName]:
	var ids: Array[StringName] = []
	ids.assign(ALL.keys().filter(is_reached))
	return ids


## Reached goals come first, then those that are nearly there.
func sorted(level: int) -> Array[StringName]:
	var ids: Array[StringName] = []
	ids.assign(ALL.keys().filter(func(id: StringName) -> bool:
		return not ALL[id].has("from") or Unlocks.level_of(ALL[id]["from"]) <= level or count(id) > 0))
	var places: Dictionary[StringName, float] = {}
	for index in ids.size():
		var id := ids[index]
		var done: float = float(count(id)) / current(id)[0]
		places[id] = done - index * 0.0001
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return places[a] > places[b])
	return ids


## Marks the step as collected and returns it, or an empty array if it isn't reached.
func collect(id: StringName) -> Array:
	if not is_reached(id):
		return []
	var paid := current(id)
	_collected[id] = step(id) + 1
	return paid


func to_save() -> Dictionary:
	return {"goals": _collected}


func restore(data: Dictionary) -> void:
	var saved: Dictionary = data.get("goals", {})
	for id: String in saved:
		if ALL.has(id):
			_collected[StringName(id)] = clampi(int(saved[id]), 0, ALL[id]["steps"].size() + MOST_EXTRA)
