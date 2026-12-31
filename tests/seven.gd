extends "res://tests/base.gd"
## The seven kinds of zombies, and what becomes of the twelve that older farms have.


func _initialize() -> void:
	ok(ZombieTypes.ALL.size() == 7, "seven kinds")
	var levels: Array = ZombieTypes.ALL.keys().map(func(id: StringName) -> int: return Unlocks.level_of(id))
	ok(levels == [2, 4, 6, 10, 14, 18, 20], "a new one every couple of levels: %s" % [levels])
	for id: StringName in ZombieTypes.ALL:
		ok(ZombieTypes.portrait(id) != null and ZombieTypes.picture(id) != null and Sprites.character(id) != null, "%s has its pictures" % id)
	# A farm of version 1.0.9 with every kind there was.
	var army := []
	for kind: String in ["shambo", "tommy", "corny", "punkin", "rooty", "cobb", "beamer", "wisp", "shroomy"]:
		army.append(Zombie.new(&"shambo").to_save().merged({"type": kind, "name": "Big Bob", "wins": 3, "training": 2}, true))
	army.append(Zombie.new(&"shambo", &"chili").to_save().merged({"type": "tommy"}, true))
	var now := Time.get_unix_time_from_system()
	await start({"farm_size": 9, "level": 82, "gold": 9000, "barn": {"col": 0, "row": 0, "crops": {}}, "barn_level": 3, "present_day": "2099-01-01", "army": army,
		"grown": {"shambo": 2, "tommy": 3, "beamer": 1, "sprig": 2}, "mutated": {"chili": 1}, "collection": {"tommy": ["chili"], "wisp": ["beet"], "farmhand": ["beet", "corn"]},
		"structures": [{"id": "grave", "col": 5, "row": 5, "flipped": false, "zombie": "wisp", "mutation": "", "buried_at": now - 9.0, "rises_at": now - 1.0}]})
	var zombies: Array[Zombie] = farm.army.zombies
	ok(zombies.map(func(zombie: Zombie) -> String: return zombie.kind()) == ["Shambo", "Juicy Drizzle", "Buttery Pip", "Glowing Brutus", "Crunchy Sprig", "Buttery Farmhand", "Sunny Sprig", "Ghostly Farmhand", "Mort", "Fiery Drizzle"],
		"nobody is lost: %s" % [zombies.map(func(zombie: Zombie) -> String: return zombie.kind())])
	ok(zombies[1].name == "Big Bob" and zombies[1].wins == 3 and zombies[1].training == 2, "names, stars and training stay")
	ok(farm.army.grown[&"drizzle"] == 3 and farm.army.grown[&"sprig"] == 3 and farm.army.found(&"farmhand").size() == 3 and farm.army.mutated.has(&"tomato"), "the Zompedia knows them: %s" % [farm.army._found])
	var grave: Node = farm.structures[Vector2i(5, 5)]
	ok(grave.type == &"farmhand" and grave.mutation == &"ghost_pepper" and grave.is_ready(), "the one in the grave too")
	await shot("sv_farm")
	farm._keeper.show_zombie(zombies[6]); await wait(0.3); await shot("sv_job")
	farm._zombie_panel.dismiss(); await wait(0.3)
	farm._toggle_menu(&"zompedia"); await wait(0.4); await shot("sv_zompedia"); farm._zompedia.show_tab("Mutations"); await wait(0.3); await shot("sv_mutations"); farm._menu.close()
	farm._collection_panel.open(&"farmhand", farm.army); await wait(0.4); await shot("sv_collection")
	farm._saver.save_now(); await start(SaveFile.read())
	ok(farm.army.zombies.size() == 10 and farm.army.zombies[7].kind() == "Ghostly Farmhand", "saved")
	# Half of all crop zombies win a trophy.
	var needs: int = load("res://scripts/trophies.gd").ALL[&"crop_collector"]["needs"]
	ok(needs == ZombieTypes.ALL.size() * ZombieTypes.MUTATIONS.size() / 2, "half of all are %d" % needs)
	finish()
