class_name Army
extends RefCounted
## The player's zombies, and which kinds and mutations they have ever grown.

signal changed

var zombies: Array[Zombie] = []
## How many of each type, and of each mutation, the player has grown.
var grown: Dictionary[StringName, int] = {}
var mutated: Dictionary[StringName, int] = {}
## How many farmhand seeds the player has bought. Each makes the next one dearer.
var seeds := 0
## How many zombies the farm has room for. The barn sets it.
var capacity := 8


func is_full() -> bool:
	return zombies.size() >= capacity


## Returns true if this is the first zombie of its type.
func add(zombie: Zombie) -> bool:
	zombies.append(zombie)
	grown[zombie.type] = grown.get(zombie.type, 0) + 1
	if not zombie.mutation.is_empty():
		mutated[zombie.mutation] = mutated.get(zombie.mutation, 0) + 1
	changed.emit()
	return grown[zombie.type] == 1


func remove(zombie: Zombie) -> void:
	zombies.erase(zombie)
	changed.emit()


## Is a zombie of this type awake and helping on the farm?
func has_helper(type: StringName) -> bool:
	return zombies.any(func(zombie: Zombie) -> bool:
		return zombie.type == type and zombie.is_helping and not zombie.is_out() and not zombie.is_away)


func to_save() -> Dictionary:
	return {
		"army": zombies.map(func(zombie: Zombie) -> Dictionary: return zombie.to_save()),
		"grown": grown, "mutated": mutated, "farmhand_seeds": seeds,
	}


func restore(data: Dictionary) -> void:
	zombies.clear()
	for saved: Dictionary in data.get("army", []):
		var zombie := Zombie.from_save(saved)
		if zombie:
			zombies.append(zombie)
	for id: String in data.get("grown", {}):
		if ZombieTypes.ALL.has(id):
			grown[StringName(id)] = int(data["grown"][id])
	for id: String in data.get("mutated", {}):
		if ZombieTypes.MUTATIONS.has(id):
			mutated[StringName(id)] = int(data["mutated"][id])
	seeds = maxi(0, int(data.get("farmhand_seeds", 0)))
	changed.emit()
