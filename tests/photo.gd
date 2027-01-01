extends "res://tests/base.gd"
## The farm without its buttons, for a picture.
func _initialize() -> void:
	await start({"farm_size": 7, "level": 12, "gold": 100, "present_day": "2099-01-01", "barn_level": 1, "tips_seen": ["season_clock", "season_crops", "reminders", "night"],
		"barn": {"col": 0, "row": 0, "crops": {}}, "army": [Zombie.new(&"brutus").to_save(), Zombie.new(&"drizzle").to_save()],
		"plots": [{"col": 3, "row": 3, "state": "READY", "crop": "corn", "planted_at": 0}, {"col": 4, "row": 3, "state": "READY", "crop": "tomato", "planted_at": 0}]})
	farm._icons.set_open(true); await wait(0.4); await shot("ph_menu")
	await tap("Farm photo"); await wait(0.3)
	ok(farm._photo_mode != null and not farm._hud.visible, "only the farm is left")
	await shot("ph_mode")
	await click(at(Vector2i(3, 3)))
	ok(farm.plots[Vector2i(3, 3)].state == Plot.State.READY, "a tap harvests nothing")
	if DisplayServer.get_name() != "headless":
		RenderingServer.render_loop_enabled = true
		farm._photo_mode.take()
		await wait(1.0)
		ok(farm._photo_mode._is_showing and farm._photo_mode._photo.texture != null, farm._photo_mode._hint.text)
		await shot("ph_taken")
		RenderingServer.render_loop_enabled = true
		farm._go_back()
		ok(not farm._photo_mode._is_showing, "one step back")
	farm._go_back(); await wait(0.2)
	ok(farm._photo_mode == null and farm._hud.visible and farm.mode == 0, "back on the farm")
	await click(at(Vector2i(3, 3)))
	ok(farm.plots[Vector2i(3, 3)].state != Plot.State.READY, "which works again")
	finish()
