extends "res://tests/base.gd"
func _initialize() -> void:
	# a new player
	await start({})
	farm._builder.place_barn(Rect2i(0,0,2,2))
	ok(not farm._daily_panel.visible, "no present yet")
	farm._saver._is_save_due = true; farm._saver.save_now(); change_scene_to_file("res://scenes/farm.tscn"); await frames(4); farm = current_scene
	await wait(0.4); ok(farm._daily_panel.visible, "present waits"); await shot("s5_daily")
	await tap("Open today's present"); ok(farm.inventory.gold == 80 and not farm.daily.is_waiting(), "present")
	# closet
	farm.inventory.gold = 5000; farm.inventory.brains = 30; farm.experience.level = 8; farm.inventory.changed.emit()
	farm._toggle_menu(&"closet"); await wait(0.4)
	await tap("Party hat"); await tap("Buy"); ok(farm.outfit.is_worn(&"hat_party") and farm.inventory.gold == 4800, "hat bought"); 
	farm._dress(&"shirt_pink"); farm._dress(&"overalls_green"); farm._dress(&"tool_gold")
	farm._farmer.stop(); farm._farmer.animation = &"idle"; farm._farmer.frame = 0; await shot("s5_closet"); farm._closet.show_tab("Overalls"); await shot("s5_overalls"); farm._menu.close(); await wait(0.3)
	# all hats on all frames
	farm._hud.hide(); farm._farmer.hide(); farm._light.color = Color.WHITE
	var y := 0
	for hat in Outfit.of_kind(&"hat"):
		var x := 0
		for pose in [["idle",0,"man"],["walk",1,"man"],["plant",0,"man"],["plant",1,"man"],["idle",0,"woman"],["walk",0,"woman"],["plant",0,"woman"],["plant",1,"woman"]]:
			var f := Farmer.new(); farm.add_child(f); var o := Outfit.new(); o.person = pose[2]; o.add(&"shirt_red"); o.add(&"overalls_purple"); o.add(&"tool_gold"); o.wear(&"shirt_red"); o.wear(&"overalls_purple"); o.wear(&"tool_gold"); o.wear(hat); f.wear(o)
			f.stop(); f.animation = pose[0]; f.frame = pose[1]; f.position = farm._camera.position + Vector2(-600 + x*170, -960 + y*180); f._clothes._follow(); f.set_process(false); x += 1
		y += 1
	await shot("s5_hats")
	farm._hud.show(); for c in farm.get_children(): if c is Farmer: c.queue_free()
	farm._farmer.show()
	# dog
	farm._toggle_menu(&"shop"); farm._shop.show_tab("Farm"); await wait(0.3); await tap("Dog house"); await tap("Buy"); farm._move_in(&"dog"); ok(farm.dog != null, "dog"); await shot("s5_store"); farm._menu.close(); await wait(0.3)
	farm.dog.point_at(Vector2i(4,1)); await wait(5); await shot("s5_dog")
	var before := [farm.inventory.gold, farm.inventory.brains, farm.inventory._amounts.duplicate()]
	await click(at(Vector2i(4,1))); ok(farm.dog.finds == 1 and [farm.inventory.gold, farm.inventory.brains, farm.inventory._amounts] != before, farm._hint.text)
	farm.dog.point_at(Vector2i(4,1)); farm._builder.add_plot(Vector2i(4,1)); farm._saver.save_soon(); ok(farm.dog.spot == Ground.NO_CELL and farm.dog.finds == 1, "spot built over")
	await tap("Close") if false else null
	farm._settings_panel.open(); await wait(0.3); await shot("s5_settings"); 
	var slider: Control = farm._settings_panel._sliders["Music"]
	await click(slider.get_global_rect().get_center()); ok(GameSettings.volume("Music") == 50, "a tap in the middle of the slider: %d" % GameSettings.volume("Music"))
	await click(slider.get_global_rect().get_center() + Vector2(slider.get_global_rect().size.x / 2.0 - 4.0, 0)); ok(GameSettings.volume("Music") == 100, "and at its end")
	farm._settings_panel.dismiss()
	farm._saver._is_save_due = true; farm._saver.save_now(); farm._go_home(); await frames(5)
	await click(current_scene.get_node("Buttons/HighScore").get_global_rect().get_center()); await wait(0.4); ok(current_scene._records_panel.visible, "records"); await shot("s5_records")
	current_scene._records_panel.dismiss()
	change_scene_to_file("res://scenes/farm.tscn"); await frames(4); farm = current_scene
	ok(farm.outfit.is_worn(&"tool_gold") and farm.dog != null and farm.dog.finds == 1, "reload clothes, dog")
	farm._settings_panel.open(); await wait(0.3); await tap("Delete this farm"); await tap("Your farm will be gone. Tap again"); await tap("Last chance! Tap to delete the farm"); await frames(5)
	farm = current_scene; ok(farm.barn == null and farm.inventory.gold == 50 and SaveFile.read().is_empty(), "started over")
	finish()
