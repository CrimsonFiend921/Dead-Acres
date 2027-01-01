class_name Natures
extends RefCounted
## The personality a zombie rises from the grave with. For a few brains it draws another. The numbers
## work like those of a mutation, and the others are looked up where they matter.

const ALL: Dictionary[StringName, Dictionary] = {
	&"brave": {"title": "Brave", "text": "hits 10% harder", "damage": 1.1},
	&"lazy": {"title": "Lazy", "text": "20% more health, but 15% slower", "health": 1.2, "speed": 0.85},
	&"quick": {"title": "Quick", "text": "20% faster, but 8% less health", "speed": 1.2, "health": 0.92},
	&"hungry": {"title": "Hungry", "text": "crops it eats help it half again as much", "appetite": 1.5},
	&"grumpy": {"title": "Grumpy", "text": "stays angry twice as long after you wake it", "anger": 2.0},
	&"dreamy": {"title": "Dreamy", "text": "dreams more often, but its special move is ready sooner", "dreams": 1.5, "charge": 1.4},
	&"busy": {"title": "Busy", "text": "works twice as often on the farm", "work": 2.0},
	&"lucky": {"title": "Lucky", "text": "finds 4% more gold in every invasion you win", "gold": 0.04},
	&"tough": {"title": "Tough", "text": "gets up again in half the time", "rest": 0.5},
}


## What another one costs, in brains.
const PRICE := 15


## Never the one it has.
static func pick(but: StringName = &"") -> StringName:
	return ALL.keys().filter(func(id: StringName) -> bool: return id != but).pick_random()


## What a nature does to this, or `otherwise` if it has nothing to do with it.
static func effect(nature: StringName, id: String, otherwise := 1.0) -> float:
	return ALL[nature].get(id, otherwise) if not nature.is_empty() else otherwise


static func text(nature: StringName) -> String:
	return "%s: %s." % [ALL[nature]["title"], ALL[nature]["text"]]
