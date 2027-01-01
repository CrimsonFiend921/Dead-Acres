extends "res://tests/base.gd"
## Crops are planted only while the player holds a seed that they picked.
func planted() -> int:
	return farm.plots.values().filter(func(plot: Plot) -> bool: return plot.state >= 2).size()


func field(state: String) -> Dictionary:
	var plots := range(4).map(func(i: int) -> Dictionary: return {"col": i + 1, "row": 3, "state": state, "crop": "", "planted_at": 0})
	return {"farm_size": 7, "level": 9, "gold": 100, "farmer": "man", "guide_done": true, "present_day": "2099-01-01", "owned": {"corn": 3}, "barn": {"col": 0, "row": 0, "crops": {}}, "plots": plots}


func _initialize() -> void:
	holds_seed = false
	var first := Vector2i(1, 3)
	var last := Vector2i(4, 3)
	await start(field("PLOWED"))
	farm._camera.zoom *= 1.6; await wait(0.3)
	var middle: Vector2 = farm._camera.position
	await drag(at(first), at(last)); await wait(0.5)
	ok(planted() == 0 and farm._chores.size() == 0, "a finger across plowed plots plants nothing")
	ok(farm._camera.position.distance_to(middle) > 20.0, "it moves the view instead"); farm._view.fit_view(); await wait(0.3)
	# Picking a seed for a plot.
	await click(at(first)); await wait(0.5); ok(planted() == 0 and farm._menu.current == &"seeds", "a tap opens the seeds")
	await tap("Carrot"); await wait(0.6)
	ok(planted() == 1 and farm.plots[first].crop_id == &"carrot" and farm.holds_seed and farm._menu.current.is_empty(), "the seed goes in that plot, and stays in the hand")
	ok(farm._icons._done.is_visible_in_tree(), "Done shows")
	await shot("held")
	await drag(at(Vector2i(2, 3)), at(Vector2i(3, 3))); await wait(0.4); ok(planted() == 3, "a swipe plants")
	# Done, tapped twice.
	var done: Vector2 = farm._icons._done.get_global_rect().get_center()
	await click(done); await click(done); await wait(0.6); ok(not farm.holds_seed and planted() == 3 and farm._menu.current.is_empty() and not farm._icons._done.visible, "Done puts it away, and a second tap does nothing")
	await click(at(last)); await wait(0.5); ok(planted() == 3 and farm._menu.current == &"seeds", "then nothing is planted by a tap"); farm._menu.close(); await wait(0.4)
	# The last seed, editing and the back button.
	farm.inventory._amounts[&"corn"] = 1; farm._seeds.select(&"corn"); farm.hold_seed(true); await click(at(last)); await wait(0.6)
	ok(planted() == 4 and not farm.holds_seed, "the hand is empty after the last seed")
	farm._seeds.select(&"carrot"); farm.hold_seed(true); farm._toggle_edit(); await wait(0.2); farm._toggle_edit(); await wait(0.4); ok(not farm.holds_seed, "editing puts the seed away")
	farm.hold_seed(true); farm._go_back(); ok(not farm.holds_seed, "and so does the back button")
	# Impatient taps while the farmer walks.
	takes_time = true
	await start(field("EMPTY"))
	await click(at(last)); await click(at(last)); await click(at(last)); await wait(5.0)
	ok(farm.plots[last].state == 1 and planted() == 0, "three quick taps only plow")
	finish()
