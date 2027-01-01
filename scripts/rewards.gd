class_name Rewards
extends RefCounted
## What orders, loot, the sentry fence and the daily presents pay grows with the farm,
## so that they never turn into small change. The measure is the best crop that the
## player can plant.

## With a best crop of this price, loot is what Rival says. Potatoes are.
const PLAIN_PRICE := 32.0

## The player's level. The farm sets it.
static var level := 1


## The crops that can be planted by now, the dearest first. A season's own crop only
## counts if asked for, because it is gone after a while.
static func best_crops(with_season := false) -> Array[StringName]:
	var crops: Array[StringName] = []
	crops.assign(Prices.CROPS.keys().filter(func(id: StringName) -> bool:
		return Unlocks.level_of(id) <= level and not Prices.RARE.has(id) \
				and (Seasons.sells(id) if with_season else not Seasons.CROPS.values().has(id))))
	crops.sort_custom(func(a: StringName, b: StringName) -> bool: return Prices.CROPS[a] > Prices.CROPS[b])
	return crops


## As much gold as this many of the best crop are worth.
static func crops_worth(count: int) -> int:
	return count * Prices.CROPS[best_crops()[0]]


## How many times the usual gold an invasion brings. It grows slower than the crops,
## because zombies can go several times a day.
static func loot() -> float:
	return maxf(1.0, sqrt(crops_worth(1) / PLAIN_PRICE))
