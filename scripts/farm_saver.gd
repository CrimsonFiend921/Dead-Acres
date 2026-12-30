class_name FarmSaver
extends RefCounted
## Writes the farm to the save file, and puts it back.

## No crop took longer than this in saves that don't say how long theirs take.
const OLD_GROW_SECONDS := 75.0
## Changes made within this many seconds are saved together.
const SAVE_DELAY := 0.5

var farm: Farm

var _is_save_due := false


func _init(of: Farm) -> void:
	farm = of


## Saves shortly, so a burst of taps writes the file once. Every change to the
## farm comes through here.
func save_soon() -> void:
	farm._show_goals()
	farm._win_trophies()
	if farm.inventory.brains > 0:
		farm._guide.suggest(&"brains")
	if farm.plots.size() >= 6:
		farm._guide.suggest(&"looking")
	if farm.farm_size < Farm.max_size and Unlocks.level_of_land(farm.farm_size + 1) <= farm.experience.level and farm._builder.find_spot(Vector2i.ONE) == Ground.NO_CELL:
		farm._guide.suggest(&"land")
	if farm.structures.values().any(func(structure: Structure) -> bool: return Upgrades.can_buy(structure, farm.experience.level, farm.inventory)):
		farm._guide.suggest(&"upgrades")
	farm._guide.refresh()
	if farm.dog and farm.dog.spot != Ground.NO_CELL and not farm._builder.is_free(Rect2i(farm.dog.spot, Vector2i.ONE)):
		farm.dog.leave_spot(false)
	if _is_save_due:
		return
	_is_save_due = true
	farm.get_tree().create_timer(SAVE_DELAY).timeout.connect(save_now)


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
		saved_plots.append({
			"col": cell.x, "row": cell.y,
			"state": Plot.State.find_key(plot.state),
			"crop": plot.crop_id, "planted_at": plot.planted_at,
			"grow_seconds": plot.grow_seconds, "matched": plot.is_matched,
			"watered": plot.is_watered, "fed": plot.is_fed, "golden": plot.is_golden,
		})
	var saved_structures: Array[Dictionary] = []
	for cell in farm.structures:
		var structure := farm.structures[cell]
		if cell == structure.cells.position:
			var saved := {
				"id": structure.id, "col": cell.x, "row": cell.y, "flipped": structure.flipped,
			}
			if structure.level > 0:
				saved["level"] = structure.level
			if structure is Grave or structure is Workshop:
				saved.merge(structure.to_save())
			saved_structures.append(saved)
	var data := {
		"saved_at": Time.get_unix_time_from_system(),
		"farm_size": farm.farm_size, "crops_planted": farm.crops_planted,
		"plots": saved_plots, "structures": saved_structures,
		"guide_done": farm._guide.is_done, "tips_seen": farm._guide.seen, "barn_level": farm.barn_level, "bonus_change": farm._bonus_change,
	}
	data.merge(farm.inventory.to_save())
	data.merge(farm.experience.to_save())
	data.merge(farm.energy.to_save())
	data.merge(farm.boosters.to_save())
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
	if data.is_empty():
		return
	farm.farm_size = clampi(int(data.get("farm_size", 0)), Farm.START_SIZE, Farm.max_size)
	farm.left_at = data.get("saved_at", 0.0)
	farm.crops_planted = int(data.get("crops_planted", 0))
	farm.records.restore(data)
	farm.inventory.restore(data)
	Experience.part = NewFarm.level_part(farm.records)
	farm.experience.restore(data)
	farm.energy.restore(data)
	farm.boosters.restore(data)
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
	for saved: Dictionary in data.get("structures", []):
		var id := StringName(saved["id"])
		if not Structure.CATALOG.has(id):
			continue
		var cells := Rect2i(Vector2i(int(saved["col"]), int(saved["row"])), Structure.span(id))
		if farm._builder.is_free(cells):
			farm._builder.add_structure(id, cells, saved["flipped"])
			farm.structures[cells.position].level = int(saved.get("level", 0))
			if id == Grave.ID:
				(farm.structures[cells.position] as Grave).restore(saved)
			elif farm.structures[cells.position] is Workshop:
				farm.structures[cells.position].restore(saved)
	# Last, because it looks at the barn and at what stands where.
	farm.army.restore(data)
	farm.outfit.restore(data)
	farm.daily.restore(data)
	# Older versions also counted a skipped guide as done.
	farm._guide.is_done = data.get("guide_done", false) and farm.records.count(&"crops_harvested") > 0
	for id: String in data.get("tips_seen", []):
		farm._guide.mark_seen(StringName(id))
	if farm.inventory.amount(Prices.DOG) > 0:
		farm._bring_dog()
		farm.dog.restore(data)
	farm._hint.text = "Welcome back to your farm!" if farm.barn or NewFarm.moons(farm.records) == 0 else "A new farm under a harvest moon! Place your barn first."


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
			plot.is_fed = saved.get("fed", false)
			plot.is_golden = saved.get("golden", false)
	plot.set_state(state, crop_id)
