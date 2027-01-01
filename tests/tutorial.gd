extends "res://tests/base.gd"
# A new player who only does what the arrow says.
var last := ""
func target() -> Vector2:
	var r: Rect2 = farm._guide.pointer.target
	return r.get_center() + (Vector2(0, 14) if r.size == Vector2.ZERO else Vector2.ZERO)
func say() -> void:
	var t: String = farm._guide._text.text if farm._guide.visible else "-"
	if t != last: print("  > ", t, "  @", farm._guide.pointer.position if farm._guide.pointer.visible else "")
	last = t
func follow(until: Callable, name: String, limit := 40) -> void:
	for i in limit:
		if until.call(): ok(true, name); return
		await wait(0.4); say()
		if farm._barn_panel.visible: await shot("g_barnpanel"); await tap("Sell all"); await wait(0.2); farm._barn_panel.dismiss(); continue
		for d in farm._hud.get_children(): if d is Dialog and d.visible: d.dismiss()
		if farm._guide._got_it.visible and farm._guide.visible: await click(farm._guide._got_it.get_global_rect().get_center()); continue
		if farm._guide.pointer.visible: await click(target())
		for p in farm.plots.values(): if p.is_growing(): p.planted_at -= 16
	print("mode ", farm.mode, " ", farm.placing, " ", farm._hint.text)
	ok(false, name)
func _initialize() -> void:
	teaches = true
	await start({}); await wait(0.3); await shot("g_1"); say()
	await click(target()); await wait(0.5); await shot("g_2"); say()
	await click(target()); await wait(0.5); await shot("g_3"); say()
	await follow(func(): return farm.barn != null, "barn"); await wait(0.6); await shot("g_4")
	await follow(func(): return farm.records.count(&"crops_harvested") > 0, "harvest"); await wait(0.5); await shot("g_5")
	await follow(func(): return farm.records.count(&"gold_earned") > 0, "sold"); await wait(0.5); await shot("g_6")
	farm._gain_xp(30); await wait(0.5); farm._level_panel.dismiss(); farm._earn_gold(500); await wait(0.5); await shot("g_7")
	await follow(func(): return not farm.army.zombies.is_empty() or farm.structures.values().any(func(s): return s is Grave and not s.is_empty()), "buried"); await wait(.4); say(); await shot("g_8")
	for s in farm.structures.values(): if s is Grave: s.finish_now()
	await follow(func(): return farm.army.zombies.size() == 1, "raised"); await wait(.5); for d in farm._hud.get_children(): if d is Dialog and d.visible: d.dismiss()
	await wait(.4); say()
	for i in 2: farm.army.add(Zombie.new(&"drizzle"))
	await wait(.4); await follow(func(): return farm._invasion != null, "invaded")
	var inv = farm._invasion; ok(inv.lessons.size() == 2, "battle lessons"); var lessons = inv.lessons.duplicate(); inv.lessons.clear(); await wait(5)
	for f in inv.zombies: f.is_focused = true
	for f in inv.zombies: f.wake()
	inv.lessons.assign(lessons); inv.zombies[1].position.x = -50; inv.zombies[1].start_dreaming(); await wait(0.1); ok(inv._pupil == null, "no lesson outside the screen"); inv.zombies[1].position.x = 300; await wait(0.3); ok(inv._pupil == inv.zombies[1], "pauses: " + inv._hint.text); await shot("g_9"); await click(inv._pointer.position + Vector2(0,40)); ok(inv._pupil == null and not inv.zombies[1].is_dreaming(), "woken")
	for i in 60:
		if inv._pupil: break
		for f in inv.zombies: f.health = 60; f.charge = 1.0
		await wait(0.2)
	ok(inv._pupil != null, inv._hint.text); await shot("g_10"); await click(inv._pointer.position + Vector2(0,40)); ok(inv._pupil == null and inv.moves_used == 1, "move used")
	inv._end(true); await wait(2.4); farm._results_panel.dismiss(); await wait(0.4); ok(farm._guide.is_done, "finished"); say()
	for m in [&"closet", &"zompedia", &"tools"]:
		farm._toggle_menu(m); await wait(0.5); say(); ok(farm._guide.visible, "tip %s" % m)
		if m == &"closet": await shot("g_11")
		farm._menu.close(); await wait(0.3); farm._toggle_menu(m); await wait(0.4); ok(not farm._guide.visible, "once"); farm._menu.close(); await wait(0.3)
	farm._saver.save_now(); ok(SaveFile.read()["tips_seen"].size() >= 6, "saved tips %s" % [SaveFile.read()["tips_seen"]])
	await tap("Turn off tutorials") if false else null
	farm._settings_panel.open(); await wait(0.4); await shot("g_12"); await tap("Tutorials"); await tap("Tutorials"); farm._settings_panel.dismiss(); await wait(.3); ok(not farm._guide.visible and &"closet" in farm._guide.seen, "nothing is explained again")
	# an older farm like Jon's: plot with a ripe carrot, no barn, guide skipped
	await start({"farm_size": 4, "crops_planted": 1, "guide_done": true, "plots": [{"col": 2, "row": 2, "state": "READY", "crop": "carrot", "planted_at": 0.0}]})
	ok(farm.barn == null and not farm._guide.is_done, "guide comes back"); await wait(0.3); say(); await shot("g_13"); await follow(func(): return farm.records.count(&"gold_earned") > 0, "old farm")
	finish()
