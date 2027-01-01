class_name DailyReward
extends RefCounted
## A small present for every day the player visits. After seven presents the
## week starts over. Missing a day loses nothing.

const COIN := &"gold"
const BRAIN := &"brains"
## Gold is as much as `crops` of the player's best crop are worth, 30 and 60 gold at first.
## Seeds are of the crop at place `best` among the player's best, but never worse than `id`.
const WEEK: Array[Dictionary] = [
	{"id": COIN, "crops": 5},
	{"id": &"corn", "amount": 5, "best": 2},
	{"id": COIN, "crops": 10},
	{"id": &"tomato", "amount": 5, "best": 1},
	{"id": BRAIN, "amount": 1},
	{"id": &"pumpkin", "amount": 5, "best": 0},
	{"id": BRAIN, "amount": 3},
]

## How many presents the player has opened.
var opened := 0
## The day of the last one, like "2026-12-28".
var last_day := ""


static func today() -> String:
	return Time.get_date_string_from_system()


## Days written this way sort by date, so turning the clock back gives nothing.
func is_waiting() -> bool:
	return today() > last_day


func index() -> int:
	return opened % WEEK.size()


## The "id" and "amount" of one of the week, for the player's level.
static func present_at(place: int) -> Dictionary:
	var about := WEEK[place]
	if about["id"] == COIN:
		return {"id": COIN, "amount": Rewards.crops_worth(about["crops"])}
	var id: StringName = about["id"]
	if about.has("best"):
		var crops := Rewards.best_crops()
		if crops.size() > about["best"] and Prices.CROPS[crops[about["best"]]] > Prices.CROPS[id]:
			id = crops[about["best"]]
	return {"id": id, "amount": about["amount"]}


func claim(inventory: Inventory) -> Dictionary:
	var present := present_at(index())
	opened += 1
	last_day = today()
	match present["id"]:
		COIN:
			inventory.earn(present["amount"])
		BRAIN:
			inventory.add_brains(present["amount"])
		_:
			inventory.add(present["id"], present["amount"])
	return present


static func picture(present: Dictionary) -> Texture2D:
	match present["id"]:
		COIN:
			return HudStyle.COIN
		BRAIN:
			return preload("res://assets/sprites/ui/brain_icon.png")
	return SeedPicker.packet(present["id"])


func to_save() -> Dictionary:
	return {"presents": opened, "present_day": last_day}


func restore(data: Dictionary) -> void:
	opened = maxi(0, int(data.get("presents", 0)))
	last_day = data.get("present_day", "")
