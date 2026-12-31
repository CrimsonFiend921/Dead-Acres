extends "res://tests/base.gd"
## The sounds Jon picked play at their moments.
var sound: Node


## The sounds played since the last call.
func heard() -> Array:
	var names := []
	for voice: AudioStreamPlayer in sound._voices:
		if voice.stream:
			names.append(voice.stream.resource_path.get_file().get_basename())
			voice.stream = null
	return names


func _initialize() -> void:
	sound = root.get_node("Sound")
	await start({"farm_size": 6, "level": 100, "gold": 10000000, "army": range(4).map(func(_i: int) -> Dictionary: return Zombie.new(&"shambo").to_save()), "energy": 100, "barn_level": 1, "barn": {"col": 0, "row": 0, "crops": {}}})
	for id in ["shield", "boss", "move_hit", "move_trick", "move_help", "upgrade", "kitchen"]:
		ok(ResourceLoader.exists("res://assets/sounds/%s.wav" % id), id + " is there")
	heard()
	farm._expand(); ok("upgrade" in heard(), "more land hammers")
	heard(); farm._upgrade_barn(); ok("upgrade" in heard(), "so does a better barn")
	farm._keeper.invade(farm.army.zombies.duplicate()); await wait(1.0)
	var battle: Node = farm._invasion
	var by: Fighter = battle.zombies[0]
	for type: StringName in {&"shambo": 0, &"drizzle": 0, &"shroomy": 0}:
		by.zombie.type = type; by.charge = 1.0; heard()
		battle.use_move(by)
		var wanted: String = {&"shambo": "move_help", &"drizzle": "move_hit", &"shroomy": "move_trick"}[type]
		ok(wanted in heard(), "%s sounds like %s" % [type, wanted])
	by.zombie.type = &"shambo"
	var guard: Fighter = battle.hands[0]
	guard.take_shield(); heard()
	guard.shield_broke.emit(); ok("shield" in heard(), "a shield breaks")
	battle.rival = Rival.ALL.keys().filter(func(id: StringName) -> bool: return Rival.ALL[id].has("boss"))[0]
	battle._next_hand = Rival.hands(battle.rival, battle.wins) - 1; heard()
	battle._send_hand(); ok("boss" in heard(), "the boss roars")
	battle._end(true); await wait(0.3); ok("win" in heard(), "the fanfare")
	finish()
