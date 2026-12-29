class_name Kitchen
extends Workshop
## A kitchen on the farm. It cooks one dish at a time from crops in the barn.

const ID := &"kitchen"
## A windmill grinds the flour, so every dish takes this much of its normal time.
const MILL_TIME := 0.75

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


func cook(recipe: StringName, part_of_time := 1.0) -> void:
	_start(recipe, Recipes.ALL[recipe]["seconds"] * part_of_time)


func to_save() -> Dictionary:
	return {"dish": dish, "started_at": started_at, "ready_at": ready_at}


func restore(saved: Dictionary) -> void:
	if Recipes.ALL.has(saved.get("dish", "")):
		var recipe := StringName(saved["dish"])
		_go_on(recipe, saved, Recipes.ALL[recipe]["seconds"])
