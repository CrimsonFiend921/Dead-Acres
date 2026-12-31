extends "res://tests/base.gd"
# The things that got in the player's way: the hand, whoever stands in front of
# ripe crops, messages, the XP bar and the results of an invasion.
func hand() -> Rect2:
	var p = farm._guide.pointer
	return Transform2D(p.rotation, p.position) * Rect2(-Pointer.FINGERTIP - Vector2(0, Pointer.GAP), Pointer.HAND_SIZE)
func _initialize() -> void:
	var plots := []
	for c in range(1, 5): for r in range(1, 5): plots.append({"col": c, "row": r, "state": "READY", "crop": ["melon", "corn", "tomato", "pumpkin"][(c + r) % 4], "planted_at": 0.0})
	await start({"farm_size": 7, "guide_done": true, "gold": 500, "level": 6, "xp": 120, "barn": {"col": 5, "row": 1, "crops": {}}, "plots": plots})
	var home: Vector2i = FarmMap.to_cell(farm._farmer.position)
	ok(farm.barn == null or not farm.barn_cells.has_point(home), "farmer beside the barn at %s" % home)
	ok(not farm.plots.has(home), "farmer off the plots")
	for i in 40:
		if farm.plots.has(FarmMap.to_cell(farm._random_spot())): ok(false, "strolls onto a plot"); break
	ok(true, "strolls on free grass")
	for i in 3: farm.army.add(Zombie.new([&"brutus", &"drizzle", &"pip"][i]))
	farm._show_army(); await wait(0.2)
	farm._farmer.position = farm.plots[Vector2i(2, 2)].position + Vector2(20, 90); await wait(0.6)
	ok(farm._farmer.modulate.a < 0.5, "see-through in front of a ripe crop"); await shot("t_ripe")
	farm._farmer.position = Vector2(0, -900); await wait(0.5); ok(farm._farmer.modulate.a == 1.0, "solid again")
	ok(farm._level._text.text == "Level 6: 120 / 380", farm._level._text.text)
	farm._hint.text = "Welcome back to your farm!"; await wait(0.1); ok(farm._hint.visible, "message shows")
	for words in ["Placement cancelled.", "Every zombie and mutation there is. The dark ones are still waiting to be grown.", "Barn built! Tap it to sell what you harvest."]:
		farm._hint.text = words; await wait(0.1); var r: Rect2 = farm._hint.get_global_rect()
		ok(absf(r.get_center().x - 540.0) < 2.0 and absf(r.end.y - 1652.0) < 2.0 and r.size.x < 1000 and r.size.y < 200, "message in the middle %s" % r); await shot("t_message")
	farm._settings_panel.open(); await wait(0.3); ok(not farm._hint.visible, "message waits behind a window"); farm._settings_panel.dismiss(); await wait(0.2)
	ok(farm._hint.visible, "and comes back"); await wait(Message.SECONDS); ok(not farm._hint.visible, "then goes away")
	farm._builder.start_editing(); await wait(Message.SECONDS + 1); ok(farm._hint.visible, "instructions stay"); farm._cancel()
	var a := Zombie.new(&"brutus"); var b := Zombie.new(&"drizzle"); var c := Zombie.new(&"shambo")
	var fa := Fighter.from_zombie(a, false); var fb := Fighter.from_zombie(b, false); fa.dealt = 42; fb.dealt = 0
	farm._results_panel.open("Victory!", "You brought home 140 gold and a brain!", [a, b, c] as Array[Zombie], [fa, fb] as Array[Fighter], [a] as Array[Zombie])
	await wait(0.4); ok(farm._results_panel._grid.get_child_count() == 3, "everyone is in the results"); await shot("t_results"); fa.free(); fb.free()
	ok(farm._results_panel._look == &"victory", "a sign for the victory"); farm._results_panel.set_look(&"defeat"); await frames(2)
	ok(farm._results_panel._title.get_global_rect().size.x < farm._results_panel._panel.size.x and farm._results_panel._sign.visible, "and one for a defeat, inside the window")
	farm._results_panel.dismiss(); ok(farm._results_panel._is_leaving, "window fades"); await wait(0.3); ok(not farm._results_panel.visible, "and is gone")
	farm._settings_panel.open(); await frames(2); farm._settings_panel.dismiss(); farm._settings_panel.open(); await wait(0.4)
	ok(farm._settings_panel.visible and farm._settings_panel.modulate.a == 1.0, "opened again while closing"); farm._settings_panel.dismiss(); await wait(0.3)
	var had: int = farm.inventory.gold; farm._earn_gold(200); await wait(0.2)
	ok(farm._gold._counted > had and farm._gold._counted < had + 200, "gold counts up"); await shot("t_coins")
	await wait(1.2); ok(farm._gold._amount.text == str(had + 200), "to the full amount")
	ok(not farm._hud.get_children().any(func(c): return c is FlyingCoins), "coins are gone")
	farm._gain_xp(300); await wait(0.9); ok(farm._hud.get_children().any(func(c): return c is Confetti), "confetti"); await shot("t_confetti")
	await wait(3); ok(not farm._hud.get_children().any(func(c): return c is Confetti), "confetti is gone"); farm._level_panel.dismiss()
	teaches = true
	for menu in [&"", &"shop"]:
		await start({"farm_size": 5, "gold": 500, "level": 2, "barn": {"col": 1, "row": 1, "crops": {}}, "structures": [{"id": "shop", "col": 4, "row": 4, "flipped": false}], "records": {"crops_harvested": 5, "gold_earned": 40}})

		for d in farm._hud.get_children(): if d is Dialog and d.visible: d.dismiss()
		if menu != &"": farm._toggle_menu(menu)
		await wait(0.6); print(farm._guide._text.text, hand())
		ok(farm._guide.pointer.visible, "hand shows")
		for part in farm._busy_places(): if hand().intersects(part): ok(false, "hand covers %s" % part)
		await shot("t_hand_%s" % ("store" if menu else "farm"))
	finish()
