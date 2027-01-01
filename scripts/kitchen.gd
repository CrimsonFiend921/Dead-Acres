class_name Kitchen
extends Workshop
## A kitchen on the farm. It cooks one dish at a time from crops in the barn,
## and more portions of it with upgrades.

const ID := &"kitchen"
## A windmill grinds the flour, so every dish takes this much of its normal time.
const MILL_TIME := 0.75

## The most portions of a dish at once, by level.
const PORTIONS: Array[int] = [1, 2, 4]

var portions := 1
## What is cooking, or empty.
var dish: StringName:
	get:
		return making


func _init(covered: Rect2i, is_flipped: bool) -> void:
	super(ID, covered, is_flipped)


func product_title() -> String:
	return Recipes.title(dish)


func product_picture() -> Texture2D:
	return Recipes.picture(dish)


func cook(recipe: StringName, part_of_time := 1.0, count := 1) -> void:
	portions = count
	_start(recipe, Recipes.ALL[recipe]["seconds"] * part_of_time)


func to_save() -> Dictionary:
	return {"dish": dish, "portions": portions, "started_at": started_at, "ready_at": ready_at}


func restore(saved: Dictionary) -> void:
	if Recipes.ALL.has(saved.get("dish", "")):
		var recipe := StringName(saved["dish"])
		portions = clampi(int(saved.get("portions", 1)), 1, PORTIONS[-1])
		_go_on(recipe, saved, Recipes.ALL[recipe]["seconds"])
