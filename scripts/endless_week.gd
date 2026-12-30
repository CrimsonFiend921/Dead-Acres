class_name EndlessWeek
extends RefCounted
## Every week the endless invasion has another rule, and prizes for how far the player gets
## under it. On Monday it all begins again.

## `guards` are more of them in every wave, `rest` is the part of the usual rest between
## waves, and `throws` has everybody throw.
const RULES: Dictionary[StringName, Dictionary] = {
	&"rush": {"title": "Rush", "text": "guards run 40% faster", "speed": 1.4},
	&"iron": {"title": "Iron pants", "text": "guards are 30% tougher", "health": 1.3},
	&"food_fight": {"title": "Food fight", "text": "every guard throws", "throws": true},
	&"crowd": {"title": "Crowd", "text": "two more guards in every wave", "guards": 2},
	&"no_nap": {"title": "No nap", "text": "zombies don't recover between waves", "rest": 0.0},
}
## A prize for every so many waves: brains, and as much gold as so many of the best crop are
## worth, times the number of the prize.
const PRIZE_EVERY := 5
const BRAINS: Array[int] = [2, 3, 4, 5, 6, 8]
const CROPS := 10

## For tests: always this rule, or "none".
static var forced: StringName = &""

## The week that `best` and `paid` belong to.
var week := 0
## The best wave this week, and how many of its prizes were paid.
var best := 0
var paid := 0


static func rule() -> StringName:
	if not forced.is_empty():
		return &"" if forced == &"none" else forced
	return RULES.keys()[posmod(WeeklyEvents.this_week(), RULES.size())]


## "Rush: guards run 40% faster", or nothing.
static func text() -> String:
	return "" if rule().is_empty() else "This week: %s, %s." % [RULES[rule()]["title"], RULES[rule()]["text"]]


## The wave of the next prize this week, or 0 after the last.
func next_prize() -> int:
	_renew()
	return (paid + 1) * PRIZE_EVERY if paid < BRAINS.size() else 0


## Counts how far the player got, and returns the gold and brains of the prizes for it.
func add(waves: int) -> Vector2i:
	if rule().is_empty():
		return Vector2i.ZERO
	_renew()
	best = maxi(best, waves)
	var prize := Vector2i.ZERO
	while next_prize() > 0 and best >= next_prize():
		prize += Vector2i(Rewards.crops_worth(CROPS * (paid + 1)), BRAINS[paid])
		paid += 1
	return prize


## Turning the clock back gives no second go.
func _renew() -> void:
	if WeeklyEvents.this_week() > week:
		week = WeeklyEvents.this_week()
		best = 0
		paid = 0


func to_save() -> Dictionary:
	return {"endless_week": [week, best, paid]}


func restore(data: Dictionary) -> void:
	var saved: Array = data.get("endless_week", [0, 0, 0])
	week = int(saved[0])
	best = int(saved[1])
	paid = clampi(int(saved[2]), 0, BRAINS.size())
