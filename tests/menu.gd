extends "res://tests/base.gd"
# The planks: everything is in their menu, and the farm keeps the Store, the pencil and the seed.
func open() -> void: await tap("Menu"); await wait(0.3)
func _initialize() -> void:
	await start({"farm_size": 7, "guide_done": true, "farmer": "man", "level": 8, "gold": 900, "owned": {"corn": 9}, "barn": {"col":0,"row":0,"crops":{"carrot": 5}},
		"plots": [{"col": 3, "row": 3, "state": "GROWING", "crop": "corn", "planted_at": Time.get_unix_time_from_system(), "grow_seconds": 300}]})
	await wait(0.3); await shot("n_farm"); ok(find_button("Seeds") == null and find_button("Store") != null, "the farm is clear")
	for menu: StringName in farm._icons._buttons:
		var names: Array = farm._icons._buttons[menu].get_children().filter(func(child: Node) -> bool: return child is Label and child.visible)
		ok(names.size() == 1 and names[0].text == farm._icons.TITLES[menu], "a sign with the name for %s" % menu)
	await open(); await shot("n_open"); ok(farm._icons.is_open, "open")
	var screen := Rect2(Vector2.ZERO, root.get_visible_rect().size); var inside := true
	for b in farm._icons._panel.find_children("*", "BaseButton", true, false): inside = inside and screen.encloses(b.get_global_rect())
	ok(inside and screen.encloses(farm._icons._panel.get_global_rect()), "fits the screen: %s" % farm._icons._panel.get_global_rect())
	await click(Vector2(200, 600)); await wait(0.3); ok(not farm._icons.is_open and farm.mode == farm.Mode.WORK, "a tap beside it closes it and does nothing else")
	for menu in ["Seeds", "Building", "Tools", "Zombies", "Invasion", "Closet", "Zompedia"]:
		await open(); await tap(menu); await wait(0.4); ok(farm._menu.current == StringName(menu.to_lower()) and not farm._icons.is_open, menu)
		if menu == "Tools": await shot("n_tools")
		farm._menu.close(); await wait(0.3)
	var panels := {"Goals": farm._goals_panel, "High Score": farm._records_panel, "Settings": farm._settings_panel}
	for title in panels:
		await open(); await tap(title); await wait(0.4); ok(panels[title].visible, title)
		if title == "High Score": await shot("n_score")
		panels[title].dismiss(); await wait(0.3)
	await open(); farm._go_back(); ok(not farm._icons.is_open, "the back button closes it"); await wait(0.3)
	await tap("SeedInUse"); await wait(0.4); ok(farm._menu.current == &"seeds", "the seed in use opens the seeds"); await tap("Corn"); await wait(0.4)
	ok(farm._icons._seed_count.text == "9", "nine corn seeds left"); await shot("n_corn")
	await tap("SeedInUse"); await wait(0.4); await tap("Carrot"); await wait(0.4); ok(farm._icons._seed_count.text == "", "carrots are free")
	await open(); await tap("Tools"); await wait(0.4); await tap("Move"); await wait(0.4); ok(farm.mode == farm.Mode.EDIT and not farm._icons.visible, "Move edits the farm"); await shot("n_move"); farm._cancel(); await wait(0.2)
	await open(); await tap("Home"); await frames(5); ok(current_scene != farm, "back to the title screen"); farm = null
	finish()
