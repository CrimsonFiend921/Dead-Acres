class_name Orders
extends RefCounted
## Orders from the neighbors: a mix of crops for more gold than the Store pays,
## and some XP. Orders never run out of time.

signal changed

const COUNT := 3
## A filled order makes room for a new one after this long.
const NEXT_SECONDS := 3600.0
## Compared with selling the same crops from the barn.
const PAY := 1.5
## Compared with the XP for harvesting them.
const XP := 0.5
## Orders ask for some of this many of the best crops.
const KINDS := 5
## From level 20 on they are twice as large, from 30 on three times, and so on.
const LEVELS_PER_SIZE := 10.0
const MOST_SIZE := 5
const NEIGHBORS: Array[String] = [
	"Granny Moss", "Old Pete", "Miss Pickle", "Cousin Gus", "The Hobbles", "Farmer Finch", "Aunt Bramble",
]

## Each one holds "from", "wants" (crop id to amount), "gold", "xp" and
## "opens_at", the Unix time from which the player can see it.
var list: Array[Dictionary] = []


## Fills empty places on the board, so a new farm starts with three orders.
func fill_board(level: int) -> void:
	while list.size() < COUNT:
		list.append(_make(level, 0.0))
	changed.emit()


func is_open(index: int) -> bool:
	return list[index]["opens_at"] <= Time.get_unix_time_from_system()


func seconds_left(index: int) -> int:
	return maxi(0, ceili(list[index]["opens_at"] - Time.get_unix_time_from_system()))


static func can_fill(order: Dictionary, barn: Barn) -> bool:
	if barn == null:
		return false
	for id: StringName in order["wants"]:
		if barn.crops.get(id, 0) < order["wants"][id]:
			return false
	return true


## Every crop the open orders ask for.
func wanted() -> Dictionary[StringName, int]:
	var total: Dictionary[StringName, int] = {}
	for index in list.size():
		if is_open(index):
			for id: StringName in list[index]["wants"]:
				total[id] = total.get(id, 0) + list[index]["wants"][id]
	return total


## The next order appears in place of a filled one, an hour later.
func finish(index: int, level: int) -> void:
	list[index] = _make(level, Time.get_unix_time_from_system() + NEXT_SECONDS)
	changed.emit()


func swap(index: int, level: int) -> void:
	list[index] = _make(level, 0.0)
	changed.emit()


func to_save() -> Dictionary:
	return {"orders": list}


func restore(data: Dictionary) -> void:
	list.clear()
	for saved: Dictionary in data.get("orders", []):
		var wants: Dictionary[StringName, int] = {}
		for id: String in saved["wants"]:
			if Prices.CROPS.has(id):
				wants[StringName(id)] = int(saved["wants"][id])
		if wants.is_empty() or list.size() == COUNT:
			continue
		# A clock that was set back must not hold an order for days.
		var latest := Time.get_unix_time_from_system() + NEXT_SECONDS
		list.append({
			"from": saved["from"], "wants": wants, "gold": int(saved["gold"]),
			"xp": int(saved["xp"]), "opens_at": minf(saved["opens_at"], latest),
		})


## How many times the usual amount the neighbors want.
static func size_at(level: int) -> int:
	return clampi(floori(level / LEVELS_PER_SIZE), 1, MOST_SIZE)


func _make(level: int, opens_at: float) -> Dictionary:
	var kinds := Rewards.best_crops(true).slice(0, KINDS)
	kinds.shuffle()
	var size := size_at(level)
	var wants: Dictionary[StringName, int] = {}
	var gold := 0
	var xp := 0
	for id: StringName in kinds.slice(0, randi_range(1, 3 if level >= 6 else 2)):
		# Fewer of the slow crops.
		var most := 8 if Prices.CROPS[id] < 15 else 4
		var few := randi_range(2, most)
		wants[id] = few * size
		gold += wants[id] * Prices.CROPS[id]
		# Only the gold grows with the size, so that nobody runs through the levels.
		xp += few * Experience.CROPS[id]
	var others := NEIGHBORS.filter(func(who: String) -> bool:
		return not list.any(func(order: Dictionary) -> bool: return order["from"] == who))
	return {
		"from": others.pick_random(), "wants": wants, "gold": ceili(gold * PAY),
		"xp": ceili(xp * XP), "opens_at": opens_at,
	}
