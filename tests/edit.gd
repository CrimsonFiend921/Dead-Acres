extends "res://tests/base.gd"
# The pencil: moving, rotating and deleting whatever stands on the farm.
const HOUSE := Vector2i(4, 0)
func pencil() -> void: await click(farm._corner.get_child(0).get_global_rect().get_center()); await wait(0.3)
func _initialize() -> void:
	await start({"farm_size": 7, "level": 8, "gold": 100, "barn": {"col": 0, "row": 0, "crops": {"carrot": 5}},
		"plots": [{"col": 2, "row": 4, "state": "EMPTY", "crop": "", "planted_at": 0.0}, {"col": 4, "row": 4, "state": "READY", "crop": "corn", "planted_at": 0.0}],
		"structures": [{"id": "farmhouse", "col": 4, "row": 0, "flipped": false}, {"id": "windmill", "col": 1, "row": 5, "flipped": false}, {"id": "lamp_post", "col": 6, "row": 3, "flipped": false}]})
	await shot("e_farm"); await pencil(); await shot("e_edit")
	ok(farm.mode == farm.Mode.EDIT and farm._ground.shows_grid, "the pencil starts editing: " + farm._hint.text)
	# A house: rotate, move, put down
	await click(at(HOUSE)); await wait(0.3); await shot("e_house")
	ok(farm._moving == farm.structures[HOUSE], "a tap picks up the house")
	await tap("Rotate"); await wait(0.2); await shot("e_rotated"); ok(farm.structures[HOUSE].flipped, "rotated")
	await tap("Cancel"); await wait(0.2); ok(not farm.structures[HOUSE].flipped and farm.mode == farm.Mode.EDIT and farm._moving == null, "Cancel puts it back and goes on editing")
	await click(at(HOUSE)); await tap("Rotate"); farm._builder.move_preview(Vector2i(5, 5)); await tap("Place"); await wait(0.3)
	ok(farm.structures.has(Vector2i(6, 6)) and not farm.structures.has(HOUSE) and farm.structures[Vector2i(5, 5)].flipped, "moved and rotated: " + farm._hint.text)
	# A tap on the roof, above its own tiles
	await click(farm._view.screen_spot(farm.structures[Vector2i(1, 5)].position - Vector2(0, 190))); await wait(0.2); await shot("e_roof")
	ok(farm._moving == farm.structures[Vector2i(1, 5)], "a tap on the windmill's roof picks it up")
	await tap("Delete"); await wait(0.3); ok(not farm.structures.has(Vector2i(1, 5)) and farm.inventory.amount(&"windmill") == 1, farm._hint.text)
	# Plots
	await click(at(Vector2i(2, 4))); await wait(0.2); await shot("e_plot"); ok(not farm._actions._rotate.visible and farm._actions._delete.visible, "plots don't rotate")
	await tap("Delete"); ok(not farm.plots.has(Vector2i(2, 4)), farm._hint.text)
	await click(at(Vector2i(4, 4))); await tap("Delete"); await wait(0.2); await shot("e_ask"); ok(farm.plots.has(Vector2i(4, 4)), "asks: " + farm._hint.text)
	await tap("Cancel"); ok(farm._moving != null, "still picked up"); await tap("Delete"); await tap("Delete"); ok(farm.plots.is_empty(), farm._hint.text)
	# The barn
	await click(at(Vector2i.ZERO)); await tap("Rotate"); await wait(0.2); await shot("e_barn"); await tap("Place")
	farm._saver.save_now(); ok(SaveFile.read()["barn"]["flipped"], "a rotated barn is saved")
	await start(SaveFile.read()); ok(farm.barn.flipped and farm.barn.stored() == 5 and farm.structures[Vector2i(5, 5)].flipped, "and loaded")
	await pencil(); await click(at(Vector2i.ZERO)); await tap("Delete"); ok("5 crops" in farm._hint.text, farm._hint.text)
	await tap("Delete"); await wait(0.2); ok(farm.barn == null, farm._hint.text)
	await pencil(); ok(farm.mode == farm.Mode.WORK, "the pencil ends editing")
	# Nothing to edit, and the first-time tip
	teaches = true
	await start({"farm_size": 7, "level": 8, "guide_done": true, "barn_level": 3, "records": {"crops_harvested": 5}, "tips_seen": Guide.TIPS.keys().filter(func(id): return id != &"editing"), "barn": {"col": 2, "row": 2, "crops": {}}})
	for d in farm._hud.get_children(): if d is Dialog and d.visible: d.dismiss()
	await wait(0.4); await pencil(); await wait(0.4); await shot("e_tip"); ok("pick it up" in farm._guide._text.text, farm._guide._text.text)
	finish()
