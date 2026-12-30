class_name Daylight
extends RefCounted
## Day and night on the farm, by the clock of the phone. Graves grow faster in
## the dark.

const DUSK_HOUR := 18.0
const DAWN_HOUR := 5.0
## How long it takes to get dark, or light again, in hours.
const FADE_HOURS := 1.5
## Not very dark, so that everything stays easy to see.
const NIGHT_COLOR := Color(0.78, 0.84, 1.0)
## The color of the light through the day, by the hour: a pink dawn, a clear
## noon, a golden evening and a red dusk.
const THINGS: Dictionary[float, Color] = {
	0.0: NIGHT_COLOR,
	3.5: NIGHT_COLOR,
	4.5: Color(1.0, 0.84, 0.86),
	6.5: Color(1.0, 0.95, 0.88),
	8.0: Color.WHITE,
	16.0: Color.WHITE,
	17.5: Color(1.0, 0.9, 0.74),
	18.5: Color(1.0, 0.78, 0.68),
	19.5: NIGHT_COLOR,
	24.0: NIGHT_COLOR,
}
const LAND: Dictionary[float, Color] = {
	0.0: Color(0.6, 0.65, 0.9),
	4.5: Color(0.81, 0.71, 1.12),
	6.5: Color(0.89, 0.87, 1.18),
	9.0: Color(0.9, 0.98, 1.23),
	12.0: Color(0.94, 1.03, 1.29),
	15.0: Color(0.92, 0.96, 1.12),
	17.5: Color(0.98, 0.84, 0.81),
	18.5: Color(0.85, 0.62, 0.74),
	19.5: Color(0.6, 0.65, 0.9),
	24.0: Color(0.6, 0.65, 0.9),
}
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


## The light on everything that stands on the farm.
static func color(at := Time.get_unix_time_from_system()) -> Color:
	return _blend(THINGS, _hour(at))


## The light on the day backdrop. It holds back the yellow of the painting a little, so that
## the ground stays grass and doesn't outshine what stands on it.
static func land_color(at := Time.get_unix_time_from_system()) -> Color:
	return _blend(LAND, _hour(at))


## The color at this hour, between the one before and the one after it.
static func _blend(colors: Dictionary[float, Color], hour: float) -> Color:
	var hours := colors.keys()
	for index in range(1, hours.size()):
		if hour <= hours[index]:
			return colors[hours[index - 1]].lerp(colors[hours[index]], inverse_lerp(hours[index - 1], hours[index], hour))
	return colors[hours[-1]]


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
