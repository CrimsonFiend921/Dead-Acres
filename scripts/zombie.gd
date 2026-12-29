class_name Zombie
extends RefCounted
## One zombie of the player's army.

signal hat_changed

## The longest name the player can give.
const NAME_LENGTH := 12

## Invasions a zombie has to win for each star.
const RANKS: Array[int] = [1, 3, 6, 10, 15]
## Health and damage that every star adds.
const RANK_BONUS := 0.08

var type: StringName
## Invasions won with this zombie in the line, also when it was knocked out.
var wins := 0
## Given by the player, or empty.
var name := ""
## The crop that changed it in the grave, or empty.
var mutation: StringName = &""
## The crop it ate for the next invasion, or empty.
var meal: StringName = &""
## A hat from the Closet, or empty.
var hat: StringName = &"":
	set(value):
		hat = value
		hat_changed.emit()
## Does its job on the farm between invasions.
var is_helping := false
## Knocked out in an invasion until this Unix time.
var back_at := 0.0
## Out on an invasion right now.
var is_away := false


func _init(zombie_type: StringName, crop := &"") -> void:
	type = zombie_type
	mutation = crop


func title() -> String:
	return name if not name.is_empty() else kind()


## What it is, whatever the player calls it.
func kind() -> String:
	var plain := ZombieTypes.title(type)
	return plain if mutation.is_empty() else "%s %s" % [ZombieTypes.MUTATIONS[mutation]["title"], plain]


func tint() -> Color:
	return Color.WHITE if mutation.is_empty() else ZombieTypes.MUTATIONS[mutation]["tint"]


func is_out() -> bool:
	return back_at > Time.get_unix_time_from_system()


func seconds_out() -> int:
	return maxi(0, ceili(back_at - Time.get_unix_time_from_system()))


## Stars earned, from none to five.
func rank() -> int:
	return RANKS.filter(func(needed: int) -> bool: return wins >= needed).size()


## "health", "damage", "speed" or "pause", with the mutation, meal and stars.
func stat(id: String) -> float:
	var value: float = ZombieTypes.ALL[type][id]
	if id in ["health", "damage"]:
		value *= 1.0 + RANK_BONUS * rank()
	if not mutation.is_empty():
		value *= ZombieTypes.MUTATIONS[mutation].get(id, 1.0)
	if not meal.is_empty():
		value *= ZombieTypes.MEALS[meal].get(id, 1.0)
	return value


func to_save() -> Dictionary:
	return {"type": type, "mutation": mutation, "meal": meal, "helping": is_helping,
		"back_at": back_at, "name": name, "wins": wins, "hat": hat}


## Returns null for a zombie this version doesn't know.
static func from_save(saved: Dictionary) -> Zombie:
	if not ZombieTypes.ALL.has(saved["type"]):
		return null
	var zombie := Zombie.new(StringName(saved["type"]), known(saved["mutation"]))
	zombie.meal = known(saved["meal"])
	zombie.is_helping = saved["helping"]
	zombie.name = str(saved.get("name", "")).left(NAME_LENGTH)
	var hat_id: String = saved.get("hat", "")
	zombie.hat = StringName(hat_id) if Outfit.CLOTHES.has(hat_id) else &""
	zombie.wins = maxi(0, int(saved.get("wins", 0)))
	# A clock that was set back must not keep a zombie away for days.
	var longest: float = ZombieTypes.ALL[zombie.type]["seconds"]
	zombie.back_at = minf(saved["back_at"], Time.get_unix_time_from_system() + longest)
	return zombie


## The crop, or empty if there is no such crop.
static func known(crop: String) -> StringName:
	return StringName(crop) if ZombieTypes.MUTATIONS.has(crop) else &""
