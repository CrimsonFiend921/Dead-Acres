class_name Rival
extends RefCounted
## The neighbor's farm that zombies invade. It gets better guarded after every
## win. All starting values, to tune by playing.

const TITLE := "Old Pete's farm"
const MOST_HANDS := 10
## Every third farmhand stays back and throws tomatoes.
const THROWER_EVERY := 3

const HAND: Dictionary = {"health": 42, "damage": 7, "speed": 0.8, "pause": 1.1, "reach": 1.15}
const THROWER: Dictionary = {"health": 30, "damage": 6, "speed": 0.7, "pause": 1.7, "reach": 3.4}
## Health and damage grow by this much with every win.
const HEALTH_STEP := 0.14
const DAMAGE_STEP := 0.09
## After this many wins it stays as hard as it is.
const MOST_WINS := 20
## Gold for getting some farmhands even in a lost invasion.
const CONSOLATION := 4


static func hands(wins: int) -> int:
	@warning_ignore("integer_division")
	return mini(3 + (wins + 1) / 2, MOST_HANDS)


## The stats of the farmhand who comes out at `index`.
static func stats(index: int, wins: int) -> Dictionary:
	wins = mini(wins, MOST_WINS)
	var result := (THROWER if is_thrower(index) else HAND).duplicate()
	result["health"] *= 1.0 + HEALTH_STEP * wins
	result["damage"] *= 1.0 + DAMAGE_STEP * wins
	return result


static func is_thrower(index: int) -> bool:
	return index % THROWER_EVERY == THROWER_EVERY - 1


static func gold(wins: int) -> int:
	return 60 + 20 * mini(wins, MOST_WINS)


@warning_ignore("integer_division")
static func brains(wins: int) -> int:
	return 1 + mini(wins, MOST_WINS) / 5


static func xp(wins: int) -> int:
	return 15 + 5 * mini(wins, MOST_WINS)
