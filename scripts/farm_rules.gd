class_name FarmRules
extends RefCounted
## A harder rule that the player can choose when a new farm begins, see NewFarm. It lasts as
## long as that farm, and brings a second gift from the moon.

## `growth` is for how long crops take, `seeds` for what they cost, and `guards` for how
## tough and strong the neighbors' people are.
const ALL: Dictionary[StringName, Dictionary] = {
	&"cold": {"title": "Cold soil", "text": "Crops take 25% longer to grow", "growth": 1.25},
	&"dear": {"title": "Dear seeds", "text": "Seeds cost twice as much", "seeds": 2.0},
	&"guards": {"title": "Tough neighbors", "text": "Guards are 30% tougher and stronger", "guards": 1.3},
}

## The rule on this farm, or empty.
static var now: StringName = &""


static func effect(id: String) -> float:
	return ALL[now].get(id, 1.0) if ALL.has(now) else 1.0


static func to_save() -> Dictionary:
	return {"farm_rule": now}


static func restore(data: Dictionary) -> void:
	now = StringName(data.get("farm_rule", ""))
	if not ALL.has(now):
		now = &""
