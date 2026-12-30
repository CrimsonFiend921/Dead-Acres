extends "res://tests/base.gd"
## Jay sometimes finds a brain after a battle that was won.
func fight(roll: float, is_won := true, waves := -1, is_raid := false) -> int:
	var line: Array[Zombie] = []; line.assign(farm.army.zombies)
	for zombie in line: zombie.back_at = 0.0
	farm.energy.amount = 100
	farm._keeper.roll = func() -> float: return roll
	if is_raid: farm._keeper.defend(&"pete")
	elif waves >= 0: farm._keeper._fight(load("res://scripts/endless_invasion.gd").new(line, 0))
	else: farm._keeper.invade(line)
	await wait(0.3)
	var had: int = farm.inventory.brains
	if waves >= 0: farm._invasion.wave = waves + 1
	farm._invasion._end(is_won)
	await wait(3.0)
	ok(farm._invasion == null and farm._results_panel.visible, "the battle is over")
	return farm.inventory.brains - had
func found() -> bool: return "Jay was lucky and found a brain!" in farm._results_panel._news.text
func _initialize() -> void:
	var zs := []
	for t in ["brutus", "tommy", "corny", "shambo"]: zs.append(Zombie.new(StringName(t)).to_save())
	await start({"farm_size": 6, "gold": 5000, "brains": 0, "level": 8, "army": zs, "energy": 100, "guide_done": true, "present_day": "2099-01-01", "farmer": "man",
		"structures": [{"id": "shop", "col": 0, "row": 0, "flipped": false}], "owned": {"dog": 1}, "pets": {"going": ["dog"], "owned": ["jay"], "looks": {"dog": "jay"}}})
	ok(farm.pets.looks[&"dog"] == &"jay", "Jay is here")
	farm._open_pets(); await wait(0.4); await shot("lucky_panel")
	ok("10%" in farm._pets_panel._effects[&"dog"].text, "the pets window tells the luck"); farm._pets_panel.dismiss()
	var usual: int = await fight(0.11)
	ok(usual > 0 and not found(), "no luck this time: %d" % usual); farm._results_panel.dismiss()
	var lucky: int = await fight(0.09); await shot("lucky_won")
	ok(lucky == usual + 1 and found(), "one brain more: %d" % lucky); farm._results_panel.dismiss()
	ok(await fight(0.0, false) == 0 and not found(), "nothing after a lost battle"); farm._results_panel.dismiss()
	while farm.brain_days.use(): pass
	ok(await fight(0.0) == 1 and found(), "also when wins bring no more brains today"); farm._results_panel.dismiss()
	ok(await fight(0.0, true, -1, true) == 2 and found(), "also after defending the farm"); farm._results_panel.dismiss()
	ok(await fight(0.0, false, 2) == 0 and not found(), "not in an endless run without a boss"); farm._results_panel.dismiss()
	ok(await fight(0.0, false, 6) == 1 and found(), "but after a boss"); farm._results_panel.dismiss()
	farm.pets.switch(&"dog")
	ok(await fight(0.0) == 0 and not found(), "not when Jay stays home"); farm._results_panel.dismiss()
	farm.pets.switch(&"dog"); farm._choose_look(&"dog")
	ok(await fight(0.0) == 0 and not found(), "and no other dog has luck")
	farm._results_panel.dismiss(); await wait(0.3)
	finish()
