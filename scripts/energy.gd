class_name Energy
extends RefCounted
## The zombies' stamina. Invasions will use it up, and it will refill over
## time. Until invasions exist it stays full. Farming never costs energy.

signal changed

const FULL := 100

var amount := FULL:
	set(value):
		amount = clampi(value, 0, FULL)
		changed.emit()


func to_save() -> Dictionary:
	return {"energy": amount}


## Saves from before there was energy start with all of it.
func restore(data: Dictionary) -> void:
	amount = int(data.get("energy", FULL))
