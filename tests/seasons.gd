extends "res://tests/base.gd"
## The crop of each season, holidays, clothes with patterns and hats for zombies.

const SAVE := {"farm_size": 7, "level": 5, "gold": 5000, "brains": 20, "present_day": "2099-01-01",
	"barn": {"col": 0, "row": 0, "crops": {}}, "plots": [{"col": 3, "row": 4, "state": "PLOWED", "crop": ""}],
	"army": [{"type": "shambo", "mutation": "", "meal": "", "helping": false, "back_at": 0},
		{"type": "drizzle", "mutation": "corn", "meal": "", "helping": false, "back_at": 0},
		{"type": "brutus", "mutation": "", "meal": "", "helping": false, "back_at": 0}]}


func _initialize() -> void:
	ok(Holidays.on(1031) == &"fright" and Holidays.on(1229) == &"frost" and Holidays.on(102) == &"frost" \
		and Holidays.on(107) == &"" and Holidays.on(900) == &"", "dates")
	for season: StringName in Seasons.CROPS:
		var crop := Seasons.CROPS[season]
		Seasons.forced = season
		Holidays.forced = &"frost" if season == &"winter" else Holidays.NONE
		await start(SAVE.duplicate(true))
		farm._toggle_menu(&"shop")
		await wait(0.4)
		var shown: int = farm._shop._cards.values().filter(func(card: Control) -> bool: return card.visible).size()
		ok(farm._shop._cards[crop].visible and shown == (45 if season == &"winter" else 44) + 1 + DecorSets.ALL.size() * 6, "%s sells %s, %d cards" % [season, crop, shown])
		await shot("s_store_" + season)
		farm._buy(crop)
		farm._toggle_menu(&"seeds")
		await wait(0.4)
		await shot("s_seeds_" + season)
		farm._seeds._choose(crop)
		farm._menu.close()
		await wait(0.4)
		await click(at(Vector2i(3, 4)))
		await wait(0.3)
		var plot: Plot = farm.plots[Vector2i(3, 4)]
		ok(plot.crop_id == crop, "planted")
		plot.planted_at -= 30 * 60
		await wait(0.2)
		await shot("s_ripe_" + season)
		await click(at(Vector2i(3, 4)))
		ok(farm.barn.crops.get(crop, 0) == 1, "harvested")
	# The last one was winter, with its holiday.
	farm._shop.show_item(&"lit_tree")
	farm._toggle_menu(&"shop")
	await wait(0.4)
	await shot("s_decor")
	farm._buy(&"lit_tree")
	ok(farm.inventory.amount(&"lit_tree") == 1, "tree bought")
	farm._toggle_menu(&"building")
	farm._building.show_tab("Decor")
	await wait(0.4)
	await shot("s_building")
	farm._menu.close()
	for id: StringName in Outfit.CLOTHES:
		if id in [&"hat_cozy", &"hat_witch", &"shirt_plaid", &"overalls_dots", &"tool_rainbow"]: farm._dress(id)
	for tab in ["Hats", "Shirts", "Overalls", "Tools"]:
		farm._toggle_menu(&"closet") if farm._menu.current.is_empty() else null
		farm._closet.show_tab(tab)
		await wait(0.4)
		await shot("s_closet_" + tab)
	ok(farm._closet._cards[&"hat_cozy"].visible and not farm._closet._cards[&"hat_bunny"].visible, "only this holiday's hat")
	farm._menu.close()
	await wait(0.3)
	var zombie: Zombie = farm.army.zombies[1]
	farm._zombie_panel.open(zombie, farm.barn, 3)
	await wait(0.3)
	await shot("s_panel")
	await click(farm._zombie_panel._hat.get_global_rect().get_center())
	ok(zombie.hat != &"" and zombie.hat != &"hat_straw", "wears %s" % zombie.hat)
	farm._zombie_panel.dismiss()
	farm.army.zombies[0].hat = &"hat_witch"
	farm.army.zombies[2].hat = &"hat_cozy"
	await wait(1.0)
	await shot("s_farm")
	farm._saver.save_now()
	ok(SaveFile.read()["army"][1]["hat"] == String(zombie.hat), "hat saved")
	await start(SaveFile.read())
	ok(farm.army.zombies[1].hat == zombie.hat and farm.outfit.is_worn(&"shirt_plaid"), "and loaded")
	farm._keeper.invade(farm.army.zombies)
	await wait(4.0)
	await shot("s_battle")
	finish()
