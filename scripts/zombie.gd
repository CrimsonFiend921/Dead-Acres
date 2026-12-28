class_name Zombie
extends RefCounted
## One zombie of the player's army.

var type: StringName
## The crop that changed it in the grave, or empty.
var mutation: StringName = &""
## The crop it ate for the next invasion, or empty.
var meal: StringName = &""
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
	var plain := ZombieTypes.title(type)
	return plain if mutation.is_empty() else "%s %s" % [ZombieTypes.MUTATIONS[mutation]["title"], plain]


func tint() -> Color:
	return Color.WHITE if mutation.is_empty() else ZombieTypes.MUTATIONS[mutation]["tint"]


func is_out() -> bool:
	return back_at > Time.get_unix_time_from_system()


func seconds_out() -> int:
	return maxi(0, ceili(back_at - Time.get_unix_time_from_system()))


## "health", "damage", "speed" or "pause", with the mutation and the meal.
func stat(id: String) -> float:
	var value: float = ZombieTypes.ALL[type][id]
	if not mutation.is_empty():
		value *= ZombieTypes.MUTATIONS[mutation].get(id, 1.0)
	if not meal.is_empty():
		value *= ZombieTypes.MEALS[meal].get(id, 1.0)
	return value


func to_save() -> Dictionary:
	return {"type": type, "mutation": mutation, "meal": meal, "helping": is_helping, "back_at": back_at}


## Returns null for a zombie this version doesn't know.
static func from_save(saved: Dictionary) -> Zombie:
	if not ZombieTypes.ALL.has(saved["type"]):
		return null
	var zombie := Zombie.new(StringName(saved["type"]), known(saved["mutation"]))
	zombie.meal = known(saved["meal"])
	zombie.is_helping = saved["helping"]
	# A clock that was set back must not keep a zombie away for days.
	var longest: float = ZombieTypes.ALL[zombie.type]["seconds"]
	zombie.back_at = minf(saved["back_at"], Time.get_unix_time_from_system() + longest)
	return zombie


## The crop, or empty if there is no such crop.
static func known(crop: String) -> StringName:
	return StringName(crop) if ZombieTypes.MUTATIONS.has(crop) else &""
