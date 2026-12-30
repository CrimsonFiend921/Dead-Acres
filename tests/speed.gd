extends "res://tests/base.gd"
## Drawing calmly while nobody touches the screen, the battery setting, and menus that
## load their pictures when they open.


func _initialize() -> void:
	GameSettings.set_saves_battery(false)
	var plots := [{"col": 1, "row": 3, "state": "READY", "crop": "carrot", "planted_at": 1.0, "grow_seconds": 60.0}]
	await start({"farm_size": 6, "guide_done": true, "level": 6, "gold": 500, "plots": plots, "structures": [{"id": "kitchen", "col": 5, "row": 5, "flipped": false}], "barn": {"col": 3, "row": 0, "level": 0, "crops": {}}})
	# Pictures that are only looked up to draw with stay loaded. Otherwise a building turns into a white box.
	ok(ResourceLoader.has_cached("res://assets/sprites/buildings/kitchen.png"), "the kitchen keeps its picture with its menu closed")
	var pace: Node = root.get_node("Pace")
	pace.stay_awake(); await frames(2)
	ok(Engine.max_fps == 60, "smooth after a touch: %d" % Engine.max_fps)
	await wait(5.5)
	ok(Engine.max_fps == 30, "calm when nobody touches it: %d" % Engine.max_fps)
	await click(Vector2(540, 1500)); await frames(2)
	ok(Engine.max_fps == 60, "a touch wakes it")
	farm._cancel(); await wait(0.3)

	var card: Node = farm._building._cards[&"windmill"]
	ok(card._picture.texture == null, "a closed menu has no pictures")
	farm._toggle_menu(&"building"); await wait(0.4)
	ok(card._picture.texture != null, "an open one does")
	ok(farm._building._cards[&"topiary"]._picture.texture == null, "but not the tabs behind")
	farm._building.show_tab("Plants"); await frames(2)
	ok(farm._building._cards[&"topiary"]._picture.texture != null, "until they are chosen")
	farm._menu.close(); await wait(0.4)
	farm._toggle_menu(&"zombies"); await wait(0.4)
	ok(farm._zombies._slots.get_child_count() > 0, "the army shows when its menu opens")
	farm._menu.close(); await wait(0.4)

	farm._farmer.position = farm.plots[Vector2i(1, 3)].position + Vector2(0, 30); await wait(0.5)
	ok(farm._farmer.modulate.a < 0.5, "see-through in front of a ripe crop")
	farm._farmer.position += Vector2(400, 300); await wait(0.5)
	ok(farm._farmer.modulate.a > 0.9, "and solid again")

	farm._settings_panel.open(); await wait(0.4); await shot("sp_settings")
	ok(farm._settings_panel._panel.get_global_rect().size.y < 1900, "Settings fit the screen: %s" % farm._settings_panel._panel.size)
	await tap("Save battery, with fewer effects: off"); await frames(2)
	ok(GameSettings.saves_battery() and Engine.max_fps == 30, "calm even while touched")
	await shot("sp_on")
	farm._settings_panel.dismiss(); await wait(0.3)
	ok(not farm._sky.visible, "nothing floats through the air")
	farm._settings_panel.open(); await wait(0.4); await tap("Save battery, with fewer effects: on"); farm._settings_panel.dismiss(); await wait(0.3)
	ok(farm._sky.visible and not GameSettings.saves_battery(), "and back")

	farm._go_home(); await frames(5)
	var intro := current_scene; intro._start_game(); await wait(0.12); await shot("sp_wait")
	await wait(0.5)
	ok(current_scene.name == "Farm", "Play leads to the farm")
	farm = current_scene
	finish()
