extends "res://tests/base.gd"
## Nothing in any menu gives away what the level hasn't opened yet: no name and no level, only shapes.
const MENUS := [&"seeds", &"building", &"shop", &"store", &"tools", &"zombies", &"zompedia", &"closet", &"upgrade", &"invasion"]
## Words that also mean something else: a pumpkin is a hat for sale, and a house is for dogs as well.
const COMMON := ["Well", "Grave", "More land", "One more Farmhand", "House", "Kitchen", "Shambo", "Pumpkin"]
var secrets: Array[String] = []


func look(where: String, from: Node = root) -> void:
	for part in from.find_children("*", "Control", true, false):
		if not (part is Label or part is Button) or not part.is_visible_in_tree() or farm._guide.is_ancestor_of(part) or part == farm._hint: continue
		var text: String = part.text
		for name in secrets:
			if RegEx.create_from_string("(?i)\\b" + name + "\\b").search(text): ok(false, "%s names %s: %s" % [where, name, text])
		if RegEx.create_from_string("(?i)from level|^level \\d+$").search(text) and not farm._levels_panel.is_ancestor_of(part): ok(false, "%s tells a level: %s" % [where, text])


func _initialize() -> void:
	var names: Object = load("res://scripts/level_panel.gd")
	for level: int in [1, 5, 37]:
		await start({"farm_size": 7, "level": level, "early_level": 0, "gold": 5000, "brains": 50, "guide_done": true, "present_day": "2099-01-01", "crops_planted": 9, "barn": {"col": 0, "row": 0, "crops": {"carrot": 9}},
			"plots": [{"col": 4, "row": 4, "state": "PLANTED", "crop": "carrot", "planted_at": Time.get_unix_time_from_system()}],
			"structures": [{"id": "shop", "col": 3, "row": 0, "flipped": false}]})
		secrets.clear()
		for id: StringName in Unlocks.LEVELS:
			if not DecorSets.is_ready(id): continue
			var name: String = names.name_of(id)
			if Unlocks.level_of(id) > level and name not in COMMON and name not in secrets: secrets.append(name)
		ok(secrets.size() > 10, "%d secrets at level %d" % [secrets.size(), level])
		farm.trophies.won.clear()
		for sideways: bool in [false, true] if level == 5 else [false]:
			await turn(sideways)
			var side := "_side" if sideways else ""
			for menu: StringName in MENUS:
				farm._toggle_menu(menu); await wait(0.3)
				var tabs: Node = farm._menu._pages[menu].get_child(0)
				var pages: Array = tabs._pages.keys() if tabs and "_pages" in tabs else [""]
				for page: String in pages:
					if not page.is_empty(): tabs.show_tab(page); await wait(0.1)
					look("%s %s at level %d" % [menu, page, level])
					await shot("s%d_%s_%s%s" % [level, menu, page, side])
				farm._menu.close(); await wait(0.1)
			farm._open_goals(); await wait(0.3); await tap("Mastery"); await wait(0.2); look("mastery"); await shot("s%d_mastery%s" % [level, side]); await tap("Goals"); await wait(0.2); look("goals"); farm._goals_panel.dismiss(); await wait(0.3)
			for dialog: Array in [["trophies", func() -> void: farm._trophies_panel.open(farm), farm._trophies_panel], ["levels", func() -> void: farm._levels_panel.open(farm.experience), farm._levels_panel],
					["kitchen", func() -> void: farm._kitchen_panel.open(farm.barn, level), farm._kitchen_panel], ["season", func() -> void: farm._season_panel.open(level), farm._season_panel],
					["teams", func() -> void: farm._keeper.show_teams(), farm._teams_panel],
					["barn", func() -> void: farm._barn_panel.refresh(farm.barn, 5000, {} as Dictionary[StringName, int], level); farm._barn_panel.popup(), farm._barn_panel], ["records", func() -> void: farm._records_panel.open(farm.records, level), farm._records_panel],
					["collection", func() -> void: farm._collection_panel.open(&"shambo", farm.army), farm._collection_panel], ["how to play", func() -> void: farm._settings_panel.open(); farm._settings_panel._how_to.popup(), farm._settings_panel._how_to]]:
				dialog[1].call(); await wait(0.4); look(dialog[0], dialog[2]); await shot("s%d_%s%s" % [level, dialog[0], side]); dialog[2].dismiss(); farm._settings_panel.dismiss() if farm._settings_panel.visible else null; await wait(0.3)
		await turn(false)
	# A locked card has nothing to read and nothing to tap, and the next level brings it back.
	farm._toggle_menu(&"zombies"); farm._zombies.show_tab("Bury"); farm._menu.close()
	await turn(false)
	await start({"farm_size": 7, "level": 13, "early_level": 0, "gold": 5000, "guide_done": true, "present_day": "2099-01-01", "barn": {"col": 0, "row": 0, "crops": {}}})
	farm._toggle_menu(&"zombies"); farm._zombies.show_tab("Bury"); await wait(0.3)
	var card: Node = farm._zombies._cards[&"brutus"]
	ok(card.is_locked() and card.disabled and card.text.is_empty() and not card._name.visible and not card._plaque.visible and card._picture.texture == ZombieTypes.picture(&"brutus"), "only a shape")
	await click(card.get_global_rect().get_center()); ok(farm._zombies.chosen.is_empty(), "and no tap")
	farm._menu.close(); farm.experience.level = 14; await wait(0.3); farm._toggle_menu(&"zombies"); farm._zombies.show_tab("Bury"); await wait(0.3); await shot("s_open")
	ok(not card.is_locked() and card.text == "Brutus" and card._name.visible and card._plaque.visible and card._picture.texture == ZombieTypes.portrait(&"brutus") and card._picture.modulate == Color.WHITE, "Brutus at level 14")
	ok(Secret.known("Every kind of zombie has a job of its own. Shambo harvests. Drizzle waters. Pip plants.", 4) == "Every kind of zombie has a job of its own. Shambo harvests. Drizzle waters.", "texts leave it out")
	finish()
