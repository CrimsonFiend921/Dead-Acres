extends "res://tests/base.gd"
func _initialize() -> void:
	var zs := []
	for i in 4: zs.append(Zombie.new(&"shambo").to_save())
	await start({"farm_size": 6, "level": 8, "gold": 100, "army": zs, "energy": 100, "barn_level": 1, "records": {"crops_harvested": 120, "gold_earned": 470, "zombies_grown": 4, "invasions_won": 1, "orders_filled": 2}})
	ok(farm.goals.reached().size() == 3, "old farm: 3 reached %s" % [farm.goals.reached()]); await shot("s10_farm")
	farm._icons.set_open(true); await wait(0.3); await tap("Goals"); await wait(0.4); ok(farm._goals_panel.visible, "opens"); await shot("s10_a")
	var before: int = farm.inventory.gold
	await tap("Collect"); await wait(0.2)
	ok(farm.inventory.gold == before + 40 and farm.goals.reached().size() == 4, "collected harvest, next step reached too: %d" % farm.inventory.gold)
	await tap("Collect"); ok(farm.inventory.brains == 1, "brain")
	await tap("More goals (1 / 3)"); await wait(0.2); await shot("s10_b"); farm._goals_panel.dismiss()
	farm._earn_gold(100); farm._saver.save_soon(); ok("goal reached" in farm._hint.text.to_lower(), farm._hint.text); await shot("s10_hint")
	farm._keeper.invade(farm.army.zombies.duplicate()); await wait(2); farm._invasion.zombies[0].charge = 1.0; farm._invasion.use_move(farm._invasion.zombies[0]); farm._invasion._end(true); await wait(2.5)
	ok(farm.goals.count(&"shambos") == 1 and farm.goals.count(&"unhurt") == 1 and farm.goals.count(&"moves") == 1 and farm.goals.count(&"bosses") == 0, "invasion goals")
	farm._results_panel.dismiss()
	farm._saver.save_now(); var d: Dictionary = SaveFile.read()
	var r := Records.new(); r.restore(d); var g := Goals.new(r); g.restore(d)
	ok(g.step(&"harvest") == 2 and g.count(&"shambos") == 1, "saved")
	for id in Goals.ALL: g._collected[id] = 0
	for id in Goals.ALL: print(g.title(id))
	finish()
