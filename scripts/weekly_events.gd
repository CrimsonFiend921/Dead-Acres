class_name WeeklyEvents
extends RefCounted
## One event for every week, from Monday to Sunday. The themes take turns. While an
## event is on, one thing on the farm pays more, and three steps toward its task give
## gold, brains and a decoration that is never sold. Missing a week loses nothing,
## because every theme comes back.

const FAIR := &"fair"
const MARKET := &"market"
const RAIN := &"rain"
const MOON := &"moon"
const BATTLE := &"battle"
const PARCELS := &"parcels"

## `record` is what Records counts for the task, and `prize` the last reward.
const ALL: Dictionary[StringName, Dictionary] = {
	FAIR: {"title": "Harvest Fair", "task": "Harvest %d crops", "record": &"crops_harvested", "prize": &"prize_pumpkin",
		"perk": "Every harvest gives 25% more XP this week."},
	MARKET: {"title": "Market Week", "task": "Earn %d gold", "record": &"gold_earned", "prize": &"lucky_coin",
		"perk": "Your crops sell for 20% more this week."},
	RAIN: {"title": "Rain Dance", "task": "Water %d crops", "record": &"crops_watered", "prize": &"frog_pond",
		"perk": "Watering helps your crops twice as much this week."},
	MOON: {"title": "Moon Nights", "task": "Grow %d zombies", "record": &"zombies_grown", "prize": &"moon_lamp",
		"perk": "Zombies you bury this week rise 25% sooner."},
	BATTLE: {"title": "Battle Week", "task": "Win %d invasions", "record": &"invasions_won", "prize": &"victory_flag",
		"perk": "Every invasion you win brings 25% more gold this week."},
	PARCELS: {"title": "Parcel Rush", "task": "Fill %d orders", "record": &"orders_filled", "prize": &"parcel_pile",
		"perk": "Every order pays 25% extra gold this week."},
}
const PRIZES: Array[StringName] = [&"prize_pumpkin", &"lucky_coin", &"frog_pond", &"moon_lamp", &"victory_flag", &"parcel_pile"]
const FROM_LEVEL := 4
const LATE_LEVEL := 40
## The parts of the task that each step needs.
const STEPS := [0.25, 0.6, 1.0]
const GOLD_PER_LEVEL := 60
const BRAINS := 2
## Instead of a prize that the player already has.
const BRAINS_AGAIN := 5

const MORE_XP := 1.25
const MORE_GOLD := 1.25
const BETTER_PRICES := 1.2
const WATER_TIMES := 2.0
const GRAVE_TIME := 0.75

const DAY := 86400
const NONE := &"none"

## For tests: this event, or NONE, whatever the week is.
static var forced: StringName = &""

## The number of the week that `id` belongs to.
var week := 0
var id: StringName = &""
## The level when it began, and what Records said by then.
var level := 1
var from := 0
## How many steps are collected.
var paid := 0

var _records: Records


func _init(records: Records) -> void:
	_records = records


## Weeks since 1970 by the date on the phone. They begin on Mondays.
static func this_week() -> int:
	return week_of(floori(Time.get_unix_time_from_datetime_dict(Time.get_date_dict_from_system()) / float(DAY)))


## Day 0 was a Thursday.
@warning_ignore("integer_division")
static func week_of(day: int) -> int:
	return (day + 3) / 7


static func seconds_left() -> int:
	var now := Time.get_datetime_dict_from_system()
	# Sunday is day 0, and the last one of the week.
	var days_after := (7 - int(now["weekday"])) % 7
	return days_after * DAY + DAY - now["hour"] * 3600 - now["minute"] * 60 - now["second"]


## "3 days", or hours and minutes on the last day.
static func time_left() -> String:
	var seconds := seconds_left()
	return "%d days" % ceili(seconds / float(DAY)) if seconds > DAY else PlotSign.brief_time(seconds)


static func theme_of(number: int) -> StringName:
	return ALL.keys()[number % ALL.size()] if forced.is_empty() else forced


## Whether it is time for a new event. Turning the clock back gives none.
func is_due(at_level: int) -> bool:
	return forced != NONE and Unlocks.has(at_level, FROM_LEVEL) and this_week() > week


func renew(at_level: int) -> void:
	week = this_week()
	id = theme_of(week)
	level = at_level
	paid = 0
	from = _records.count(ALL[id]["record"])


func is_running() -> bool:
	return not id.is_empty() and week == this_week()


## Whether this event is on, for what it makes better.
func is_on(theme: StringName) -> bool:
	return id == theme and is_running()


func most() -> int:
	return needs(STEPS.size() - 1)


func needs(step: int) -> int:
	return ceili(_task_size() * STEPS[step])


func count() -> int:
	return clampi(_records.count(ALL[id]["record"]) - from, 0, most())


func title(step: int) -> String:
	return ALL[id]["task"].replace("%d", "%s") % HudStyle.number(needs(step))


func is_reached(step: int) -> bool:
	return count() >= needs(step)


## How many rewards wait to be collected.
func waiting() -> int:
	return 0 if id.is_empty() else range(STEPS.size()).filter(is_reached).size() - paid


## Gold, brains, or the "prize" of this event.
func reward(step: int, has_prize: bool) -> Dictionary:
	match step:
		0:
			return {"gold": GOLD_PER_LEVEL * mini(level, LATE_LEVEL)}
		1:
			return {"brains": BRAINS}
	return {"brains": BRAINS_AGAIN} if has_prize else {"prize": ALL[id]["prize"]}


func _task_size() -> int:
	match id:
		FAIR:
			return clampi(60 + level * 6, 80, 300)
		MARKET:
			return mini(level, LATE_LEVEL) * 400
		RAIN:
			return clampi(30 + level * 2, 40, 100)
		MOON, BATTLE:
			@warning_ignore("integer_division")
			return clampi(4 + level / 6, 4, 10)
	@warning_ignore("integer_division")
	return clampi(6 + level / 5, 6, 14)


func to_save() -> Dictionary:
	return {"event": {"id": id, "week": week, "level": level, "from": from, "paid": paid}}


func restore(data: Dictionary) -> void:
	var saved: Dictionary = data.get("event", {})
	id = StringName(saved.get("id", ""))
	if not ALL.has(id):
		id = &""
		week = 0
		return
	week = int(saved["week"])
	level = maxi(1, int(saved["level"]))
	from = int(saved["from"])
	paid = clampi(int(saved["paid"]), 0, STEPS.size())
