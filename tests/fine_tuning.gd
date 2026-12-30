extends "res://tests/base.gd"
## Small things that went wrong with a full barn, long messages and large amounts.


func _initialize() -> void:
	var crops := {}
	for id: String in ["carrot", "corn", "tomato", "potato", "pumpkin", "strawberry", "melon", "grapes", "cabbage", "chili", "eggplant", "garlic"]:
		crops[id] = 5
	await start({"farm_size": 6, "level": 20, "gold": 16500, "present_day": "2099-01-01",
		"barn": {"col": 0, "row": 0, "crops": crops}, "barn_level": 2,
		"plots": [{"col": 3, "row": 3, "state": "GROWING", "crop": "corn", "planted_at": Time.get_unix_time_from_system(), "grow_seconds": 900}]})
	ok(farm._gold._amount.text in ["16,500", "16.500"], "a mark between the thousands: %s" % farm._gold._amount.text)
	# A barn with every crop still fits, with what it holds first.
	var barn: Control = farm._barn_panel
	farm._barn_panel.open(farm.barn, farm.inventory.gold, farm._kept_crops(), farm.experience.level)
	await wait(0.4)
	await shot("k_barn")
	ok(barn._panel.size.y < 1750 and barn._panel.size.x < 1000 and barn._turn.visible, "the full barn fits: %s" % barn._panel.size)
	ok(barn._order.back() == &"sunflower", "what the barn doesn't have comes last")
	await tap("Sell all")
	await wait(0.2)
	ok(barn._rows[&"carrot"]["row"].visible and not farm.barn.crops.get(&"carrot", 0), "a sold crop keeps its place")
	await tap(barn._turn.text)
	await wait(0.2)
	await shot("k_barn_2")
	ok(barn._rows[&"garlic"]["row"].visible and not barn._rows[&"carrot"]["row"].visible, "the rest is on the next page")
	farm._barn_panel.dismiss()
	await wait(0.3)
	# Long messages stay clear of the Close button.
	farm._toggle_menu(&"shop")
	farm._shop.show_tab("Farm")
	farm._buy(&"zomb_gro")
	await wait(0.4)
	await shot("k_store")
	var title: Label = farm._menu._stall.title
	ok(title.get_minimum_size().x <= 832, "the message fits: %d" % title.get_minimum_size().x)
	farm._toggle_menu(&"closet")
	await wait(0.4)
	await shot("k_closet")
	farm._menu.close()
	await wait(0.3)
	# The farmer turns see-through in front of the time a crop needs.
	farm._farmer.position = farm.plots[Vector2i(3, 3)].position + Vector2(0, 20)
	farm.plots[Vector2i(3, 3)].peek()
	await wait(0.4)
	ok(farm._farmer.modulate.a < 0.9, "the farmer doesn't hide the time")
	farm._settings_panel.open()
	await wait(0.4)
	await shot("k_settings")
	ok(farm._settings_panel._panel.size.y < 1700, "Settings have room to spare: %s" % farm._settings_panel._panel.size)
	finish()
