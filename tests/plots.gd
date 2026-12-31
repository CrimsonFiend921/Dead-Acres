extends "res://tests/base.gd"
## Plots come from the Building menu, several in a row. A tap on empty grass does nothing.
func _initialize() -> void:
	await start({"farm_size": 5, "guide_done": true, "crops_planted": 3, "barn": {"col": 0, "row": 0, "crops": {}}})
	await click(at(Vector2i(3, 3))); await click(at(Vector2i(3, 3))); await wait(0.3)
	ok(farm.plots.is_empty() and farm.mode == farm.Mode.WORK, "a tap on the grass does nothing")
	farm._toggle_menu(&"building"); await wait(0.5); farm._building._cards[&"plot"].pressed.emit(); await wait(0.8)
	ok(farm.mode == farm.Mode.PLACE, farm._hint.text); await shot("pl_start")
	for cell in [Vector2i(3, 3), Vector2i(4, 2), Vector2i(2, 4)]: await click(at(cell)); await wait(0.2)
	ok(farm.plots.size() == 3 and farm.plots.has(Vector2i(4, 2)) and farm.mode == farm.Mode.PLACE, "three taps, three plots: " + farm._hint.text); await shot("pl_three")
	await click(at(Vector2i(3, 3))); ok(farm.plots.size() == 3 and farm.plots[Vector2i(3, 3)].state == 0 and farm.mode == farm.Mode.PLACE, "a second tap on one of them: " + farm._hint.text)
	await click(at(Vector2i(0, 0))); ok(farm.plots.size() == 3 and not farm._barn_panel.visible, "nor on the barn")
	await tap("Place"); await wait(0.6); ok(farm.plots.size() == 4, "Place puts one where the preview is")
	await tap("Done"); await wait(0.3); ok(farm.mode == farm.Mode.WORK and farm.plots.size() == 4, "done")
	await click(at(Vector2i(3, 3))); await wait(0.3); ok(farm.plots[Vector2i(3, 3)].state == 1, "and now a tap plows")
	farm._builder.start_placing(&"plot")
	for i in 30: if farm.mode == farm.Mode.PLACE: farm._confirm()
	ok(farm.plots.size() == 21 and farm.mode == farm.Mode.WORK, "until the farm is full: " + farm._hint.text)
	finish()
