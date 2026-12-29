class_name Weather
extends RefCounted
## The weather, which changes every few hours. It follows from the time alone, so
## nothing has to be saved, and it is the same after closing the game.

const CLEAR := &"clear"
const RAIN := &"rain"
const SNOW := &"snow"
const FOG := &"fog"

const SLOT_SECONDS := 2 * 3600.0
## How likely rain and fog are. The rest of the time it is clear.
const RAIN_CHANCE := 0.25
const FOG_CHANCE := 0.12
## The part of its time a crop skips when it gets wet. Once for each crop.
const RAIN_BOOST := 0.1
## Corpses buried in the fog take this part of the time.
const FOG_TIME := 0.85

const TEXTS: Dictionary[StringName, String] = {
	RAIN: "It's raining! Growing crops ripen 10% sooner.",
	SNOW: "It's snowing! Growing crops ripen 10% sooner.",
	FOG: "Spooky fog! Zombies you bury now rise 15% sooner.",
}

## For tests: this weather, whatever the time is.
static var forced: StringName = &""


static func now() -> StringName:
	return at(Time.get_unix_time_from_system())


static func at(time: float) -> StringName:
	if not forced.is_empty():
		return forced
	var luck := RandomNumberGenerator.new()
	luck.seed = hash(floori(time / SLOT_SECONDS))
	var drawn := luck.randf()
	if drawn < RAIN_CHANCE:
		return SNOW if Seasons.at(time) == &"winter" else RAIN
	return FOG if drawn < RAIN_CHANCE + FOG_CHANCE else CLEAR


## Rain or snow.
static func is_wet() -> bool:
	return now() in [RAIN, SNOW]


## Until the weather may change.
static func seconds_left() -> int:
	return ceili(SLOT_SECONDS - fposmod(Time.get_unix_time_from_system(), SLOT_SECONDS))


static func picture(weather: StringName) -> Texture2D:
	return load("res://assets/standins/weather/%s.svg" % weather)
