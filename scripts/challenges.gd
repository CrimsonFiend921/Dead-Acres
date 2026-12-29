class_name Challenges
extends RefCounted
## Three small tasks for every day, picked from what the farm can do by now. Each
## pays gold and XP, and all three together pay a bonus. Missing a day loses nothing.

const COUNT := 3
const FROM_LEVEL := 4
## `text` has room for the number. `record` is what Records counts, or CROP.
const KINDS: Dictionary[StringName, Dictionary] = {
	&"harvest": {"text": "Harvest %d crops", "record": &"crops_harvested"},
	&"crop": {"text": "%s: harvest %d"},
	&"gold": {"text": "Earn %d gold", "record": &"gold_earned"},
	&"water": {"text": "Water %d crops", "record": &"crops_watered"},
	&"orders": {"text": "Fill %d orders", "record": &"orders_filled"},
	&"dishes": {"text": "Cook %d dishes", "record": &"dishes_cooked"},
	&"zombies": {"text": "Grow %d zombies", "record": &"zombies_grown"},
	&"invasions": {"text": "Win %d invasions", "record": &"invasions_won"},
	&"moves": {"text": "Use %d special moves", "record": &"moves_used"},
}
## The part of the XP to the next level that one task pays. The bonus is as much as
## all three.
const XP_PART := 0.015
const LEAST_XP := 5
const LATE_LEVEL := 40

## The day of these tasks, like "2026-12-28".
var day := ""
## Each holds "kind", "crop", "needs", "from" (the record when it began), "gold",
## "xp" and "is_paid".
var tasks: Array[Dictionary] = []
var is_bonus_paid := false

var _records: Records


func _init(records: Records) -> void:
	_records = records


## Whether it is time for new tasks. Turning the clock back gives none.
func is_due(level: int) -> bool:
	return Unlocks.has(level, FROM_LEVEL) and DailyReward.today() > day


## `kinds` are the ones that the farm can do, and `crops` those it can plant.
func renew(level: int, kinds: Array[StringName], crops: Array[StringName]) -> void:
	day = DailyReward.today()
	is_bonus_paid = false
	tasks.clear()
	kinds = kinds.duplicate()
	kinds.shuffle()
	for kind in kinds.slice(0, COUNT):
		var crop: StringName = crops.pick_random() if kind == &"crop" else &""
		tasks.append({"kind": kind, "crop": crop, "needs": _needs(kind, crop, level), "from": _now(kind, crop),
			"gold": 20 + 15 * level, "xp": maxi(LEAST_XP, roundi(Experience.to_next(mini(level, Experience.MAX_LEVEL - 1)) * XP_PART)),
			"is_paid": false})


func title(index: int) -> String:
	var task := tasks[index]
	var text: String = KINDS[task["kind"]]["text"]
	return text % [Farm.CROPS[task["crop"]], task["needs"]] if task["kind"] == &"crop" else text.replace("%d", "%s") % HudStyle.number(task["needs"])


func count(index: int) -> int:
	var task := tasks[index]
	return task["needs"] if task["is_paid"] else clampi(_now(task["kind"], task["crop"]) - task["from"], 0, task["needs"])


func is_done(index: int) -> bool:
	return count(index) >= tasks[index]["needs"]


func done() -> int:
	return range(tasks.size()).filter(is_done).size()


## How many rewards wait to be collected.
func waiting() -> int:
	var unpaid := range(tasks.size()).filter(func(index: int) -> bool: return is_done(index) and not tasks[index]["is_paid"]).size()
	return unpaid + int(is_bonus_waiting())


func is_bonus_waiting() -> bool:
	return not tasks.is_empty() and done() == tasks.size() and not is_bonus_paid


## The gold, brains and XP for finishing all of them.
func bonus(level: int) -> Dictionary:
	var gold := 0
	var xp := 0
	for task in tasks:
		gold += task["gold"]
		xp += task["xp"]
	return {"gold": gold, "xp": xp, "brains": 2 if level >= LATE_LEVEL else 1}


func _now(kind: StringName, crop: StringName) -> int:
	return _records.crop_count(crop) if kind == &"crop" else _records.count(KINDS[kind]["record"])


static func _needs(kind: StringName, crop: StringName, level: int) -> int:
	match kind:
		&"harvest":
			return clampi(10 + level * 2, 15, 60)
		&"crop":
			var seconds: float = Farm.GROW_SECONDS[crop]
			return 20 if seconds <= 300.0 else 12 if seconds <= 2700.0 else 8 if seconds <= 7200.0 else 5
		&"gold":
			return mini(level, 40) * 100
		&"water":
			return clampi(5 + level, 8, 20)
		&"moves":
			return 5
	return 2


func to_save() -> Dictionary:
	return {"challenges": {"day": day, "tasks": tasks, "bonus": is_bonus_paid}}


func restore(data: Dictionary) -> void:
	var saved: Dictionary = data.get("challenges", {})
	day = saved.get("day", "")
	is_bonus_paid = saved.get("bonus", false)
	tasks.clear()
	for task: Dictionary in saved.get("tasks", []):
		var crop := StringName(task["crop"])
		if KINDS.has(task["kind"]) and (crop.is_empty() or Farm.CROPS.has(crop)):
			tasks.append({"kind": StringName(task["kind"]), "crop": crop, "needs": int(task["needs"]), "from": int(task["from"]),
				"gold": int(task["gold"]), "xp": int(task["xp"]), "is_paid": bool(task["is_paid"])})
