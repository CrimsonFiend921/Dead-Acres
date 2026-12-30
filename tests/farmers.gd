extends "res://tests/base.gd"
# The man or the woman as the farmer: asked once, switched in Settings, saved.
func panel() -> Node: return farm._farmer_panel
func _initialize() -> void:
	chooses = true
	takes_time = true
	await start({}); await wait(0.3); await shot("f_ask")
	ok(panel().visible, "a new farm asks who runs it")
	await tap("Woman"); await wait(0.4); await shot("f_woman")
	ok(not panel().visible and farm.outfit.person == &"woman", "the woman is chosen")
	ok(farm._farmer.sprite_frames == Sprites.character("woman"), "and stands on the farm")
	farm._saver.save_now(); await start(SaveFile.read()); ok(not panel().visible and farm.outfit.person == &"woman", "never asked again")
	farm._settings_panel.open(); await wait(0.4); await shot("f_settings")
	ok(farm._settings_panel._panel.get_global_rect().size.y < 1900, "Settings fit the screen: %s" % farm._settings_panel._panel.size)
	await tap("Man"); await wait(0.2); ok(farm.outfit.person == &"man", "switched in Settings"); farm._settings_panel.dismiss(); await wait(0.3)
	# An older farm, from before the choice
	await start({"farm_size": 6, "guide_done": true, "gold": 900, "level": 6, "worn": {"hat": "hat_straw", "shirt": "shirt_cream"}, "barn": {"col": 0, "row": 0, "crops": {}},
		"plots": [{"col": 3, "row": 3, "state": "EMPTY", "crop": "", "planted_at": 0.0}]}); await wait(0.3)
	ok(panel().visible and not farm._daily_panel.visible, "an old farm asks too"); await tap("Man"); await wait(0.4)
	if farm._daily_panel.visible: farm._daily_panel.dismiss()
	await wait(0.3); ok(farm.outfit.worn[&"hat"] == &"hat_farm" and farm.outfit.worn[&"shirt"] == &"shirt_farm", "in the clothes of the new farmer")
	await click(at(Vector2i(3, 3))); await wait(0.9); await shot("f_plow"); ok(farm._farmer.animation == &"dig", "works with the fork")
	for id in [&"hat_cowboy", &"shirt_blue"]: farm.inventory.gold = 900; farm._dress(id)
	farm._farmer.work_at(farm._farmer.position, &"celebrate"); await wait(0.15); await shot("f_hop"); await wait(1); ok(farm._farmer.animation == &"idle", "hops for joy and rests")
	var look := 0
	for id in [&"hat_none", &"shirt_none", &"overalls_none", &"tool_gold", &"overalls_brown", &"hat_farm"]:
		farm.inventory.gold = 2000; farm._dress(id); await wait(0.1); await shot("f_wear_%d" % look); look += 1
	ok(farm.outfit.worn[&"shirt"] == &"shirt_none", "undershirt under brown overalls")
	farm._saver.save_now()
	# From the intro screen
	farm._go_home(); await frames(5); current_scene._settings_panel.open(); await wait(0.4); await tap("Woman"); await shot("f_intro")
	ok(SaveFile.read()["farmer"] == "woman", "switched from the intro screen"); farm = null
	# The defenders
	await start({"farm_size": 6, "guide_done": true, "level": 9, "farmer": "man", "records": {"invasions_won": 9}})
	farm._hud.hide(); farm._farmer.hide()
	var x := 0
	for id in Rival.ALL:
		for i in 4:
			var f := Fighter.farmhand(Rival.HAND, i == 2, Rival.ALL[id]["worn"], Outfit.PEOPLE[i % 2]); farm.add_child(f); f.position = farm._camera.position + Vector2(-520 + i * 220, -400 + x * 420); f._sprite.play(["idle", "walk", "jab", "walk"][i]); f._sprite.pause()
		if Rival.ALL[id].has("boss"):
			var b := Fighter.boss(Rival.HAND, Rival.ALL[id]["boss"]); farm.add_child(b); b.position = farm._camera.position + Vector2(440, -400 + x * 420)
		x += 1
	await wait(0.2); await shot("f_defenders"); ok(true, "defenders in their own clothes")
	finish()
