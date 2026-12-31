class_name WalkThroughs
extends RefCounted
## Guided first tries: the hand leads the player through something new, one tap after the
## other, as soon as it can be done for the first time. Afterwards a tip in Guide.TIPS with
## the same id sums it up. The player can skip every one of them.

const CHANGING := &"walk_changing"
const ALL: Array[StringName] = [&"walk_seeds", &"walk_build", &"walk_pets", &"walk_order", &"walk_job", &"walk_feeding", CHANGING,
	&"walk_goal", &"walk_land", &"walk_kitchen", &"walk_greenhouse"]
## A moment to play in peace before each of them, in seconds.
const PAUSE := 45.0
## Whoever got this far knows how to feed zombies and give them jobs.
const OLD_HAND := 15
## Buildings from the shop that wait to be placed.
const BUILDINGS: Array[StringName] = [&"well", &"scarecrow", &"silo", &"order_board", &"kitchen", &"greenhouse"]

var farm: Farm
## Not kept here, because the lessons keep this.
var lessons: FarmLessons:
	get:
		return farm._lessons
## The one that is going on, or empty.
var current: StringName = &""

var _next_at := 0
## The grave that the player tries a change with, and the cell beside it.
var _grave: Grave
var _bed := Ground.NO_CELL


func _init(of: Farm) -> void:
	farm = of
	wait_a_moment()


func wait_a_moment() -> void:
	_next_at = Time.get_ticks_msec() + roundi(PAUSE * 1000.0)


## The next step, like Guide.next_step, or nothing if there is nothing to try right now.
func next_step() -> Dictionary:
	if current.is_empty():
		if Time.get_ticks_msec() < _next_at or not farm._guide.waiting().is_empty() \
				or farm.mode != Farm.Mode.WORK or not farm._menu.current.is_empty() or farm._icons.is_open:
			return {}
		for id in ALL:
			if id in farm._guide.seen:
				continue
			if _is_known(id):
				farm._guide.mark_seen(id)
			elif _is_possible(id):
				current = id
				break
		if current.is_empty():
			return {}
	if _is_known(current):
		_end(true)
		return {}
	if not _is_possible(current):
		# Not anymore, such as with the gold spent on something else.
		_end(false)
		return {}
	var step: Dictionary = call(String(current).trim_prefix("walk"))
	if not step.is_empty():
		step["skips"] = true
	return step


func skip() -> void:
	farm._guide.mark_seen(current)
	_end(false)


## Leaves out everything that the player did or could have done while the tutorials were off.
func catch_up() -> void:
	for id in ALL:
		if farm.experience.level >= OLD_HAND or _is_known(id) or _is_possible(id):
			farm._guide.mark_seen(id)
	_end(false)


func _end(is_done: bool) -> void:
	if is_done:
		farm._guide.suggest(current)
	current = &""
	_grave = null
	_bed = Ground.NO_CELL
	wait_a_moment()


## Whether the player has done it before, or just now.
func _is_known(id: StringName) -> bool:
	match id:
		&"walk_seeds":
			return farm.plots.values().any(func(plot: Plot) -> bool: return not plot.crop_id.is_empty() and plot.crop_id != Prices.FREE_SEED) \
				or Farm.CROPS.keys().any(func(crop: StringName) -> bool: return crop != Prices.FREE_SEED and farm.records.crop_count(crop) > 0)
		&"walk_build":
			return BUILDINGS.any(farm._has)
		&"walk_pets":
			return Pets.KINDS.any(func(kind: StringName) -> bool: return farm.inventory.amount(kind) > 0)
		&"walk_order":
			return farm.records.count(&"orders_filled") > 0
		&"walk_job":
			return farm.experience.level >= OLD_HAND or farm.army.zombies.any(func(zombie: Zombie) -> bool: return zombie.is_helping)
		&"walk_feeding":
			return farm.experience.level >= OLD_HAND or farm.army.zombies.any(func(zombie: Zombie) -> bool: return not zombie.meal.is_empty())
		CHANGING:
			return farm.records.count(&"mutants_grown") > 0 or is_instance_valid(_grave) and not _grave.is_empty()
		&"walk_goal":
			return farm.goals.ALL.keys().any(func(goal: StringName) -> bool: return farm.goals.step(goal) > 0)
		&"walk_land":
			return farm.farm_size > Land.START
		&"walk_kitchen":
			return farm.records.count(&"dishes_cooked") > 0 or _find(Kitchen.ID) != null and not _find(Kitchen.ID).is_empty()
		&"walk_greenhouse":
			return farm.experience.level >= OLD_HAND or _find(Greenhouse.ID) != null and not _find(Greenhouse.ID).is_empty()
	return true


## Whether everything for it is there.
func _is_possible(id: StringName) -> bool:
	match id:
		&"walk_seeds":
			return farm._has(BuildPicker.SHOP) and (not _seed_in_bag().is_empty() or farm.inventory.gold >= Prices.in_store(_first_seed()))
		&"walk_build":
			return not _bought_building().is_empty() and farm._builder.has_room()
		&"walk_pets":
			var house := _house()
			return farm._builder.has_room() and Unlocks.level_of(house) <= farm.experience.level \
				and (farm.inventory.amount(house) > 0 or farm._has(BuildPicker.SHOP) and farm.inventory.gold >= Prices.in_store(house))
		&"walk_order":
			return farm.barn != null and _find(&"order_board") != null and range(farm.orders.list.size()).any(
				func(index: int) -> bool: return farm.orders.is_open(index) and Orders.can_fill(farm.orders.list[index], farm.barn))
		&"walk_job":
			return farm.army.zombies.any(_is_home)
		&"walk_feeding":
			return farm.barn != null and farm.barn.stored() > 0 and farm.army.zombies.any(_is_home) and farm.records.count(&"invasions_won") > 0
		CHANGING:
			return farm.records.count(&"zombies_grown") >= InvasionPicker.FEWEST and not farm.army.is_full() \
				and not _someone().is_empty() and _find_bed()
		&"walk_goal":
			return not farm.goals.reached().is_empty()
		&"walk_land":
			var next := Land.after(farm.farm_size)
			return next > 0 and Land.level_of(next) <= farm.experience.level and farm.inventory.gold >= Land.price(next)
		&"walk_kitchen", &"walk_greenhouse":
			return farm.barn != null and _find(StringName(String(id).trim_prefix("walk_"))) != null
	return false


func _is_home(zombie: Zombie) -> bool:
	return not zombie.is_out() and not zombie.is_away


func _find(id: StringName) -> Structure:
	for structure: Structure in farm.structures.values():
		if structure.id == id:
			return structure
	return null


## Leads through the planks into a menu. `lead` gives the step inside of it.
func _in_menu(menu: StringName, text: String, lead: Callable) -> Dictionary:
	if farm._menu.current == menu:
		var step: Dictionary = lead.call()
		step["in_menu"] = true
		return step
	if not farm._menu.current.is_empty() or farm.mode != Farm.Mode.WORK:
		return {}
	return lessons.lead_to_icon(menu, text)


func _at_building(structure: Structure, text: String) -> Dictionary:
	if farm.mode != Farm.Mode.WORK or not farm._menu.current.is_empty():
		return {}
	return {"text": text, "at": lessons.spot(structure.position + Vector2(0, -60))}


func _first_seed() -> StringName:
	var best: StringName = &"sunflower"
	for crop in Prices.SEED_PACKS:
		if Unlocks.level_of(crop) <= farm.experience.level and Prices.in_store(crop) < Prices.in_store(best):
			best = crop
	return best


func _seed_in_bag() -> StringName:
	for crop in Prices.SEED_PACKS:
		if farm.inventory.amount(crop) > 0:
			return crop
	return &""


func _bought_building() -> StringName:
	for id in BUILDINGS:
		if farm.inventory.amount(id) > 0:
			return id
	return &""


func _seeds() -> Dictionary:
	var crop := _seed_in_bag()
	if crop.is_empty():
		crop = _first_seed()
		if farm._menu.current == &"shop":
			return {"text": "Choose the %s seeds, and then tap Buy." % Farm.CROPS[crop].to_lower(), "at": farm._shop.spot_to_buy(crop), "in_menu": true}
		return _at_building(_find(BuildPicker.SHOP), "Carrots are free, but other crops sell for much more. Tap your shop to buy seeds.")
	if farm.holds_seed and farm._seeds.selected != Prices.FREE_SEED:
		for plot: Plot in farm.plots.values():
			if plot.state == Plot.State.PLOWED and not plot.is_lined_up:
				return {"text": "Now tap a plowed plot to plant it.", "at": lessons.spot(plot.position)}
		return {"text": "Now you need a plowed plot. Tap an empty one to plow it, and again to plant."}
	if farm._menu.current == &"seeds":
		return {"text": "Tap %s to take these seeds in your hand." % Farm.CROPS[crop], "at": farm._seeds.spot(crop), "in_menu": true}
	if farm._menu.current == &"shop":
		return {"text": "You have new seeds! Close the shop.", "at": farm._menu.close_spot(), "in_menu": true}
	return {"text": "Your new seeds are in this bag. Tap it.", "at": farm._icons.seed_spot()} if farm._menu.current.is_empty() and not farm._icons.is_open else {}


## The house that waits to be placed, or else the first one to buy.
func _house() -> StringName:
	for id in Pets.HOUSES:
		if farm.inventory.amount(id) > 0:
			return id
	return Pets.house_of(Pets.DOG)


func _pets() -> Dictionary:
	var id := _house()
	if farm.inventory.amount(id) > 0:
		if farm._menu.current == &"shop":
			return {"text": "It's yours! Close the shop to place it.", "at": farm._menu.close_spot(), "in_menu": true}
		return _place(id, "Place the house, and your new pet moves in. Tap Building.")
	if farm._menu.current == &"shop":
		return {"text": "A dog house for 300 gold, or a cat house beside it. Choose one, and then tap Buy.", "at": farm._shop.spot_to_buy(id), "in_menu": true}
	return _at_building(_find(BuildPicker.SHOP), "You can get a pet now! A dog or a cat moves in when you place its house. Tap your shop to buy one.")


func _build() -> Dictionary:
	return _place(_bought_building(), "You bought something for your farm! Tap Building to place it.")


func _place(id: StringName, news: String) -> Dictionary:
	var title := Structure.title(id)
	if farm.mode == Farm.Mode.PLACE and farm.placing == id:
		var text := "Drag it where you want it, then tap Place."
		if id in Neighbors.HELPERS:
			text = "It helps the plots around it, on the cells that light up. Drag it between your plots, then tap Place."
		return {"text": text, "at": farm._actions.confirm_spot()}
	return _in_menu(&"building", news,
		func() -> Dictionary: return {"text": "Tap %s." % title, "at": farm._building.spot(id)})


func _order() -> Dictionary:
	return _at_building(_find(&"order_board"), "You have what a neighbor ordered. Tap the order board, and then Send.")


func _job() -> Dictionary:
	return _in_menu(&"zombies", "Your zombies can work on the farm! Tap Zombies.",
		func() -> Dictionary: return _lead_to_zombie("Tap a zombie. Then give it a job."))


func _feeding() -> Dictionary:
	return _in_menu(&"zombies", "A fed zombie fights better in its next invasion. Tap Zombies.",
		func() -> Dictionary: return _lead_to_zombie("Tap a zombie. Then pick a crop to feed it."))


func _lead_to_zombie(text: String) -> Dictionary:
	return {"text": text, "at": farm._zombies.spot_of_zombie(farm.army.zombies.filter(_is_home)[0])}


func _goal() -> Dictionary:
	return _in_menu(&"goals", "You reached a goal! Tap Goals to collect your reward.", func() -> Dictionary: return {})


func _land() -> Dictionary:
	return _in_menu(&"upgrade", "You have enough gold for more land! Tap Upgrade.",
		func() -> Dictionary: return {"text": "Choose the next size, and then tap Buy. The forest makes room for your farm.",
			"at": farm._upgrades.spot_to_buy(Land.id_of(Land.after(farm.farm_size)))})


func _kitchen() -> Dictionary:
	return _at_building(_find(Kitchen.ID), "Dishes sell for much more than crops. Tap your kitchen to cook one.")


func _greenhouse() -> Dictionary:
	return _at_building(_find(Greenhouse.ID), "Crops of every season grow in here. Tap your greenhouse.")


## An empty grave with a plot beside it, or at least with room for one. A plot with a
## crop is best.
func _find_bed() -> bool:
	if is_instance_valid(_grave) and _grave.is_inside_tree() and _grave.is_empty() and _bed_value(_bed) > 0:
		return true
	var best := 0
	for structure: Structure in farm.structures.values():
		if not structure is Grave or not structure.is_empty():
			continue
		for cell in Neighbors.beside(structure.cells.position):
			if _bed_value(cell) > best:
				best = _bed_value(cell)
				_grave = structure
				_bed = cell
	return best > 0


## Whether the player is learning about changes right now. Then this is the grave to learn with,
## even if the hand points at another one.
func learns_with(grave: Grave) -> bool:
	if current != CHANGING:
		return false
	_grave = grave
	return true


## The first kind of zombie that the player can bury right now.
func _someone() -> StringName:
	for type in ZombieTypes.ALL:
		if Unlocks.level_of(type) <= farm.experience.level and farm.army.has_room_for(type) \
				and farm.inventory.gold >= ZombieTypes.price(type, farm.army.seeds):
			return type
	return &""


func _bed_value(cell: Vector2i) -> int:
	if not farm.plots.has(cell):
		return 1 if farm._builder.is_free(Rect2i(cell, Vector2i.ONE)) else 0
	return 2 + farm.plots[cell].state


func _changing() -> Dictionary:
	if not farm.plots.has(_bed):
		if farm.mode == Farm.Mode.PLACE and farm.placing == BuildPicker.PLOT:
			return {"text": "Tap the spot right beside the grave, so that the plot touches it.", "at": lessons.spot(FarmMap.to_world(_bed))}
		return _in_menu(&"building", "A crop right beside a grave can change the zombie in it! For that you need a plot there. Tap Building.",
			func() -> Dictionary: return {"text": "Plots are free. Tap Plot.", "at": farm._building.spot(BuildPicker.PLOT)})
	if farm.mode == Farm.Mode.PLACE:
		return {"text": "This plot touches the grave. Tap Done.", "at": farm._actions.done_spot()} if farm.placing == BuildPicker.PLOT else {}
	var plot := farm.plots[_bed]
	if not plot.crop_id.is_empty():
		if farm._menu.current == &"zombies":
			return {"text": "Choose who to bury, and tap Buy. This first time, the crop changes it for sure.", "at": farm._zombies.spot_to_buy(_someone()), "in_menu": true}
		if farm.holds_seed and farm._menu.current.is_empty():
			return {"text": "Tap Done to put the seeds away.", "at": farm._icons.done_spot()}
		return _at_building(_grave, "There is a crop beside this grave. Bury someone now, before you harvest it. Tap the grave.")
	if farm._menu.current == &"seeds":
		return {"text": "Every crop makes a different change. Carrots make zombies faster. Pick one.", "at": farm._seeds.spot(Prices.FREE_SEED), "in_menu": true}
	if not farm._menu.current.is_empty() or farm.mode != Farm.Mode.WORK:
		return {}
	if plot.is_lined_up:
		return {"text": "The farmer is on the way. Every plot takes a moment."}
	return {"text": "A crop right beside a grave can change the zombie in it! Tap this plot to plow it, and then to plant something.", "at": lessons.spot(plot.position)}
