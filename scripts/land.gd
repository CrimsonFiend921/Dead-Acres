class_name Land
extends RefCounted
## How large the farm can get, and what every step costs. The steps are bought in the
## Upgrade menu. The levels they open at are in Unlocks, as "land_12" and so on.

const START := 5
## The price of every size after the first one. From 10 x 10 on, a step adds two
## columns and two rows.
const PRICES: Dictionary[int, int] = {
	6: 100, 7: 300, 8: 800, 9: 5000, 10: 15000,
	12: 50000, 14: 120000, 16: 250000, 18: 450000, 20: 700000, 22: 1000000,
	24: 1400000, 26: 1900000, 28: 2500000, 30: 3200000, 32: 4000000,
}
const MOST := 32
## A farm of this size fills the width of the screen. Things keep their size on the screen
## however much land there is, so on a larger farm the player looks around.
const FIT_SIZE := 8
## Larger farms than this bring in more than a barn holds, so every step after it
## comes with room for so many more crops.
const FIRST_ROOM := 10
const ROOM := 50


static func sizes() -> Array[int]:
	return PRICES.keys()


## The size after this one, or 0 for the largest farm.
static func after(size: int) -> int:
	for next in PRICES:
		if next > size:
			return next
	return 0


## How many times the land grew to reach this size.
static func steps(size: int) -> int:
	return PRICES.keys().filter(func(step: int) -> bool: return step <= size).size()


static func price(size: int) -> int:
	return PRICES.get(size, 0)


static func id_of(size: int) -> StringName:
	return StringName("land_%d" % size)


static func is_land(id: StringName) -> bool:
	return String(id).begins_with("land_")


static func level_of(size: int) -> int:
	return Unlocks.level_of(id_of(size))


## "12 x 12"
static func title(size: int) -> String:
	return "%d x %d" % [size, size]


## How many more crops the barn holds on a farm of this size.
static func room(size: int) -> int:
	return PRICES.keys().filter(func(step: int) -> bool: return step > FIRST_ROOM and step <= size).size() * ROOM


## What the player gets by going from one size to the next.
static func about(from: int, to: int) -> String:
	var words := "Room for %d more plots or buildings." % (to * to - from * from)
	var kinds := ZombieTypes.ALL.keys().filter(func(type: StringName) -> bool: return not Secret.is_hidden(type, Rewards.level) and ZombieTypes.most(type, to, Rewards.level) > ZombieTypes.most(type, from, Rewards.level)).size()
	words += "\nYou can keep more of %d kinds of zombies." % kinds
	return words if room(to) == room(from) else words + "\nYour barn holds %d more crops." % (room(to) - room(from))
