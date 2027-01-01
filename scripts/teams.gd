class_name Teams
extends RefCounted
## Zombies that are stronger together. Everyone in the line gains from every team
## that is complete, so a longer line can hold more than one. One of each of the seven kinds
## completes them all but the triplets, which is why each of them adds only a little.

## `kinds` are the zombies of a team, one of each. The rest are the changes: more
## than 1 is better, except for "pause" between two hits and "armor" against harm.
const ALL: Dictionary[StringName, Dictionary] = {
	&"triplets": {"title": "Triplets", "text": "With three of one kind, everyone hits 10% faster", "same": 3, "pause": 0.9},
	&"salad": {"title": "Early Birds", "text": "Everyone has 10% more health", "kinds": [&"shambo", &"drizzle", &"pip"], "health": 1.1},
	&"night": {"title": "Night Shift", "text": "Special moves are ready 30% sooner", "kinds": [&"shambo", &"drizzle", &"mort"], "charge": 1.43},
	&"field": {"title": "Field Crew", "text": "Everyone is 10% stronger", "kinds": [&"shambo", &"pip", &"brutus"], "damage": 1.1},
	&"wreckers": {"title": "Wrecking Crew", "text": "Everyone is 15% stronger", "kinds": [&"drizzle", &"brutus", &"farmhand"], "damage": 1.15},
	&"roots": {"title": "Green Thumbs", "text": "Everyone takes 10% less harm", "kinds": [&"pip", &"mort", &"sprig"], "armor": 0.9},
	&"sunrise": {"title": "Old Guard", "text": "Everyone has 15% more health", "kinds": [&"brutus", &"farmhand", &"sprig"], "health": 1.15},
	&"parade": {"title": "Big Parade", "text": "With all seven kinds, everyone is 15% stronger", "different": 7, "damage": 1.15},
}


## The kinds somebody has to have for this team, or none if any will do.
static func kinds(id: StringName) -> Array:
	return ZombieTypes.ALL.keys() if ALL[id].has("different") else ALL[id].get("kinds", [])


## The teams that are complete in this line.
static func in_line(line: Array[Zombie]) -> Array[StringName]:
	var complete: Array[StringName] = []
	complete.assign(ALL.keys().filter(func(id: StringName) -> bool: return is_complete(id, line)))
	return complete


static func is_complete(id: StringName, line: Array[Zombie]) -> bool:
	var counts := _count_kinds(line)
	var team := ALL[id]
	if team.has("same"):
		return counts.values().any(func(count: int) -> bool: return count >= team["same"])
	if team.has("different"):
		return counts.size() >= team["different"]
	return team["kinds"].all(func(kind: StringName) -> bool: return counts.has(kind))


## What all of these teams change about "health", "damage", "pause", "armor" or "charge".
static func effect(teams: Array[StringName], stat: String) -> float:
	var product := 1.0
	for id in teams:
		product *= ALL[id].get(stat, 1.0)
	return product


## The members to send for this team, or none if someone is missing.
static func pick(id: StringName, army: Array[Zombie]) -> Array[Zombie]:
	var fit := army.filter(func(zombie: Zombie) -> bool: return not zombie.is_out())
	# The strongest of each kind go.
	fit.sort_custom(func(a: Zombie, b: Zombie) -> bool: return a.stat("damage") * a.stat("health") > b.stat("damage") * b.stat("health"))
	var team := ALL[id]
	var picked: Array[Zombie] = []
	if team.has("same"):
		for zombie: Zombie in fit:
			var kin := fit.filter(func(other: Zombie) -> bool: return other.type == zombie.type)
			if kin.size() >= team["same"]:
				picked.assign(kin.slice(0, team["same"]))
				return picked
		return picked
	var kinds: Array = team.get("kinds", ZombieTypes.ALL.keys())
	for kind: StringName in kinds:
		for zombie: Zombie in fit:
			if zombie.type == kind and picked.size() < team.get("different", kinds.size()):
				picked.append(zombie)
				break
	if picked.size() < team.get("different", kinds.size()):
		picked.clear()
	return picked


static func _count_kinds(line: Array[Zombie]) -> Dictionary[StringName, int]:
	var counts: Dictionary[StringName, int] = {}
	for zombie in line:
		counts[zombie.type] = counts.get(zombie.type, 0) + 1
	return counts
