class_name ZombieKeeper
extends RefCounted
## Looks after the zombies: graves, feeding, work on the farm, and invasions.

## How much of its time a crop skips when Drizzle waters it.
const WATER_BOOST := 0.15
## The same when Sprig feeds it.
const TEND_BOOST := 0.1
const TENDED_TIME := 0.9
## Beaten zombies regrow in this part of the time a new one takes.
const REGROW_TIME := 0.25

var farm: Farm
## A number from 0 to 1 for the luck of a pet. The tests put their own here.
var roll := randf


func _init(of: Farm) -> void:
	farm = of


func visit_grave(grave: Grave) -> void:
	if grave.is_empty():
		farm._toggle_menu(&"zombies")
		farm._zombies.show_tab(ZombiePicker.GRAVES)
		farm._open_grave = grave
		farm._zombies.has_crop_beside = not _crops_beside(grave.cells.position).is_empty()
		farm._zombies.beside = _explain_change(grave)
		farm._menu.say("Who goes in this grave?")
	elif grave.is_ready():
		_raise(grave)
	else:
		farm._ask_panel.ask(ZombieTypes.title(grave.type), ZombieTypes.portrait(grave.type),
			"Rises in %s.\nA brain wakes it right away. You have %d." % [
				PlotSign.brief_time(grave.seconds_left()), farm.inventory.brains],
			"Use 1 brain", func() -> void:
				if not grave.is_ready() and farm.inventory.spend_brains(1):
					grave.finish_now()
					farm._saver.save_soon(),
			farm.inventory.brains > 0)


## Buries a corpse in the grave the player tapped, or the first empty one.
func bury(type: StringName) -> void:
	var grave := farm._open_grave
	if not is_instance_valid(grave) or not grave.is_empty():
		grave = null
		for structure: Structure in farm.structures.values():
			if structure is Grave and structure.is_empty():
				grave = structure
				break
	if grave == null:
		farm._menu.say("Place an empty grave first.")
		return
	farm._count_graves()
	if not farm.army.has_room_for(type):
		farm._menu.say("Your farm has no room for another %s." % ZombieTypes.title(type))
		return
	if not farm.inventory.spend(farm.army.price(type)):
		return
	var seconds: float = ZombieTypes.ALL[type]["seconds"]
	if farm.army.has_helper(&"mort"):
		seconds *= TENDED_TIME
	if Weather.now() == Weather.FOG:
		seconds *= Weather.FOG_TIME
	if farm.event.is_on(WeeklyEvents.MOON):
		seconds *= WeeklyEvents.GRAVE_TIME
	Sound.play("plow")
	var crops := _crops_beside(grave.cells.position)
	grave.bury(type, _find_mutation(crops, not crops.is_empty() and farm._lessons.walks.learns_with(grave)), seconds)
	grave.had_crop = not crops.is_empty()
	farm._count_graves()
	farm._open_grave = null
	farm._menu.close()
	farm._send_farmer(grave.cells.position, &"dig")
	farm._hint.text = "%s rises in %s." % [ZombieTypes.title(type), PlotSign.brief_time(grave.seconds_left())]
	if Daylight.is_night():
		farm._hint.text += " Graves work faster at night!"
	if grave.had_crop:
		farm._hint.text += "\nWith some luck, the crop beside it changes the zombie."
	farm._saver.save_soon()


func _crops_beside(cell: Vector2i) -> Array[StringName]:
	var crops: Array[StringName] = []
	for near in Neighbors.beside(cell):
		if farm.plots.has(near) and not farm.plots[near].crop_id.is_empty():
			crops.append(farm.plots[near].crop_id)
	return crops


## What the crops beside this grave can do to the next zombie, for the menu. What a change
## does stays a surprise until the player has grown one.
func _explain_change(grave: Grave) -> String:
	var crops := _crops_beside(grave.cells.position)
	if crops.is_empty():
		return "Plant a crop right beside this grave first, and it can change your zombie."
	if farm._lessons.walks.current == WalkThroughs.CHANGING:
		return "This time, the crop beside this grave changes your zombie for sure."
	if crops.any(func(crop: StringName) -> bool: return crop != crops[0]):
		return "One of the crops beside this grave can change your zombie: a 1 in 5 chance."
	var title: String = Farm.CROPS[crops[0]].to_lower()
	if farm.army.mutated.get(crops[0], 0) == 0:
		return "The %s beside this grave can change your zombie: a 1 in 5 chance." % title
	return "The %s beside this grave has a 1 in 5 chance to change your zombie: %s." % [title, ZombieTypes.MUTATIONS[crops[0]]["text"]]


## A crop growing beside a grave may change the zombie in it.
## The first one, which the tutorial leads to, always works.
func _find_mutation(crops: Array[StringName], is_lesson := false) -> StringName:
	if crops.is_empty() or not is_lesson and randf() >= ZombieTypes.MUTATION_CHANCE:
		return &""
	return crops.pick_random()


func _raise(grave: Grave) -> void:
	if farm.army.is_full():
		farm._hint.text = "Your farm is full: %d zombies. A bigger barn makes room." % farm.army.zombies.size()
		farm._guide.suggest(&"full_farm")
		grave.wobble()
		return
	var had_crop := grave.had_crop
	var zombie := grave.raise()
	Sound.play("rise")
	var is_first := farm.army.add(zombie)
	var walker: FarmZombie = farm._walkers[zombie]
	walker.position = grave.position + Vector2(0, 40)
	if not zombie.mutation.is_empty():
		walker.is_rising = true
		walker.hide()
		farm.create_tween().tween_callback(_welcome.bind(walker, zombie, is_first)).set_delay(Grave.CLIMB)
	farm.records.add(&"zombies_grown")
	if not zombie.mutation.is_empty():
		farm.records.add(&"mutants_grown")
		farm._guide.suggest(&"mutant")
	var size := farm.army.found(zombie.type).size()
	var prize := farm.army.collect(zombie)
	var is_find := farm.army.found(zombie.type).size() > size
	farm.inventory.add_brains(prize)
	var xp := farm._boosted_xp(ZombieTypes.ALL[zombie.type]["xp"])
	farm._hint.text = "%s joined your army! +%d XP\n%s" % [zombie.title(), xp, Natures.text(zombie.nature)]
	if had_crop and zombie.mutation.is_empty():
		farm._hint.text += "\nThe crop beside the grave didn't change it this time. Try again!"
	if is_find:
		farm._hint.text += "\nNew in your collection: %d of %d" % [size + 1, ZombieTypes.MUTATIONS.size()]
		farm._guide.suggest(&"collection")
	if prize > 0:
		farm._hint.text += "\nPrize: %d brains!" % prize
	if is_first and zombie.mutation.is_empty():
		_introduce(zombie)
	farm._gain_xp(xp)
	farm._saver.save_soon()


## Once a changed zombie has climbed out, it walks on the farm like the others.
func _welcome(walker: FarmZombie, zombie: Zombie, is_first: bool) -> void:
	if is_instance_valid(walker):
		walker.is_rising = false
	if is_first and farm._invasion == null:
		_introduce(zombie)


func _introduce(zombie: Zombie) -> void:
	farm._ask_panel.tell("New zombie: %s!" % ZombieTypes.title(zombie.type),
		ZombieTypes.picture(zombie.type), "%s\nFind it in Zombies and in the Zompedia." % ZombieTypes.ALL[zombie.type]["ability"])


func show_zombie(zombie: Zombie) -> void:
	_offer_training()
	farm._zombie_panel.open(zombie, farm.barn, farm.inventory.brains)
	for tip: StringName in [&"natures", Zombie.TRAINING]:
		if (tip != Zombie.TRAINING or farm._zombie_panel.can_train) and not farm._zombie_panel.has_tip():
			farm._zombie_panel.set_tip(farm._guide.first_time(tip))
			farm._guide.mark_seen(tip)
	if not farm._zombie_panel.has_tip():
		match farm._lessons.walks.current:
			&"walk_job":
				farm._zombie_panel.set_tip("Give it a job: tap the button that says Off duty.")
			&"walk_feeding":
				farm._zombie_panel.set_tip("Tap a crop to feed it. The text under it says how it helps.")
			&"":
				farm._zombie_panel.set_tip(farm._guide.first_time(&"favorites"))
				farm._guide.mark_seen(&"favorites")


func refresh_panel() -> void:
	_offer_training()
	farm._zombie_panel.refresh(farm.barn, farm.inventory.brains)


func _offer_training() -> void:
	farm._zombie_panel.gold = farm.inventory.gold
	farm._zombie_panel.can_train = farm.experience.level >= Unlocks.level_of(Zombie.TRAINING)


func train(zombie: Zombie) -> void:
	var price := zombie.training_price()
	if price == 0 or not farm.inventory.spend(price):
		return
	zombie.training += 1
	Sound.play("wake")
	if farm._zombie_panel.visible:
		refresh_panel()
	farm.army.changed.emit()
	farm._saver.save_soon()


## Draws another personality for some brains.
func change_nature(zombie: Zombie) -> void:
	if not farm.inventory.spend_brains(Natures.PRICE):
		return
	zombie.nature = Natures.pick(zombie.nature)
	Sound.play("wake")
	refresh_panel()
	farm._show_inventory()
	farm.army.changed.emit()
	farm._saver.save_soon()


func feed(zombie: Zombie, crop_id: StringName) -> void:
	if not zombie.meal.is_empty() or farm.barn == null or farm.barn.take(crop_id, 1) == 0:
		return
	zombie.meal = crop_id
	Sound.groan()
	refresh_panel()
	farm.army.changed.emit()
	farm._saver.save_soon()


func switch_job(zombie: Zombie) -> void:
	zombie.is_helping = not zombie.is_helping
	refresh_panel()
	farm.army.changed.emit()
	farm._saver.save_soon()


func wake(zombie: Zombie) -> void:
	if not zombie.is_out() or not zombie.errand.is_empty() or not farm.inventory.spend_brains(1):
		return
	zombie.back_at = 0.0
	Sound.play("wake")
	refresh_panel()
	farm.army.changed.emit()
	farm._saver.save_soon()


func switch_favorite(zombie: Zombie) -> void:
	zombie.is_favorite = not zombie.is_favorite
	refresh_panel()
	farm.army.changed.emit()
	farm._saver.save_soon()


## Letting go can't be undone, so first the player hears what is lost.
func ask_release(zombie: Zombie) -> void:
	if not zombie.can_leave():
		return
	farm._ask_panel.ask("Let %s go?" % zombie.title(), ZombieTypes.portrait(zombie.type), _farewell(zombie),
		"Let it go for %d gold" % ZombieTypes.farewell_gold(zombie.type), release.bind(zombie), true, HudStyle.STOP)


func _farewell(zombie: Zombie) -> String:
	var lost: Array[String] = []
	if not zombie.name.is_empty():
		lost.append("Its name: %s" % zombie.name)
	if not zombie.mutation.is_empty():
		lost.append("Its change: %s" % ZombieTypes.MUTATIONS[zombie.mutation]["title"])
	if zombie.rank() > 0:
		lost.append("Its stars: %d" % zombie.rank())
	if zombie.training > 0:
		lost.append("Its training: %d of %d" % [zombie.training, Zombie.training_limit])
	var text := "It won't come back."
	if not lost.is_empty():
		text = "It won't come back, and all of this is lost for good:\n" + "\n".join(lost)
	if not zombie.hat.is_empty():
		text += "\nIts hat stays in your Closet."
	return text if zombie.mutation.is_empty() else text + "\nYour Collection keeps what you have found."


func release(zombie: Zombie) -> void:
	if zombie not in farm.army.zombies or not zombie.can_leave():
		return
	farm._zombie_panel.dismiss()
	farm.army.remove(zombie)
	# Not earned, so that growing zombies to let them go fills no goal for gold.
	farm._pay_gold(ZombieTypes.farewell_gold(zombie.type))
	farm._hint.text = "%s wandered off. Good luck out there!" % zombie.title()
	farm._saver.save_soon()


func describe_zombie(type: StringName) -> void:
	var about := ZombieTypes.ALL[type]
	if farm.army.grown.get(type, 0) == 0:
		farm._ask_panel.tell("???", ZombieTypes.picture(type),
			"You haven't grown this one yet. Tap an empty grave to bury one.")
		farm._ask_panel.hide_picture()
		return
	farm._ask_panel.tell(about["title"], ZombieTypes.picture(type),
		"Health %d, damage %d, speed %d\n\n%s\n\nOn the farm: %s" % [
			about["health"], about["damage"], roundi(about["speed"] * 10), about["ability"], about["job"]])


func show_collection(type: StringName) -> void:
	farm._collection_panel.open(type, farm.army)


func describe_mutation(crop_id: StringName) -> void:
	var mutation := ZombieTypes.MUTATIONS[crop_id]
	var picture := Sprites.crop(crop_id)
	if farm.army.mutated.get(crop_id, 0) == 0:
		farm._ask_panel.tell("???", picture, "You haven't grown this one yet. Plant a crop right beside a grave, and bury someone while it still stands there. Every crop makes another change.")
		farm._ask_panel.hide_picture()
		return
	var words := "Zombies buried beside a %s can turn out like this: %s." % [Farm.CROPS[crop_id].to_lower(), mutation["text"]]
	if mutation.has("job"):
		words += "\n\nWhile one helps on the farm: %s." % mutation["job"]
	farm._ask_panel.tell(mutation["title"], picture, words)


func invade(line: Array[Zombie], rival := Rival.FIRST) -> void:
	var is_endless := rival == EndlessInvasion.ID
	var is_open := EndlessInvasion.is_open(farm.records) if is_endless else Rival.is_open(rival, farm.records)
	if farm._invasion or not is_open or line.size() < InvasionPicker.FEWEST or not farm.energy.spend(line.size() * Energy.PER_ZOMBIE):
		return
	_fight(EndlessInvasion.new(line, farm.records.count(&"best_wave"), EndlessWeek.rule()) if is_endless
		else Invasion.new(line, rival, farm.records.wins_at(rival), farm.records.rank_at(rival)))


func show_errands() -> void:
	farm._errands_panel.open(farm.army, _next_runner())
	farm._errands_panel.set_tip(farm._guide.first_time(Errands.ID))
	farm._guide.mark_seen(Errands.ID)


func _next_runner() -> Zombie:
	farm._raid.refresh(farm.army, farm.energy, farm.records)
	return Errands.pick(farm.army, farm._raid.line())


## Sends the best free zombie there. Returns whether somebody went.
func send_errand(id: StringName) -> bool:
	var zombie := _next_runner()
	if zombie == null or Errands.runner(id, farm.army) or farm.experience.level < Unlocks.level_of(Errands.ID):
		return false
	Errands.send(zombie, id)
	Sound.groan()
	farm.army.changed.emit()
	farm._errands_panel.refresh(farm.army, _next_runner())
	farm._saver.save_soon()
	return true


func send_all_errands() -> void:
	for id in Errands.ALL:
		send_errand(id)


## Everyone who came back hands over what they found. Every line has a "picture" and a "text".
func unpack_errands() -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	for zombie in farm.army.zombies:
		if Errands.is_back(zombie):
			var line := Errands.unpack(zombie, farm.inventory, randf(), Farm.CROPS)
			farm._earn_gold(line.get("gold", 0))
			farm.records.add(&"errands_run")
			lines.append(line)
	if not lines.is_empty():
		farm.army.changed.emit()
		farm._saver.save_soon()
	return lines


## The same while the player is on the farm.
func greet_errands() -> void:
	if not farm.army.zombies.any(Errands.is_back):
		return
	var lines := unpack_errands()
	farm._ask_panel.tell("Back from the errand!" if lines.size() == 1 else "Back from their errands!", lines[0]["picture"],
		"\n".join(lines.map(func(line: Dictionary) -> String: return line["text"] + ".")))
	Sound.play("gift")


func show_teams() -> void:
	farm._teams_panel.open(farm.army, farm._raid.line())
	farm._teams_panel.set_tip(farm._guide.first_time(&"teams"))
	farm._guide.mark_seen(&"teams")


func send_team(id: StringName) -> void:
	var team := Teams.pick(id, farm.army.zombies)
	if not team.is_empty():
		farm._raid.put_first(team)
	farm._teams_panel.dismiss()


## The zombies that would defend the farm: those in the line for the next invasion.
func defenders() -> Array[Zombie]:
	farm._raid.refresh(farm.army, farm.energy, farm.records)
	return farm._raid.line()


## Defending the farm costs no energy.
func defend(from: StringName) -> void:
	var line := defenders()
	if farm._invasion or line.size() < InvasionPicker.FEWEST:
		return
	_fight(Raid.new(line, from, farm.records.wins_at(from), _has_fence(), farm.barn_level))


func _has_fence() -> bool:
	return farm.structures.values().any(func(structure: Structure) -> bool: return structure is SentryFence)


func _fight(battle: Invasion) -> void:
	battle.pets = farm.pets.team(farm.inventory)
	farm._menu.close()
	for zombie in battle.line:
		zombie.is_away = true
	farm._invasion = battle
	if GameSettings.tutorials():
		for lesson: StringName in Invasion.LESSONS:
			if lesson not in farm._guide.seen:
				battle.lessons.append(lesson)
	battle.finished.connect(_come_home)
	farm._sky.hide()
	farm.show_forest(false)
	Sound.play_ambience("")
	farm.add_child(battle)
	farm._hud.hide()
	farm._saver.save_soon()


func _come_home(is_won: bool, down: Array[Zombie], beaten: int) -> void:
	var battle := farm._invasion
	farm.records.add(&"moves_used", battle.moves_used)
	for lesson in battle.learned:
		farm._guide.mark_seen(lesson)
	battle.queue_free()
	farm._invasion = null
	Sound.play_music("farm")
	farm._sky.show()
	farm.show_forest(true)
	if farm._sky.weather == Weather.RAIN:
		Sound.play_ambience("rain")
	farm._hud.show()
	for zombie in battle.line:
		zombie.is_away = false
		zombie.meal = &""
	if battle is EndlessInvasion:
		_end_endless(battle, down)
	elif battle is Raid:
		_end_raid(battle, is_won)
	else:
		_end_invasion(battle, is_won, down, beaten)
	if not down.is_empty():
		farm._guide.suggest(&"knocked_out")
	if farm.energy.amount < InvasionPicker.FEWEST * Energy.PER_ZOMBIE:
		farm._guide.suggest(&"no_energy")
	farm.army.changed.emit()
	farm._saver.save_soon()


## Beaten zombies go back into the ground for a while, without needing a grave.
## Returns what to say about them.
func _bury(down: Array[Zombie]) -> String:
	var now := Time.get_unix_time_from_system()
	var rest := Structure.HOTEL_REST if farm._has(Structure.HOTEL) else 1.0
	for zombie in down:
		zombie.back_at = now + ZombieTypes.ALL[zombie.type]["seconds"] * REGROW_TIME * rest * Natures.effect(zombie.nature, "rest")
	return "" if down.is_empty() else "\nThe ones who were knocked out will be back soon."


## A win counts for every zombie that went. Returns those with a new star.
func _promote(line: Array[Zombie]) -> Array[Zombie]:
	var promoted: Array[Zombie] = []
	for zombie in line:
		var rank := zombie.rank()
		zombie.wins += 1
		if zombie.rank() > rank:
			promoted.append(zombie)
	if not promoted.is_empty():
		farm._guide.suggest(&"stars")
	return promoted


## A lucky pet that came along may find a brain after a win, on top of everything else.
## Returns what to say about it.
func _look_for_brain(battle: Invasion) -> String:
	for pet in battle.pets:
		var about := Pets.LOOKS[pet["look"]]
		if about.has("luck") and roll.call() < about["luck"]:
			farm.inventory.add_brains(1)
			return "\n%s was lucky and found a brain!" % about["title"]
	return ""


func _end_invasion(battle: Invasion, is_won: bool, down: Array[Zombie], beaten: int) -> void:
	var line := battle.line
	var rival := battle.rival
	var wins := battle.wins
	var closed := Rival.ALL.keys().filter(func(id: StringName) -> bool: return not Rival.is_open(id, farm.records))
	var had_endless := EndlessInvasion.is_open(farm.records)
	var usual := Rival.gold(rival, wins, battle.rank)
	var gold := usual if is_won else beaten * Rival.CONSOLATION
	var news := ""
	var promoted: Array[Zombie] = []
	if is_won:
		promoted = _promote(line)
		for zombie in line:
			gold += roundi(usual * Natures.effect(zombie.nature, "gold", 0.0))
		if farm.event.is_on(WeeklyEvents.BATTLE):
			gold = ceili(gold * WeeklyEvents.MORE_GOLD)
		if farm.brain_days.use():
			news = "You brought home %d gold and %s!" % [gold, Rival.brains_text(rival, wins)]
			farm.inventory.add_brains(Rival.brains(rival, wins))
			_tell_about_brains()
		else:
			news = "You brought home %d gold!\nBrains come back tomorrow." % gold
		var open_rank := Rival.open_rank(rival, farm.records)
		farm.records.add_win(rival)
		farm.records.add_rank_win(rival, battle.rank)
		farm.records.beat(&"best_rank", battle.rank)
		if Rival.open_rank(rival, farm.records) > open_rank:
			news += "\nRank %d is open at %s!" % [Rival.open_rank(rival, farm.records), Rival.title(rival)]
			farm._guide.suggest(&"ranks")
		if Rival.ALL[rival].has("boss"):
			farm.records.add(&"bosses_beaten")
		if down.is_empty():
			farm.records.add(&"unhurt_wins")
		if line.all(func(zombie: Zombie) -> bool: return zombie.type == &"shambo"):
			farm.records.add(&"shambo_wins")
		for id: StringName in closed:
			if Rival.is_open(id, farm.records):
				news += "\nYou can now invade %s!" % Rival.title(id)
		if not had_endless and EndlessInvasion.is_open(farm.records):
			news += "\nThe endless invasion is open! Find it in the Invasion menu."
		farm.records.beat(&"best_loot", gold)
		news += _look_for_brain(battle)
	elif gold > 0:
		news = "The guards held out, but you grabbed %d gold on the way." % gold
	else:
		news = "The guards held out this time."
	farm._earn_gold(gold)
	news += _bury(down)
	farm._results_panel.open("Victory!" if is_won else "Not this time", news, line, battle.zombies, promoted, is_won)
	if is_won:
		farm._hud.add_child(Confetti.new())
		farm._gain_xp(farm._boosted_xp(Rival.xp(rival, wins, battle.rank)))


## The first time that no more wins bring brains today.
func _tell_about_brains() -> void:
	if farm.brain_days.left() == 0:
		farm._guide.suggest(&"brain_days")


func _end_endless(battle: EndlessInvasion, down: Array[Zombie]) -> void:
	var waves := battle.beaten_waves()
	var gold := EndlessInvasion.gold(waves)
	var earned := EndlessInvasion.brains(waves)
	var is_paid := earned > 0 and farm.brain_days.use()
	var brains := earned if is_paid else 0
	if is_paid:
		_tell_about_brains()
	var is_record := waves > battle.best
	farm.records.beat(&"best_wave", waves)
	farm.inventory.add_brains(brains)
	farm._earn_gold(gold)
	# As good as a win once a boss was beaten.
	var promoted: Array[Zombie] = _promote(battle.line) if earned > 0 else ([] as Array[Zombie])
	var news := "Waves beaten: %d" % waves
	if waves > 0:
		news += "\nYou brought home %d gold!" % gold if brains == 0 else \
			"\nYou brought home %d gold and %s!" % [gold, "a brain" if brains == 1 else "%d brains" % brains]
	if earned > 0 and not is_paid:
		news += "\nBrains come back tomorrow."
	news += _pay_wave_prizes()
	# Counts as a win once a boss was beaten.
	if earned > 0:
		news += _look_for_brain(battle)
	var prize := farm.endless_week.add(waves)
	if prize.y > 0:
		farm._earn_gold(prize.x)
		farm.inventory.add_brains(prize.y)
		news += "\nPrize of the week: %d gold and %d brains!" % [prize.x, prize.y]
	news += _bury(down)
	farm._results_panel.open("A new record!" if is_record else "Endless invasion", news, battle.line, battle.zombies, promoted)
	if is_record:
		farm._hud.add_child(Confetti.new())
	if waves > 0:
		farm._gain_xp(farm._boosted_xp(EndlessInvasion.xp(waves)))


## Every tenth wave pays a prize the first time. Returns what to say about it.
func _pay_wave_prizes() -> String:
	var count := EndlessInvasion.prizes(farm.records.count(&"best_wave"))
	var gold := 0
	var brains := 0
	for prize in range(farm.records.count(&"wave_prizes") + 1, count + 1):
		gold += Rewards.crops_worth(EndlessInvasion.PRIZE_CROPS * prize)
		brains += EndlessInvasion.PRIZE_BRAINS * prize
	if gold == 0:
		return ""
	farm.records.beat(&"wave_prizes", count)
	farm.inventory.add_brains(brains)
	farm._earn_gold(gold)
	return "\nPrize for wave %d: %d gold and %d brains!" % [count * EndlessInvasion.PRIZE_EVERY, gold, brains]


## So close to home, the ones who were knocked out are up again at once.
func _end_raid(battle: Raid, is_won: bool) -> void:
	var promoted: Array[Zombie] = []
	var news := "They ran around your farm, got bored and went home. Nothing is missing."
	if is_won:
		var gold := Raid.gold(battle.rival, battle.wins)
		promoted = _promote(battle.line)
		farm.records.add(&"raids_beaten")
		farm.inventory.add_brains(1)
		farm._earn_gold(gold)
		news = "They ran home and dropped %d gold and a brain!" % gold + _look_for_brain(battle)
		farm._hud.add_child(Confetti.new())
	farm._results_panel.open("You defended your farm!" if is_won else "Not this time", news, battle.line, battle.zombies, promoted, is_won)
	if is_won:
		farm._gain_xp(farm._boosted_xp(Raid.xp(battle.rival, battle.wins)))


## Finds something for a helper to do. Helpers wait while the player is busy.
func find_work(walker: FarmZombie) -> void:
	if farm.mode != Farm.Mode.WORK or farm._is_pressing:
		return
	var type := walker.zombie.type
	var plot: Plot = null
	var nearest := INF
	for other: Plot in farm.plots.values():
		var away := walker.position.distance_squared_to(other.position)
		if away < nearest and _has_work(type, other):
			nearest = away
			plot = other
	if plot == null:
		return
	walker.send_to_work(farm._paths.stand_by(Rect2i(plot.cell, Vector2i.ONE), walker.position)[0], func() -> void:
		# The player may have been faster, or taken the plot away.
		if is_instance_valid(plot) and farm.plots.get(plot.cell) == plot and farm.mode == Farm.Mode.WORK and _has_work(type, plot):
			_help(type, plot.cell))


func _has_work(type: StringName, plot: Plot) -> bool:
	match type:
		ZombieTypes.FARMHAND:
			return _has_work(&"shambo", plot) or _has_work(&"pip", plot) or _has_work(&"brutus", plot)
		&"brutus":
			return plot.state == Plot.State.EMPTY
		&"pip":
			return plot.state == Plot.State.PLOWED and farm.inventory.has_seed(farm._seeds.selected)
		&"shambo":
			return plot.state == Plot.State.READY and farm.barn != null and farm.barn.stored() < farm.barn.capacity()
		&"drizzle":
			return plot.is_growing() and not plot.is_watered
		&"sprig":
			return plot.is_growing() and not plot.is_tended
	return false


func _help(type: StringName, cell: Vector2i) -> void:
	if type == &"drizzle":
		farm.plots[cell].water(WATER_BOOST)
		Sound.play("water")
		farm._saver.save_soon()
	elif type == &"sprig":
		farm.plots[cell].tend(TEND_BOOST)
		Sound.play("plant")
		farm._saver.save_soon()
	else:
		farm._work(cell, false)
