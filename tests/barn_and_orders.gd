extends "res://tests/base.gd"
func _initialize() -> void:
	var now := Time.get_unix_time_from_system()
	var plots := []
	for i in 4: plots.append({"col":2+i,"row":3,"state":"PLOWED","crop":"","planted_at":0})
	await start({"farm_size": 7, "gold": 900, "level": 1, "xp": 9, "barn": {"col":0,"row":0,"level":0,"crops":{"carrot":40,"tomato":20,"corn":20,"sunflower":20}}, "plots": plots,
		"structures": [{"id":"well","col":2,"row":4,"flipped":false},{"id":"scarecrow","col":5,"row":2,"flipped":false},{"id":"order_board","col":3,"row":0,"flipped":false}]})
	await frames(3)
	ok(farm.barn.capacity() == 100, "cap 100")
	farm._builder.add_structure(&"silo", Rect2i(5,0,1,1), false); ok(farm.barn.capacity() == 150, "silo")
	await drag(at(Vector2i(2,3)), at(Vector2i(5,3)))
	ok(farm.plots[Vector2i(2,3)].is_matched and farm.plots[Vector2i(5,3)].is_matched, "matched")
	ok(is_equal_approx(farm.plots[Vector2i(2,3)].grow_seconds, 22.5) and farm.plots[Vector2i(5,3)].grow_seconds == 30.0, "well")
	await click(at(Vector2i(3,4))); await shot("s2_glow")
	farm._cancel()
	for p in farm.plots.values(): p.planted_at -= 100
	await frames(3)
	var g: int = farm.inventory.gold
	await drag(at(Vector2i(2,3)), at(Vector2i(5,3)))
	# 4*2*.1 + 2 cells near scarecrow (4,3),(5,3) *2*.2 = .8+.8=1.6
	ok(farm.inventory.gold == g + 1, "bonus coin %d" % (farm.inventory.gold - g))
	ok(is_equal_approx(farm._bonus_change, 0.6), "change %f" % farm._bonus_change)
	await wait(0.4); ok(farm._level_panel.visible, "level panel"); await shot("s2_level")
	await tap("Hooray!"); await wait(0.2); ok(not farm._level_panel.visible, "closed")
	await click(at(Vector2i(3,0))); await wait(0.4)
	ok(farm._order_panel.visible, "orders open")
	farm.orders.list[0]["wants"] = {&"carrot": 5, &"tomato": 2, &"corn": 3} as Dictionary[StringName, int]
	farm._order_panel.refresh(farm.barn)
	farm.orders.finish(2, 4); await shot("s2_orders")
	g = farm.inventory.gold
	var pay: int = farm.orders.list[0]["gold"]
	await wait(0.1); await tap("Send"); ok(farm.inventory.gold == g + pay and farm.barn.crops[&"carrot"] == 39, "filled %s" % farm.barn.crops)
	farm._order_panel.dismiss(); farm._level_panel.dismiss()
	await click(farm.get_canvas_transform() * FarmMap.center_of(farm.barn_cells)); await wait(0.4); await shot("s2_barn")
	farm._upgrade_barn(); ok(farm.barn.capacity() == 250, "upgraded"); farm._barn_panel.dismiss()
	farm._toggle_menu(&"store"); farm._store.show_tab("Farm"); await wait(0.4); await shot("s2_store")
	farm._menu.close(); farm._saver._is_save_due = true; farm._saver.save_now()
	change_scene_to_file("res://scenes/farm.tscn"); await frames(4); farm = current_scene
	ok(farm.barn.level == 1 and farm.barn.capacity() == 250 and farm.records.count(&"orders_filled") == 1 and not farm.orders.is_open(0), "reloaded")
	farm._builder.start_editing(); farm._builder.pick_up(Vector2i(0,0)); farm._builder.remove(); farm._builder.place_barn(Rect2i(0,0,2,2)); ok(farm.barn.level == 1, "keeps upgrade"); await wait(1.0)
	await shot("s2_big")
	quit()
