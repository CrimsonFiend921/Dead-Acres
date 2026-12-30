extends "res://tests/base.gd"
## Harvest all, dust and swaying crops, and the larger text.


func _initialize() -> void:
	takes_time = true
	var plots := []
	for i in 9:
		plots.append({"col": 2 + i % 3, "row": 2 + i / 3, "state": "READY" if i < 7 else "GROWING",
			"crop": "corn", "planted_at": Time.get_unix_time_from_system() - 10, "grow_seconds": 300})
	var save := {"farm_size": 6, "level": 5, "gold": 100, "barn": {"col": 0, "row": 0, "crops": {}}, "plots": plots,
		"present_day": "2099-01-01"}
	await start(save)
	await shot("a_field")
	farm._toggle_menu(&"tools")
	await wait(0.4)
	ok(farm._tools._harvest.disabled, "locked at level 5")
	save["level"] = 6
	await start(save)
	farm._toggle_menu(&"tools")
	await wait(0.4)
	await shot("a_tools")
	await tap("Harvest all")
	await wait(9.0)
	ok(farm.barn.crops.get(&"corn", 0) == 7, "seven in the barn: %s" % farm.barn.crops)
	ok(farm._ripe_cells().is_empty() and "7 crops" in farm._hint.text, farm._hint.text)
	# A full barn stops it.
	await start(save)
	farm.barn.crops[&"carrot"] = farm.barn.capacity() - 3
	farm._harvest_all()
	await wait(6.0)
	ok(farm.barn.stored() == farm.barn.capacity() and farm._ripe_cells().size() == 4, "stops at a full barn")
	farm._work(farm._ripe_cells()[0])
	farm.plots.values()[0].set_state(Plot.State.EMPTY)
	farm.plots.values()[0].tap(&"carrot")
	await wait(0.15)
	await shot("a_dust")
	await wait(1.5)
	# Larger text
	farm._settings_panel.open()
	await wait(0.3)
	await tap("Larger text: off")
	await wait(0.4)
	farm = current_scene
	ok(GameSettings.has_large_text() and farm._settings_panel.visible, "larger text, settings open again")
	ok(farm.barn.stored() == farm.barn.capacity(), "farm kept")
	await shot("a_large")
	await tap("Larger text: on")
	await wait(0.3)
	ok(not GameSettings.has_large_text(), "normal text again")
	finish()
