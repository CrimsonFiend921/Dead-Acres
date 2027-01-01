class_name Seasons
extends RefCounted
## The seasons. Each one lasts a week, from Monday to Sunday by the clock of the phone, so
## a year on the farm takes four weeks. They follow from the time alone, like the weather.

const ORDER: Array[StringName] = [&"spring", &"summer", &"autumn", &"winter"]
const TITLES: Dictionary[StringName, String] = {
	&"spring": "Spring", &"summer": "Summer", &"autumn": "Autumn", &"winter": "Winter",
}
const DAY := 86400.0
const DAYS := 7
## Makes the week of December 28, 2026, the first one with this pace, a winter as before.
const FIRST_WEEK := 1

## Each season has a crop that is sold only then.
const CROPS: Dictionary[StringName, StringName] = {
	&"spring": &"strawberry", &"summer": &"melon", &"autumn": &"grapes", &"winter": &"frost_cabbage",
}

## The season in which every other crop grows in real life. Then it ripens sooner, and in
## the season farthest from it, across the clock, it is scarce and sells for more. It never
## gets slower or cheaper. Brain berries are made up, so they fill the winter.
const OF_CROP: Dictionary[StringName, StringName] = {
	&"carrot": &"spring", &"potato": &"spring", &"artichoke": &"spring",
	&"sunflower": &"summer", &"corn": &"summer", &"tomato": &"summer", &"chili": &"summer",
	&"eggplant": &"summer", &"ghost_pepper": &"summer", &"pineapple": &"summer",
	&"pumpkin": &"autumn", &"beet": &"autumn", &"dragon_fruit": &"autumn",
	&"garlic": &"winter", &"brain_berry": &"winter",
}
## The part of its time a crop needs when it is planted in its season.
const GROW_TIME := 0.75
## How many times its price it sells for in the season across the clock.
const SCARCE_PRICE := 1.2
## The same for the player, on the signs of the crops.
const SCARCE_SIGN := "+20%"

## For tests: whether crops grow faster and sell for more.
static var has_bonuses := true
## For tests: this season, whatever the date is.
static var forced: StringName = &""


static func now() -> StringName:
	return at(Time.get_unix_time_from_system())


static func at(time: float) -> StringName:
	return forced if not forced.is_empty() else ORDER[floori(turn(time))]


## Counts the weeks, so that this winter isn't taken for the one four weeks ago.
static func week() -> int:
	if not forced.is_empty():
		return ORDER.find(forced)
	return WeeklyEvents.week_of(floori((Time.get_unix_time_from_system() + Time.get_time_zone_from_system()["bias"] * 60.0) / DAY))


## How far around the year is, from 0 at the first minute of spring up to 4.
static func turn(time: float) -> float:
	if not forced.is_empty():
		return ORDER.find(forced) + 0.5
	var days: float = (time + Time.get_time_zone_from_system()["bias"] * 60.0) / DAY
	var week := WeeklyEvents.week_of(floori(days))
	# Day 0 was a Thursday, so weeks begin three days before it.
	return posmod(week + FIRST_WEEK, ORDER.size()) + fposmod(days + 3.0, DAYS) / DAYS


## Until this season begins, or until it ends if it is the one now.
static func days_until(season: StringName, time: float) -> int:
	var now_at := turn(time)
	var away := ORDER.find(season) - now_at
	if season == ORDER[floori(now_at)]:
		away += 1.0
	return ceili(fposmod(away, ORDER.size()) * DAYS - 0.0001)


## Whether the Store sells this crop now. Most crops belong to no season.
static func sells(crop_id: StringName) -> bool:
	return not CROPS.values().has(crop_id) or CROPS[now()] == crop_id


## The season a crop belongs to, whether it is only sold then or just grows better.
static func of(crop_id: StringName) -> StringName:
	return CROPS.find_key(crop_id) if CROPS.values().has(crop_id) else OF_CROP[crop_id]


## The season farthest from this one, in which its crops sell best.
static func peak(season: StringName) -> StringName:
	return ORDER[(ORDER.find(season) + 2) % ORDER.size()]


## Whether it ripens sooner when it is planted now.
static func is_quick(crop_id: StringName) -> bool:
	return has_bonuses and OF_CROP.get(crop_id, &"") == now()


## Whether it sells for more now.
static func is_scarce(crop_id: StringName) -> bool:
	return has_bonuses and OF_CROP.has(crop_id) and peak(OF_CROP[crop_id]) == now()


## The part of its time that a crop planted now needs.
static func grow_time(crop_id: StringName) -> float:
	return GROW_TIME if is_quick(crop_id) else 1.0


static func picture(season: StringName) -> Texture2D:
	return Sprites.texture("hud/season_%s.png" % season)
