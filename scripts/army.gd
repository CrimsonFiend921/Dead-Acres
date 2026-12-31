class_name Army
extends RefCounted
## The player's zombies, and which kinds and mutations they have ever grown.

signal changed

var zombies: Array[Zombie] = []
## How many of each type, and of each mutation, the player has grown.
var grown: Dictionary[StringName, int] = {}
var mutated: Dictionary[StringName, int] = {}
## The mutations found on each type.
var _found: Dictionary[StringName, Array] = {}
## Brains for so many different mutations of one type.
const PRIZES: Dictionary[int, int] = {4: 3, 8: 5, 12: 8, 16: 20}
## How many farmhand seeds the player has bought. Each makes the next one dearer.
var seeds := 0
## How many zombies the farm has room for. The barn sets it.
var capacity := 8
## The size of the farm, which decides how many of each kind there can be.
var farm_size := Land.START
## How many of each kind still lie in their graves.
var buried: Dictionary[StringName, int] = {}


func is_full() -> bool:
	return zombies.size() >= capacity


## All zombies of this kind, with those that still lie in their graves.
func count(type: StringName) -> int:
	return buried.get(type, 0) + zombies.reduce(func(sum: int, zombie: Zombie) -> int: return sum + int(zombie.type == type), 0)


func most(type: StringName) -> int:
	return ZombieTypes.most(type, farm_size)


## Whether the farm has room for one more of this kind. Nobody loses one they have already.
func has_room_for(type: StringName) -> bool:
	return count(type) < most(type)


func found(type: StringName) -> Array:
	return _found.get(type, [])


## How many mutations the next prize takes, or 0 after the last.
static func next_prize(so_far: int) -> int:
	for count in PRIZES:
		if count > so_far:
			return count
	return 0


## Adds how this zombie turned out to the collection. Returns the brains it wins.
func collect(zombie: Zombie) -> int:
	if zombie.mutation.is_empty() or zombie.mutation in found(zombie.type):
		return 0
	_found[zombie.type] = found(zombie.type) + [zombie.mutation]
	return PRIZES.get(_found[zombie.type].size(), 0)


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
		"grown": grown, "mutated": mutated, "farmhand_seeds": seeds, "collection": _found,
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
	var saved_finds: Dictionary = data.get("collection", {})
	for id: String in saved_finds:
		if ZombieTypes.ALL.has(id):
			_found[StringName(id)] = saved_finds[id].filter(func(crop: String) -> bool: return ZombieTypes.MUTATIONS.has(crop)) \
				.map(func(crop: String) -> StringName: return StringName(crop))
	# Those who rose before there was a collection count too.
	for zombie in zombies:
		collect(zombie)
	seeds = maxi(0, int(data.get("farmhand_seeds", 0)))
	changed.emit()
