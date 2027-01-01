class_name Holidays
extends RefCounted
## Holidays through the year, by the date on the phone. While one lasts, the
## Closet sells its hat and the Store its decoration. What the player bought stays.

## `from` and `to` are month times 100 plus day, and both days count. A holiday
## may run past the new year.
const ALL: Dictionary[StringName, Dictionary] = {
	&"hearts": {"title": "Zombie Hearts Week", "from": 207, "to": 216, "hat": &"hat_hearts", "decoration": &"heart_balloons"},
	&"eggs": {"title": "the Great Egg Hunt", "from": 320, "to": 425, "hat": &"hat_bunny", "decoration": &"painted_eggs"},
	&"midsummer": {"title": "the Midsummer Moon", "from": 615, "to": 710, "hat": &"hat_sunny", "decoration": &"campfire"},
	&"fright": {"title": "Fright Night", "from": 1015, "to": 1103, "hat": &"hat_witch", "decoration": &"jack_o_lantern"},
	&"frost": {"title": "the Frosty Feast", "from": 1210, "to": 106, "hat": &"hat_cozy", "decoration": &"lit_tree"},
}
const NONE := &"none"

## For tests: this holiday, or NONE, whatever the date is.
static var forced: StringName = &""


## The holiday that is on, or empty.
static func now() -> StringName:
	if not forced.is_empty():
		return &"" if forced == NONE else forced
	var date := Time.get_date_dict_from_system()
	return on(date["month"] * 100 + date["day"])


static func on(day: int) -> StringName:
	for id in ALL:
		var from: int = ALL[id]["from"]
		var to: int = ALL[id]["to"]
		if (day >= from and day <= to) if from <= to else (day >= from or day <= to):
			return id
	return &""


## Whether this hat or decoration is for sale now. Everything that belongs to
## no holiday always is.
static func sells(item: StringName) -> bool:
	for id in ALL:
		if item in [ALL[id]["hat"], ALL[id]["decoration"]]:
			return id == now()
	return true


static func decorations() -> Array:
	return ALL.values().map(func(about: Dictionary) -> StringName: return about["decoration"])
