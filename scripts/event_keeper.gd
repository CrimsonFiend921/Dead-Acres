class_name EventKeeper
extends RefCounted
## Starts the event of the week on the farm, and pays for its steps.

var farm: Farm


func _init(of: Farm) -> void:
	farm = of


## What was reached in the last event but not collected yet is paid first.
func renew() -> void:
	var event := farm.event
	if not event.is_due(farm.experience.level):
		return
	while event.waiting() > 0:
		collect()
	event.renew(farm.experience.level)
	farm._hint.text = "This week: %s! Win %s. Look in Goals." % [WeeklyEvents.ALL[event.id]["title"],
		Structure.title(WeeklyEvents.ALL[event.id]["prize"])]
	farm._show_goals()


## Pays the next step that is reached.
func collect() -> void:
	var event := farm.event
	if event.waiting() <= 0:
		return
	var pays := event.reward(event.paid, has_prize())
	event.paid += 1
	Sound.play("gift")
	if pays.has("gold"):
		farm._earn_gold(pays["gold"])
	if pays.has("brains"):
		farm.inventory.add_brains(pays["brains"])
	if pays.has("prize"):
		farm.inventory.add(pays["prize"])
		farm._hint.text = "You won: %s! Place it from Building." % Structure.title(pays["prize"])
	farm._hud.add_child(Confetti.new())
	farm._show_goals()
	farm._saver.save_soon()
	if farm._goals_panel.visible:
		farm._goals_panel.refresh()


## In the bag or on the farm.
func has_prize() -> bool:
	var prize: StringName = WeeklyEvents.ALL[farm.event.id]["prize"]
	return farm.inventory.amount(prize) > 0 or farm._has(prize)
