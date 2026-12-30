extends "res://tests/base.gd"
func army() -> Array:
	var zs := []
	for t in ["punkin","brutus","tommy","corny","shroomy","punkin","corny","shambo"]: zs.append(Zombie.new(StringName(t)).to_save())
	return zs
func _initialize() -> void:
	await start({"farm_size": 6, "level": 8, "army": army(), "energy": 100, "records": {"invasions_won": 2}})
	ok(farm.records.wins_at(&"pete") == 2 and not Rival.is_open(&"plum", farm.records), "old save, orchard closed")
	farm._toggle_menu(&"invasion"); await wait(0.4); await shot("s8_menu")
	farm._keeper.invade(farm._raid._line.zombies.duplicate(), &"plum"); ok(farm._invasion == null, "closed farm can't be invaded")
	farm._raid._go.pressed.emit(); await wait(1); farm._invasion._end(true); await wait(2.5)
	ok(farm.records.wins_at(&"pete") == 3 and Rival.is_open(&"plum", farm.records), "orchard opens"); await shot("s8_open")
	farm._results_panel.dismiss(); await wait(0.3); farm.energy.amount = 100
	for r in [&"plum", &"bristle"]:
		if r == &"bristle": for i in 3: farm.records.add_win(&"plum")
		farm.energy.amount = 100
		for z in farm.army.zombies: z.back_at = 0
		farm._show_inventory(); farm._toggle_menu(&"invasion"); await wait(0.4)
		await tap(Rival.ALL[r]["short"]); ok(farm._raid.rival == r, "chosen"); await shot("s8_menu_%s" % r)
		var gold: int = farm.inventory.gold
		await tap("Invade for 40 energy"); await wait(2)
		farm._invasion._next_hand = Rival.hands(r, farm._invasion.wins) - 1; farm._invasion._send_hand()
		for f in farm._invasion.zombies + farm._invasion.hands: f.health = 9999; f.most_health = 9999
		ok(farm._invasion.hands[-1].title != "", "boss"); await wait(7); await shot("s8_%s" % r)
		farm._invasion._end(true); await wait(2.5); ok(farm.inventory.gold > gold and farm.records.wins_at(r) > 0, "won %d gold" % (farm.inventory.gold - gold)); farm._results_panel.dismiss(); await wait(0.3)
	var rec = load("res://scripts/records.gd").new(); rec.restore(JSON.parse_string(JSON.stringify(farm.records.to_save()))); ok(rec.wins_at(&"plum") == 4, "saved")
	finish()
