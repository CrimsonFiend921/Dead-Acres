extends "res://tests/base.gd"
## Captain Brack's swamp: when it opens, and what the shields of its guards do.


func save_of(level: int, wins: Dictionary) -> Dictionary:
	var army := ["shroomy", "brutus", "farmhand", "pip", "sprig", "brutus", "sprig", "sprig"].map(func(kind: String) -> Dictionary:
		var zombie := Zombie.new(StringName(kind)); zombie.wins = 15; zombie.training = 12
		return zombie.to_save())
	return {"farm_size": 8, "level": level, "gold": 0, "energy": 100, "army": army, "wins_at": wins, "records": {"invasions_won": 60}, "present_day": "2099-01-01"}


func _initialize() -> void:
	await start(save_of(49, {"pete": 20, "plum": 20, "bristle": 20}))
	farm._toggle_menu(&"invasion"); await wait(0.4); await shot("fn_level")
	var button: Button = farm._raid._farms[&"brack"]
	ok(button.disabled and button.text == "Level 50" and not farm._raid._farms[&"endless"].disabled, "waits for level 50, the endless invasion doesn't")
	farm._keeper.invade(farm._raid.line(), &"brack"); ok(farm._invasion == null, "and can't be invaded")
	await start(save_of(50, {"pete": 20, "plum": 20, "bristle": 2}))
	farm._toggle_menu(&"invasion"); await wait(0.4)
	button = farm._raid._farms[&"brack"]
	ok(button.disabled and "Win 1 more" in button.text, "or for the wins before: " + button.text); await shot("fn_wins")
	farm._menu.close(); farm.records.add_win(&"bristle"); await wait(0.3)
	farm._toggle_menu(&"invasion"); await wait(0.4); await tap("Captain Brack"); await wait(0.2)
	ok("shields" in farm._raid._about.text, farm._raid._about.text); await shot("fn_menu")
	var line: Array[Zombie] = farm._raid.line()
	farm._raid._go.pressed.emit(); await wait(1.0)
	var battle: Node = farm._invasion
	ok(battle != null and battle.rival == &"brack", "the battle starts")
	while battle.hands.size() < 4: battle._send_hand()
	ok(battle.hands.map(func(f: Fighter) -> bool: return f.has_shield()) == [true, true, true, false], "all but the thrower have a shield")
	ok(battle.hands.map(func(f: Fighter) -> bool: return f._sprite.sprite_frames == Sprites.character("guard")) == [true, false, true, false], "every other one is the neighbor with the bucket")
	var guard: Fighter = battle.hands[0]
	var lost: Array = [guard.take_damage(10.0), guard.take_damage(10.0, true)]
	ok(is_equal_approx(lost[0], 10.0) and is_equal_approx(lost[1], 3.5), "a shield stops most of what is thrown: %s" % str(lost))
	guard.take_damage(guard.most_health * 0.4)
	ok(not guard.has_shield(), "hits break the shield")
	ok(is_equal_approx(guard.take_damage(10.0, true), 10.0), "then thrown things hit as hard as any")
	var boss: Fighter = battle._make_guard(Rival.hands(&"brack", 0) - 1)
	ok(boss.title == "Captain Brack" and boss.has_shield(), "so does the captain's"); boss.free()
	battle._next_hand = Rival.hands(&"brack", battle.wins) - 1; battle._send_hand()
	for f: Fighter in battle.zombies + battle.hands: f.health = 99999; f.most_health = 99999
	await wait(8); await shot("fn_battle")
	battle._end(true); await wait(2.5)
	ok(farm.records.wins_at(&"brack") == 1 and farm.inventory.gold >= 500, "won %d gold" % farm.inventory.gold)
	ok(line.size() == 8, "eight went")
	finish()
