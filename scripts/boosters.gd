class_name Boosters
extends RefCounted
## Boosters help for half an hour by the clock, and cost gold or brains that the
## player earned in the game, never real money. One of the same kind adds its time.

signal changed

const SECONDS := 30 * 60.0
## Never more of one kind than this ahead.
const MOST_SECONDS := 4 * SECONDS
const XP := &"double_xp"
const GROWTH := &"fast_crops"
const HANDS := &"quick_hands"
const PRICES := &"good_prices"
const ENERGY := &"full_energy"
## Prices in gold go up with the player's level.
const ALL: Dictionary[StringName, Dictionary] = {
	XP: {"title": "Double XP", "text": "Everything you do gives twice the XP for 30 minutes.", "brains": 3},
	PRICES: {"title": "Good prices", "text": "Your crops sell for 50% more gold for 30 minutes.", "brains": 3},
	ENERGY: {"title": "Full energy", "text": "Your zombies have all of their energy back right away.", "brains": 2},
	GROWTH: {"title": "Fast crops", "text": "Crops you plant in the next 30 minutes grow twice as fast.", "gold": 100},
	HANDS: {"title": "Quick hands", "text": "Your farmer walks and works twice as fast for 30 minutes.", "gold": 60},
}

const XP_TIMES := 2
const PRICE_TIMES := 1.5
const GROW_TIME := 0.5
const HANDS_TIMES := 2.0

## When each one that was bought runs out, in Unix time.
var _until: Dictionary[StringName, float] = {}


static func picture(id: StringName) -> Texture2D:
	return Sprites.texture("boosters/%s.png" % id)


static func in_brains(id: StringName) -> bool:
	return ALL[id].has("brains")


static func price(id: StringName, level: int) -> int:
	return ALL[id]["brains"] if in_brains(id) else ALL[id]["gold"] * level


func seconds_left(id: StringName) -> float:
	return maxf(0.0, _until.get(id, 0.0) - Time.get_unix_time_from_system())


func is_on(id: StringName) -> bool:
	return seconds_left(id) > 0.0


## Whether another one still fits on top of what is left.
func has_room(id: StringName) -> bool:
	return seconds_left(id) + SECONDS <= MOST_SECONDS


func start(id: StringName) -> void:
	_until[id] = Time.get_unix_time_from_system() + seconds_left(id) + SECONDS
	changed.emit()


## The ones that help right now.
func running() -> Array[StringName]:
	return _until.keys().filter(is_on)


func to_save() -> Dictionary:
	return {"boosters": _until}


## A clock that was set back must not make a booster last for days.
func restore(data: Dictionary) -> void:
	_until.clear()
	var saved: Dictionary = data.get("boosters", {})
	for id: String in saved:
		if ALL.has(StringName(id)):
			_until[StringName(id)] = minf(float(saved[id]), Time.get_unix_time_from_system() + MOST_SECONDS)
	changed.emit()
