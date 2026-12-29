class_name Daylight
extends RefCounted
## Day and night on the farm, by the clock of the phone. Graves grow faster in
## the dark.

const DUSK_HOUR := 18.0
const DAWN_HOUR := 5.0
## How long it takes to get dark, or light again, in hours.
const FADE_HOURS := 1.0
## Not very dark, so that everything stays easy to see.
const NIGHT_COLOR := Color(0.78, 0.84, 1.0)
const DUSK_COLOR := Color(1.0, 0.8, 0.68)
## Graves get this much more done in the dark.
const NIGHT_BOOST := 0.25

const HOUR := 3600.0
const DAY := 24 * HOUR

## The tests set the hour of the day with this. Below 0 the clock decides.
static var forced_hour := -1.0


static func is_night(at := Time.get_unix_time_from_system()) -> bool:
	var hour := _hour(at)
	return hour >= DUSK_HOUR or hour < DAWN_HOUR


## How dark it is, from 0 by day to 1 at night.
static func darkness(at := Time.get_unix_time_from_system()) -> float:
	var hour := _hour(at)
	if hour >= DUSK_HOUR:
		return minf((hour - DUSK_HOUR) / FADE_HOURS, 1.0)
	if hour < DAWN_HOUR:
		return minf((DAWN_HOUR - hour) / FADE_HOURS, 1.0)
	return 0.0


## The light over the farm: white by day, blue at night.
static func color(at := Time.get_unix_time_from_system()) -> Color:
	var dark := darkness(at)
	if dark < 0.5:
		return Color.WHITE.lerp(DUSK_COLOR, dark * 2.0)
	return DUSK_COLOR.lerp(NIGHT_COLOR, dark * 2.0 - 1.0)


## When a corpse buried at `from` rises, if it takes `seconds` by day.
static func rises_at(from: float, seconds: float) -> float:
	var early := from + seconds / (1.0 + NIGHT_BOOST)
	var late := from + seconds
	for step in 40:
		var middle := (early + late) / 2.0
		if middle - from + NIGHT_BOOST * night_seconds(from, middle) < seconds:
			early = middle
		else:
			late = middle
	return late


## How much of the time between two moments was dark.
static func night_seconds(from: float, to: float) -> float:
	var total := 0.0
	var midnight := from - _local(from)
	while midnight < to:
		total += _overlap(from, to, midnight, midnight + DAWN_HOUR * HOUR)
		total += _overlap(from, to, midnight + DUSK_HOUR * HOUR, midnight + DAY)
		midnight += DAY
	return total


static func _overlap(from: float, to: float, start: float, end: float) -> float:
	return maxf(0.0, minf(to, end) - maxf(from, start))


static func _hour(at: float) -> float:
	return forced_hour if forced_hour >= 0.0 else _local(at) / HOUR


## Seconds since midnight where the player is.
static func _local(at: float) -> float:
	return fposmod(at + Time.get_time_zone_from_system()["bias"] * 60.0, DAY)
