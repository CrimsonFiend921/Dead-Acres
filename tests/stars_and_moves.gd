extends "res://tests/base.gd"
func _initialize() -> void:
	var zs := []
	var i := 0
	for t in ["shambo","tommy","corny","punkin","shroomy","brutus"]:
		var z := Zombie.new(StringName(t)); z.wins = [0,2,3,6,14,15][i]; i += 1; zs.append(z.to_save())
	zs[0].erase("wins")
	await start({"farm_size": 6, "level": 8, "army": zs, "energy": 100, "wins_at": {"pete": 3}, "records": {"invasions_won": 3}})
	var a = farm.army.zombies
	ok(a.map(func(z): return z.rank()) == [0,1,2,3,4,5], "ranks"); ok(is_equal_approx(a[5].stat("damage"), 32*1.4), "bonus")
	farm._toggle_menu(&"zombies"); await wait(0.4); await shot("s9_menu"); farm._menu.close()
	farm._zombie_panel.open(a[1], farm.barn, 0) if farm.get("_zombie_panel") else print("FAIL no panel"); await wait(0.4); await shot("s9_panel"); farm._zombie_panel.dismiss()
	farm._toggle_menu(&"invasion"); await wait(0.3); await shot("s9_line")
	farm._keeper.invade(farm._raid._line.zombies.duplicate(), &"plum"); var inv = farm._invasion
	for round in 24:
		await wait(0.5)
		for f in inv.zombies: f.health = f.most_health
	for f in inv.zombies + inv.hands: f.most_health = 5000.0; f.health = 5000.0
	inv._send_hand(); inv.hands[-1].health = 5000.0; await wait(4)
	for f in inv.zombies: f.charge = 1.0; f.dream = 0.0
	await wait(0.2); await shot("s9_bolts")
	for n in inv.zombies.size():
		var f = inv.zombies[n]; f.charge = 1.0
		for h in inv.hands: h.sleep = 0.0; h.position = f.position + Vector2(130 + randf() * 40, 10)
		var before := 0.0; for h in inv.hands: before += h.health
		for g in inv.zombies: if g != f: g.charge = 0.0; g.position.y = 100
		var mid = f.position
		for g in inv.zombies: g.is_focused = true; if g.is_dreaming(): g.dream = 0.0
		inv.set_process(false); await click(f.position + Vector2(0,-90)); await wait(0.1)
		if n == 5: await shot("s9_pound")
		await wait(0.6)
		var after := 0.0; for h in inv.hands: after += h.health
		var res := {"shambo": f.anger > 0, "tommy": after < before, "corny": after < before, "punkin": inv.zombies[0].shield > 0, "shroomy": inv.hands.any(func(h): return h.sleep > 0), "brutus": after < before}
		ok(res[String(f.zombie.type)] and f.charge == 0.0, "move %s down:%s" % [f.zombie.type, f.is_down]); inv.set_process(true); await wait(0.1)
	inv._end(true); await wait(2.4); await shot("s9_end")
	ok(a[0].rank() == 1 and a[1].rank() == 2, "promoted"); ok(Zombie.from_save(JSON.parse_string(JSON.stringify(a[5].to_save()))).wins == 16, "saved")
	finish()
