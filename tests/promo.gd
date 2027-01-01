extends "res://tests/base.gd"
# Promo codes in Settings: wrong ones, the two test codes, and once per farm.
func enter(code: String) -> void: farm._settings_panel._code.text = code; await tap("Use"); await wait(0.1)
func answer() -> String: return farm._settings_panel._code_answer.text
func _initialize() -> void:
	for code in PromoCodes.CODES:
		var reward := PromoCodes.CODES[code]
		ok(code == PromoCodes.clean(code) and not reward.has("unlimited_gold") and not reward.has("max_level"), "%s is a code for players" % code)
	PromoCodes.test_codes = {}
	await start({"farm_size": 6, "guide_done": true, "farmer": "man", "gold": 40})
	farm._settings_panel.open(); await wait(0.4); await shot("p_settings")
	ok(farm._settings_panel._panel.get_global_rect().size.y < 1900, "Settings fit the screen: %s" % farm._settings_panel._panel.size)
	await enter("  "); ok(answer() == "Type a code first.", "nothing typed")
	await enter("TESTGOLD"); await shot("p_wrong"); ok(answer().begins_with("That code") and farm.inventory.gold == 40, "no test codes in the players' version")
	PromoCodes.test_codes = {"TESTGOLD": {"unlimited_gold": true}, "TESTXP": {"max_level": true}, "GIFT": {"gold": 25.0, "brains": 2.0}}
	await enter("gift"); ok(farm.inventory.gold == 65 and farm.inventory.brains == 2, "a gift of gold and brains")
	await enter("gift"); ok(answer().begins_with("You already") and farm.inventory.gold == 65, "only once")
	await enter("test gold"); await shot("p_gold"); ok(farm.inventory.gold == 9999999, "unlimited gold")
	ok(farm.inventory.buy(&"corn", 5) and farm.inventory.gold == 9999999, "stays after buying")
	await enter("testxp"); await wait(0.8); await shot("p_level")
	ok(farm.experience.level == 100 and farm.experience.points == 0, "the highest level")
	ok(farm._level_panel.visible and not farm._settings_panel.visible, "and it is celebrated"); ok(farm._level_panel._panel.size.y < 1900, "in a window that fits"); farm._level_panel.dismiss(); await wait(1.0); await shot("p_farm")
	farm._saver.save_soon(); farm._saver.save_now()
	await start(SaveFile.read()); ok(farm.inventory.spend(500) and farm.inventory.gold == 9999999 and farm.experience.level == 100, "saved")
	farm._settings_panel.open(); await wait(0.4); await enter("TESTXP"); ok(answer().begins_with("You already"), "remembered as used")
	# Jay the dog: a code for players, or 500 brains in the Closet.
	await start({"farm_size": 6, "guide_done": true, "farmer": "man", "brains": 499, "owned": {"dog": 1}, "structures": [{"id": "shop", "col": 0, "row": 0, "flipped": false}]})
	farm._choose_look(&"jay"); ok(not farm.pets.owns(&"jay") and farm.inventory.brains == 499, "499 brains are too few for Jay")
	farm._settings_panel.open(); await wait(0.4); await enter("Kamano"); await shot("p_jay")
	ok(farm.pets.owns(&"jay") and farm.inventory.brains == 499 and "Jay" in answer(), "the code gives Jay for free")
	await enter("kamano"); ok(answer().begins_with("You already"), "once per farm")
	farm._settings_panel.dismiss(); await wait(0.3); farm._choose_look(&"jay")
	ok(farm.pets.looks[&"dog"] == &"jay" and farm.dog.look == &"jay" and farm.inventory.brains == 499, "the dog on the farm is Jay now")
	farm._toggle_menu(&"closet"); farm._closet.show_tab("Pets"); await wait(0.4); await shot("p_jay_closet"); farm._menu.close()
	farm._saver.save_soon(); farm._saver.save_now(); await start(SaveFile.read()); ok(farm.pets.looks[&"dog"] == &"jay", "Jay is saved")
	await start({"farm_size": 6, "guide_done": true, "farmer": "man", "brains": 500, "owned": {"dog": 1}})
	farm._toggle_menu(&"closet"); farm._closet.show_tab("Pets"); farm._closet.choose(&"jay"); await wait(0.4); await shot("p_jay_offer")
	ok(farm._closet.bar._about.visible and "10%" in farm._closet.bar._about.text, "the luck is told before buying"); farm._menu.close()
	farm._choose_look(&"jay"); ok(farm.pets.owns(&"jay") and farm.inventory.brains == 0, "or Jay costs 500 brains")
	farm._settings_panel.open(); await wait(0.4); await enter("kamano"); ok("KAMANO" not in farm.promo_codes.used, "the code isn't used up on a Jay who is here already")
	await start({"farm_size": 6, "guide_done": true, "farmer": "man"})
	farm._settings_panel.open(); await wait(0.4); await enter("kamano"); ok(farm.pets.owns(&"jay") and farm.dog == null and "shop" in answer(), "without a dog Jay waits for one")
	farm._settings_panel.dismiss(); await wait(0.3); farm._go_home(); await frames(5)
	var intro := current_scene; intro._settings_panel.open(); await wait(0.4); intro._settings_panel._code.text = "GIFT"; await tap("Use"); await shot("p_intro")
	ok(intro._settings_panel._code_answer.text.begins_with("Tap Play"), "the intro screen says where to use it"); farm = null
	finish()
