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
const PRIZES: Dictionary[int, int] = {4: 4, 8: 8, 12: 14, 16: 16}
## All of them win these brains, and a marble statue of that zombie, see Structure.
const STATUE := "statue_%s"
const STATUE_BRAINS := 50
## The types whose statue was handed over.
var honored: Array[StringName] = []
## How many zombies the farm has room for. The barn sets it.
var capacity := 8
## The size of the farm, which decides how many of each kind there can be.
var farm_size := Land.START
## The player's level, which decides how many farmhands there can be.
var level := 1
## How many of each kind still lie in their graves.
var buried: Dictionary[StringName, int] = {}


func is_full() -> bool:
	return zombies.size() >= capacity


## All zombies of this kind, with those that still lie in their graves.
func count(type: StringName) -> int:
	return buried.get(type, 0) + zombies.reduce(func(sum: int, zombie: Zombie) -> int: return sum + int(zombie.type == type), 0)


func most(type: StringName) -> int:
	return ZombieTypes.most(type, farm_size, level)


## What one more of this kind costs.
func price(type: StringName) -> int:
	return ZombieTypes.price(type, count(type))


## Whether the farm has room for one more of this kind. Nobody loses one they have already.
func has_room_for(type: StringName) -> bool:
	return count(type) < most(type)


func found(type: StringName) -> Array:
	return _found.get(type, [])


## The same for all kinds together.
func found_in_all() -> int:
	return _found.values().reduce(func(sum: int, crops: Array) -> int: return sum + crops.size(), 0)


## How many mutations the next prize takes, or 0 after the last.
static func next_prize(so_far: int) -> int:
	for count in PRIZES:
		if count > so_far:
			return count
	return 0


func has_all(type: StringName) -> bool:
	return found(type).size() == ZombieTypes.MUTATIONS.size()


## A type whose statue the player has earned but not seen yet, or empty.
func next_honor() -> StringName:
	for type in ZombieTypes.ALL:
		if has_all(type) and type not in honored:
			return type
	return &""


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


## Is a zombie that this crop changed awake and helping? Some do more than the job of their kind.
func has_crop_helper(crop: StringName) -> bool:
	return zombies.any(func(zombie: Zombie) -> bool:
		return zombie.mutation == crop and zombie.is_helping and not zombie.is_out() and not zombie.is_away)


func to_save() -> Dictionary:
	return {
		"army": zombies.map(func(zombie: Zombie) -> Dictionary: return zombie.to_save()),
		"grown": grown, "mutated": mutated, "collection": _found, "statues": honored,
	}


func restore(data: Dictionary) -> void:
	zombies.clear()
	grown.clear()
	_found.clear()
	honored.clear()
	for id: String in data.get("statues", []):
		if ZombieTypes.ALL.has(id):
			honored.append(StringName(id))
	for saved: Dictionary in data.get("army", []):
		var zombie := Zombie.from_save(saved)
		if zombie:
			zombies.append(zombie)
	for id: String in data.get("grown", {}):
		var type := Zombie.kind_now(id)
		if not type.is_empty():
			grown[type] = grown.get(type, 0) + int(data["grown"][id])
	for id: String in data.get("mutated", {}):
		if ZombieTypes.MUTATIONS.has(id):
			mutated[StringName(id)] = int(data["mutated"][id])
	var saved_finds: Dictionary = data.get("collection", {})
	for id: String in saved_finds:
		var type := Zombie.kind_now(id)
		if type.is_empty():
			continue
		for crop: String in saved_finds[id]:
			if ZombieTypes.MUTATIONS.has(crop) and StringName(crop) not in found(type):
				_found[type] = found(type) + [StringName(crop)]
	# Those who rose before there was a collection count too.
	for zombie in zombies:
		collect(zombie)
		if not zombie.mutation.is_empty() and not mutated.has(zombie.mutation):
			mutated[zombie.mutation] = 1
	changed.emit()
