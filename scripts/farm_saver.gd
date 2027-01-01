class_name FarmSaver
extends RefCounted
## Writes the farm to the save file, and puts it back.

## No crop took longer than this in saves that don't say how long theirs take.
const OLD_GROW_SECONDS := 75.0
## Changes made within this many seconds are saved together.
const SAVE_DELAY := 0.5
## With a long line for the farmer, something changes all the time.
const LONG_DELAY := 4.0
const CHECK_DELAY := 0.5
## These covered more than one cell before saves said how many.
const ALWAYS_LARGE: Array[StringName] = [&"farmhouse", &"greenhouse", &"sentry_fence", &"zombie_hotel"]

var farm: Farm

var _is_save_due := false
var _checked_at := 0


func _init(of: Farm) -> void:
	farm = of


## Saves shortly, so a burst of taps writes the file once. Every change to the
## farm comes through here.
func save_soon() -> void:
	if farm.is_in_bulk:
		return
	var is_long := farm._chores.is_long()
	if not is_long or Time.get_ticks_msec() - _checked_at > CHECK_DELAY * 1000.0:
		look_for_news()
	if _is_save_due:
		return
	_is_save_due = true
	farm.get_tree().create_timer(LONG_DELAY if is_long else SAVE_DELAY).timeout.connect(save_now)


## What a change to the farm may have reached or made possible.
func look_for_news() -> void:
	_checked_at = Time.get_ticks_msec()
	farm._show_goals()
	farm._win_trophies()
	if farm.inventory.brains > 0:
		farm._guide.suggest(&"brains")
	if farm.plots.size() >= 6:
		farm._guide.suggest(&"looking")
	if farm._guide.is_done:
		farm._guide.suggest(&"forest")
		if farm.plots.size() >= 4:
			farm._guide.suggest(&"side_by_side")
	if farm.records.count(&"zombies_grown") >= 2:
		farm._guide.suggest(&"kinds")
	if farm._guide.is_done and farm.barn and farm.barn_level == 0 and farm.inventory.gold >= Barn.LEVELS[1]["price"]:
		farm._guide.suggest(&"bigger_barn")
	var next := Land.after(farm.farm_size)
	if next > 0 and Land.level_of(next) <= farm.experience.level and not farm._builder.has_room():
		farm._guide.suggest(&"land")
	if farm.structures.values().any(func(structure: Structure) -> bool: return Upgrades.can_buy(structure, farm.experience.level, farm.inventory)):
		farm._guide.suggest(&"upgrades")
	farm._guide.refresh()
	if farm.dog and farm.dog.spot != Ground.NO_CELL and not farm._builder.is_free(Rect2i(farm.dog.spot, Vector2i.ONE)):
		farm.dog.leave_spot(false)


## Also writes down when the player left, even if nothing changed.
func save_on_leaving() -> void:
	_is_save_due = true
	save_now()


func save_now() -> void:
	if not _is_save_due or farm._is_erased:
		return
	_is_save_due = false
	var saved_plots: Array[Dictionary] = []
	for cell in farm.plots:
		var plot := farm.plots[cell]
		var about := {
			"col": cell.x, "row": cell.y,
			"state": Plot.State.find_key(plot.state),
			"crop": plot.crop_id, "planted_at": plot.planted_at,
		}
		# Only what is needed, because a large farm has a thousand of them.
		if plot.state >= Plot.State.PLANTED:
			about["grow_seconds"] = plot.grow_seconds
			for what: Array in [["matched", plot.is_matched], ["watered", plot.is_watered], ["fed", plot.is_fed], ["tended", plot.is_tended], ["golden", plot.is_golden]]:
				if what[1]:
					about[what[0]] = true
		if plot.soil > Soil.PLAIN:
			about["soil"] = plot.soil
		saved_plots.append(about)
	var saved_structures: Array[Dictionary] = []
	for cell in farm.structures:
		var structure := farm.structures[cell]
		if cell == structure.cells.position:
			var saved := {
				"id": structure.id, "col": cell.x, "row": cell.y, "flipped": structure.flipped,
			}
			if structure.cells.size != Vector2i.ONE:
				saved["cols"] = structure.cells.size.x
				saved["rows"] = structure.cells.size.y
			if structure.level > 0:
				saved["level"] = structure.level
			if structure is Grave or structure is Workshop:
				saved.merge(structure.to_save())
			saved_structures.append(saved)
	var data := {
		"saved_at": Time.get_unix_time_from_system(),
		"season": farm.season,
		"season_week": farm.season_week,
		"farm_size": farm.farm_size, "crops_planted": farm.crops_planted,
		"plots": saved_plots, "structures": saved_structures,
		"guide_done": farm._guide.is_done, "tips_seen": farm._guide.seen, "tips_waiting": farm._guide.waiting(), "barn_level": farm.barn_level, "bonus_change": farm._bonus_change,
	}
	data.merge(farm.inventory.to_save())
	data.merge(farm.experience.to_save())
	data.merge(farm.energy.to_save())
	data.merge(farm.boosters.to_save())
	data.merge(farm.shortcuts.to_save())
	data.merge(farm.pets.to_save())
	data.merge(farm.paid_items.to_save())
	data.merge(FarmRules.to_save())
	data.merge(farm.endless_week.to_save())
	data.merge(farm.mixed_harvest.to_save())
	data.merge(farm.knacks.to_save())
	data.merge(farm.promo_codes.to_save())
	data.merge(farm.orders.to_save())
	data.merge(farm.records.to_save())
	data.merge(farm.goals.to_save())
	data.merge(farm.challenges.to_save())
	data.merge(farm.event.to_save())
	data.merge(farm.brain_days.to_save())
	data.merge(farm.crop_of_day.to_save())
	data.merge(farm.trophies.to_save())
	data.merge(farm.raids.to_save())
	data.merge(farm.army.to_save())
	data.merge(farm._raid.to_save(farm.army.zombies))
	data.merge(farm.outfit.to_save())
	data.merge(farm.daily.to_save())
	if farm.dog:
		data.merge(farm.dog.to_save())
	if farm.barn:
		data["barn"] = {
			"col": farm.barn_cells.position.x, "row": farm.barn_cells.position.y,
			"crops": farm.barn.crops, "flipped": farm.barn.flipped,
		}
	SaveFile.write(data)


## Puts the saved farm back. Crops kept growing while the game was closed.
## Anything in the save that doesn't fit the farm is left out.
func load_save() -> void:
	var data := SaveFile.read()
	Unlocks.early_level = 0
	FarmRules.now = &""
	if data.is_empty():
		return
	farm.farm_size = clampi(int(data.get("farm_size", 0)), Land.START, Land.MOST)
	farm.left_at = data.get("saved_at", 0.0)
	farm.season = StringName(data.get("season", ""))
	farm.season_week = int(data.get("season_week", -1))
	farm.crops_planted = int(data.get("crops_planted", 0))
	farm.records.restore(data)
	farm.inventory.restore(data)
	Prestige.monument_look = Prestige.look_of(farm.records.count(Prestige.COUNT))
	Experience.part = Prestige.level_part(farm.records)
	farm.experience.stars = farm.records.count(&"legend_stars")
	farm.experience.restore(data)
	FarmRules.restore(data)
	farm.endless_week.restore(data)
	farm.knacks.restore(data)
	farm.use_knacks()
	farm.energy.restore(data)
	farm.boosters.restore(data)
	farm.shortcuts.restore(data)
	farm.pets.restore(data)
	farm.paid_items.restore(data)
	farm.mixed_harvest.restore(data)
	farm.promo_codes.restore(data)
	farm.orders.restore(data)
	farm.goals.restore(data)
	farm.challenges.restore(data)
	farm.event.restore(data)
	farm.brain_days.restore(data)
	farm.crop_of_day.restore(data)
	farm.trophies.restore(data)
	farm.raids.restore(data)
	farm._bonus_change = data.get("bonus_change", 0.0)
	farm.barn_level = clampi(int(data.get("barn_level", 0)), 0, Barn.LEVELS.size() - 1)
	if data.has("barn"):
		var saved: Dictionary = data["barn"]
		var cells := Rect2i(Vector2i(int(saved["col"]), int(saved["row"])), Barn.SPAN)
		if farm._builder.is_free(cells):
			farm._builder.add_barn(cells, saved.get("flipped", false))
			for id: String in saved["crops"]:
				if Farm.CROPS.has(id):
					farm.barn.crops[StringName(id)] = int(saved["crops"][id])
	for saved: Dictionary in data.get("plots", []):
		var cell := Vector2i(int(saved["col"]), int(saved["row"]))
		if farm._builder.is_free(Rect2i(cell, Vector2i.ONE)):
			_restore_plot(farm._builder.add_plot(cell), saved)
	# What is larger now than when it was saved comes last, so that it takes no place from others.
	var grown: Array[Dictionary] = []
	for saved: Dictionary in data.get("structures", []):
		if not Structure.CATALOG.has(StringName(saved["id"])):
			continue
		var cells := _saved_cells(saved)
		if cells.size != Structure.span(StringName(saved["id"]), saved["flipped"]):
			grown.append(saved)
		elif farm._builder.is_free(cells):
			_restore_structure(saved, cells)
	_restore_grown(grown)
	# Last, because it looks at the barn and at what stands where.
	farm.army.restore(data)
	farm._raid.restore(data, farm.army.zombies)
	farm.outfit.restore(data)
	farm.daily.restore(data)
	# Older versions also counted a skipped guide as done.
	farm._guide.is_done = data.get("guide_done", false) and farm.records.count(&"crops_harvested") > 0
	for id: String in data.get("tips_seen", []):
		farm._guide.mark_seen(StringName(id))
	for id: String in data.get("tips_waiting", []):
		if Guide.knows(StringName(id)):
			farm._guide.suggest(StringName(id))
	if farm.inventory.amount(Prices.DOG) > 0:
		farm._bring_dog()
		farm.dog.restore(data)
	if farm.inventory.amount(Pets.CAT) > 0:
		farm._bring_cat()
	# Whoever had a pet before there were houses gets its house as a gift.
	for house in Pets.HOUSES:
		if farm.inventory.amount(Pets.HOUSES[house]) > 0 and farm.inventory.amount(house) == 0 and not farm._has(house):
			farm.inventory.add(house)
			farm._guide.suggest(&"pet_houses")
	# The monument is a gift too, also for farms from before there was one.
	if farm.records.count(Prestige.COUNT) > 0 and farm.inventory.amount(Structure.MONUMENT) == 0 and not farm._has(Structure.MONUMENT):
		farm.inventory.add(Structure.MONUMENT)
	farm.has_prestiged = data.get("has_prestiged", false)
	farm.dress_houses()
	_give_crop_hats()
	if Pets.KINDS.any(func(kind: StringName) -> bool: return farm.inventory.amount(kind) > 0):
		farm._guide.suggest(&"pet_training")
	farm._hint.text = "Welcome back to your farm!" if farm.barn or Prestige.moons(farm.records) == 0 else "A new farm under a harvest moon! Place your barn first."


func _restore_plot(plot: Plot, saved: Dictionary) -> void:
	var state: Plot.State = Plot.State.get(saved["state"], Plot.State.EMPTY)
	var crop_id := StringName(saved["crop"])
	if state >= Plot.State.PLANTED:
		if not Farm.CROPS.has(crop_id):
			state = Plot.State.EMPTY
		else:
			plot.grow_seconds = saved.get("grow_seconds", minf(Farm.GROW_SECONDS[crop_id], OLD_GROW_SECONDS))
			# A clock that was set back must not leave a crop waiting for days.
			plot.planted_at = minf(saved["planted_at"], Time.get_unix_time_from_system())
			plot.is_matched = saved.get("matched", false)
			plot.is_watered = saved.get("watered", false)
			plot.is_tended = saved.get("tended", false)
			plot.is_fed = saved.get("fed", false)
			plot.is_golden = saved.get("golden", false)
	plot.soil = clampi(int(saved.get("soil", Soil.PLAIN)), Soil.PLAIN, Soil.TOP)
	plot.set_state(state, crop_id)


## Whoever planted crops before their hats could be won gets them now.
func _give_crop_hats() -> void:
	for crop: StringName in Farm.CROPS:
		var hat := Outfit.crop_hat(crop)
		if not farm.outfit.owns(hat) and (farm.records.crop_count(crop) > 0
				or farm.plots.values().any(func(plot: Plot) -> bool: return plot.crop_id == crop)):
			farm.outfit.add(hat)
			farm._guide.suggest(&"crop_hats")


## The cells it covered when it was saved. Older versions didn't write that down: back then only
## these covered more than one.
static func _saved_cells(saved: Dictionary) -> Rect2i:
	var size := Structure.span(StringName(saved["id"]), saved["flipped"]) if StringName(saved["id"]) in ALWAYS_LARGE else Vector2i.ONE
	return Rect2i(int(saved["col"]), int(saved["row"]), int(saved.get("cols", size.x)), int(saved.get("rows", size.y)))


func _restore_structure(saved: Dictionary, cells: Rect2i) -> void:
	farm._builder.add_structure(StringName(saved["id"]), cells, saved["flipped"])
	var structure := farm.structures[cells.position]
	structure.level = int(saved.get("level", 0))
	if structure is Grave or structure is Workshop:
		structure.restore(saved)


## What covers more cells in this version stays where it stood if the cells around it are free.
## Otherwise a building moves to the nearest place with enough room, with all that is going on in
## it, and a decoration waits under Building.
func _restore_grown(grown: Array[Dictionary]) -> void:
	# The player needs the buildings more.
	var buildings := grown.filter(func(saved: Dictionary) -> bool: return StringName(saved["id"]) in Structure.BUILDINGS)
	var others := grown.filter(func(saved: Dictionary) -> bool: return StringName(saved["id"]) not in Structure.BUILDINGS)
	for saved: Dictionary in buildings + others:
		var before := _saved_cells(saved)
		var span := Structure.span(StringName(saved["id"]), saved["flipped"])
		var cells := _room_around(before.position, span)
		if cells.has_area():
			_restore_structure(saved, cells)
		elif saved in others:
			farm.inventory.add(StringName(saved["id"]))
			farm._guide.suggest(&"larger_things")
		else:
			cells = farm._builder.room_near(before.position, span)
			# On a farm without any room it keeps its old place, until it is moved.
			_restore_structure(saved, cells if cells.has_area() else before)


func _room_around(cell: Vector2i, span: Vector2i) -> Rect2i:
	for back in span.x + span.y - 1:
		for col in mini(back, span.x - 1) + 1:
			var cells := Rect2i(cell - Vector2i(col, back - col), span)
			if back - col < span.y and farm._builder.is_free(cells):
				return cells
	return Rect2i()
