class_name Raid
extends Invasion
## The neighbors strike back: guards from one of their farms come to the player's,
## and the zombies drive them off. The player loses nothing if they don't.

## The view of the player's own farm, for RivalYard.
const HOME := &"home"
## The guards are weaker away from home, and leave the farmer there.
const STRENGTH := 0.85
## A sentry fence keeps this many of them out.
const SCARED_OFF := 2
const FEWEST := 2
## What the same number of wins pays on their own farm, times this.
const PAY := 0.5

var has_fence := false


func _init(defenders: Array[Zombie], from: StringName, won_before: int, fenced: bool, barn_level: int) -> void:
	super(defenders, from, won_before)
	has_fence = fenced
	_yard.rival = HOME
	_yard.barn_level = barn_level


static func gold(from: StringName, won_before: int) -> int:
	return roundi(Rival.gold(from, won_before) * PAY)


static func xp(from: StringName, won_before: int) -> int:
	return roundi(Rival.xp(from, won_before) * PAY)


static func raiders(from: StringName, won_before: int, fenced: bool) -> int:
	return maxi(FEWEST, Rival.hands(from, won_before) - (1 if Rival.ALL[from].has("boss") else 0) - (SCARED_OFF if fenced else 0))


func _headline() -> String:
	return "Defend your farm!"


func _guards() -> int:
	return raiders(rival, wins, has_fence)


func _make_guard(index: int) -> Fighter:
	var stats: Dictionary = (Rival.THROWER if Rival.is_thrower(rival, index) else Rival.HAND).duplicate()
	var power := Rival.strength(rival, wins)
	stats["health"] *= power.x * STRENGTH
	stats["damage"] *= power.y * STRENGTH
	return _dressed_guard(stats, index, false, Rival.is_thrower(rival, index))
