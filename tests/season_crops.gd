extends "res://tests/base.gd"
## Crops grow faster in their season, and sell for more in the one across the clock.

const SAVE := {"farm_size": 7, "level": 12, "gold": 5000, "present_day": "2099-01-01", "guide_done": true, "crops_planted": 9, "records": {"crops_harvested": 5},
	"barn": {"col": 0, "row": 0, "crops": {"corn": 10, "carrot": 10, "potato": 4, "pumpkin": 3, "melon": 2}}, "owned": {"corn": 5, "potato": 5},
	"plots": [{"col": 3, "row": 4, "state": "PLOWED", "crop": ""}, {"col": 5, "row": 4, "state": "PLOWED", "crop": ""}]}


func _initialize() -> void:
	has_season_bonus = true
	Seasons.has_bonuses = true
	for id in Prices.CROPS:
		ok(not Seasons.of(id).is_empty(), "%s belongs to %s" % [id, Seasons.of(id)])
		for season in Seasons.ORDER:
			Seasons.forced = season
			var is_own := Seasons.CROPS.values().has(id)
			var is_in := Seasons.of(id) == season
			var is_peak := Seasons.ORDER.find(season) == posmod(Seasons.ORDER.find(Seasons.of(id)) + 2, 4)
			var is_right := Prices.of_crop(id) >= Prices.CROPS[id] and Seasons.grow_time(id) <= 1.0 \
				and (Prices.of_crop(id) > Prices.CROPS[id]) == (not is_own and is_peak) and (Seasons.grow_time(id) < 1.0) == (not is_own and is_in)
			if not is_right:
				ok(false, "%s in %s" % [id, season])
	Seasons.forced = &"autumn"
	ok(Prices.of_crop(&"carrot") == 3 and Prices.of_crop(&"corn") == 10 and Prices.of_crop(&"grapes") == 24, "prices in autumn")
	Seasons.forced = &"summer"
	ok(Prices.of_crop(&"carrot") == 2 and Prices.of_crop(&"pumpkin") == 60 and Prices.of_crop(&"garlic") == 198 and Prices.of_crop(&"corn") == 10 and Prices.of_crop(&"melon") == 24, "prices in summer")

	await start(SAVE.duplicate(true))
	farm._work(Vector2i(3, 4), true, &"corn")
	farm._work(Vector2i(5, 4), true, &"potato")
	ok(farm.plots[Vector2i(3, 4)].grow_seconds == 225.0, "corn is quick in summer: %s" % farm.plots[Vector2i(3, 4)].grow_seconds)
	ok(farm.plots[Vector2i(5, 4)].grow_seconds == 2700.0, "potatoes take as long as ever")
	farm._toggle_menu(&"seeds")
	await wait(0.4)
	await shot("b_seeds")
	ok(signs(&"corn") == [true, false] and signs(&"potato") == [false, false] and signs(&"melon") == [false, false], "only a stopwatch on the seeds in summer")
	Seasons.forced = &"autumn"
	farm._follow_season()
	await wait(0.2)
	await shot("b_seeds_autumn")
	ok(signs(&"corn") == [false, false] and signs(&"potato") == [false, true] and signs(&"pumpkin") == [true, false], "and a tag for what sells best in autumn")
	Seasons.forced = &"summer"
	farm._follow_season()
	ok(farm._seeds.describe(&"corn") == "4m, +7 gold", farm._seeds.describe(&"corn"))
	farm._menu.close()
	await wait(0.4)
	farm._toggle_menu(&"shop")
	await wait(0.4)
	for id: StringName in [&"corn", &"potato", &"melon"]:
		farm._shop.choose(id)
		await wait(0.1)
		print(farm._shop.bar._about.text)
		await shot("b_shop_" + id)
		ok(farm._shop.bar.size.y <= BuyBar.HEIGHT and (("25%" in farm._shop.bar._about.text) == (id == &"corn")), "described %s" % id)
	farm._menu.close()
	await wait(0.4)
	farm._barn_panel.open(farm.barn, 0, farm._kept_crops(), 12)
	await wait(0.4)
	ok(farm._barn_panel._rows[&"pumpkin"]["each"].text == "60 each" and farm._barn_panel._rows[&"corn"]["each"].text == "10 each", "prices in the barn")
	await shot("b_barn")
	Seasons.forced = &"winter"
	farm._follow_season()
	ok(farm._barn_panel._rows[&"corn"]["each"].text == "12 each, +20%" and farm._barn_panel._rows[&"pumpkin"]["each"].text == "60 each", "and they change with the season")
	var before: int = farm.inventory.gold
	farm._sell(&"corn", 10)
	ok(farm.inventory.gold == before + 120, "sold for more")
	farm._barn_panel.dismiss()
	await wait(0.4)
	farm._season_panel.open(12)
	for season in Seasons.ORDER:
		farm._season_panel.show_season(season)
		await wait(0.3)
		var quick: Node = farm._season_panel.find_child("Quick", true, false)
		var scarce: Node = farm._season_panel.find_child("Scarce", true, false)
		ok(quick.get_child_count() == Seasons.OF_CROP.values().count(season) and scarce.get_child_count() == Seasons.OF_CROP.values().count(Seasons.peak(season)), "crops of %s" % season)
		await shot("b_panel_" + season)
	await turn(true)
	await wait(0.4)
	await shot("b_wide")
	ok(root.get_visible_rect().encloses(farm._season_panel._panel.get_global_rect()), "fits sideways")
	finish()


## Whether a seed shows the stopwatch, and the green tag.
func signs(id: StringName) -> Array:
	return [farm._seeds._cards[id]._bonus.visible, farm._seeds._cards[id]._tag.visible]
