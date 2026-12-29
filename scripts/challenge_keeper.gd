class_name ChallengeKeeper
extends RefCounted
## Gives the farm its challenges of the day, and pays for them.

var farm: Farm


func _init(of: Farm) -> void:
	farm = of


## New tasks on a new day. What was finished but not collected yet is paid first.
func renew() -> void:
	var challenges := farm.challenges
	if not challenges.is_due(farm.experience.level):
		return
	for index in challenges.tasks.size():
		if challenges.is_done(index) and not challenges.tasks[index]["is_paid"]:
			collect(index)
	if challenges.is_bonus_waiting():
		collect_bonus()
	challenges.renew(farm.experience.level, _kinds(), _crops())
	farm._hint.text = "Three new challenges for today! Find them in Goals."


## Only what the player has the things for.
func _kinds() -> Array[StringName]:
	var kinds: Array[StringName] = [&"harvest", &"crop", &"gold", &"water"]
	if farm._has(&"order_board"):
		kinds.append(&"orders")
	if farm._has(Kitchen.ID):
		kinds.append(&"dishes")
	if farm._has(Grave.ID):
		kinds.append(&"zombies")
	if farm.army.zombies.size() >= InvasionPicker.FEWEST:
		kinds.append_array([&"invasions", &"moves"])
	return kinds


func _crops() -> Array[StringName]:
	var crops: Array[StringName] = []
	crops.assign(Farm.CROPS.keys().filter(func(id: StringName) -> bool:
		return Unlocks.level_of(id) <= farm.experience.level and Seasons.sells(id) and not Prices.RARE.has(id)))
	return crops


func collect(index: int) -> void:
	var task := farm.challenges.tasks[index]
	if task["is_paid"] or not farm.challenges.is_done(index):
		return
	task["is_paid"] = true
	_pay(task)


func collect_bonus() -> void:
	if not farm.challenges.is_bonus_waiting():
		return
	farm.challenges.is_bonus_paid = true
	_pay(farm.challenges.bonus(farm.experience.level))
	farm.records.add(&"challenge_days")


func _pay(pays: Dictionary) -> void:
	Sound.play("gift")
	if pays.get("brains", 0) > 0:
		farm.inventory.add_brains(pays["brains"])
	farm._earn_gold(pays["gold"])
	farm._gain_xp(farm._boosted_xp(pays["xp"]))
	farm._hud.add_child(Confetti.new())
	farm._saver.save_soon()
	if farm._goals_panel.visible:
		farm._goals_panel.refresh()
