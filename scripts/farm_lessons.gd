class_name FarmLessons
extends RefCounted
## The steps of the tutorial: what a new player has to do next, and where the hand
## points.

var farm: Farm

## The last thing on the farm that the hand pointed at.
var _shown := Vector2.INF


func _init(of: Farm) -> void:
	farm = of


## Where to point for something on the farm. The view moves there once if it is out of sight.
func _spot(point: Vector2) -> Vector2:
	if not _shown.is_equal_approx(point):
		_shown = point
		if farm._fingers.is_empty():
			farm._view.bring_into_view(point)
	return farm._view.screen_spot(point)


## The next thing a new player has to do, for the tutorial. See Guide.next_step.
func next_step() -> Dictionary:
	if farm.barn == null:
		return _lead_to_building(BuildPicker.BARN, "This is your barn. Drag it where you want it, then tap Place.",
			"Your first barn is free. Tap Barn.",
			"First you need a barn. It keeps everything you harvest. Tap Building." if farm.crops_planted > 0
			else "Welcome to Dead Acres! First you need a barn, which keeps everything you harvest. Tap Building.")
	if farm.mode != Farm.Mode.WORK and not (farm.mode == Farm.Mode.PLACE and farm.placing == BuildPicker.PLOT):
		return _lead_to_placing()
	var has_sold := farm.records.count(&"gold_earned") > 0
	if farm.records.count(&"crops_harvested") == 0 or not has_sold and farm.barn.stored() == 0:
		return _teach_harvest()
	if not has_sold:
		return {"text": "Your harvest is in the barn. Tap the barn to see your crops and sell them.",
			"at": _spot(farm.barn.position + Vector2(0, -90))}
	if farm.records.count(&"zombies_grown") == 0:
		if not farm._has(BuildPicker.SHOP) and farm._can_build_shop():
			return _lead_to_building(BuildPicker.SHOP, "This is your shop. Drag it where you want it, then tap Place.",
				"The shop is free. Tap Shop.", "You have gold to spend! Put up a shop, where you buy seeds and buildings. Tap Building.")
		return _teach_graves()
	if farm.records.count(&"invasions_won") == 0:
		return _teach_invasion()
	farm._guide.is_done = true
	return {}


## Points at the button that places what the player is holding.
func _lead_to_placing() -> Dictionary:
	if farm.mode != Farm.Mode.PLACE or farm.records.count(&"zombies_grown") > 0:
		return {}
	return {"text": "Drag the %s where you want it, then tap Place." % BuildPicker.title(farm.placing).to_lower(),
		"at": farm._actions.confirm_spot()}


## Points at the Building icon, then at the card, then at Place.
func _lead_to_building(id: StringName, place_text: String, card_text: String, icon_text: String) -> Dictionary:
	if farm.mode == Farm.Mode.PLACE and farm.placing == id:
		return {"text": place_text, "at": farm._actions.confirm_spot()}
	if farm.mode != Farm.Mode.WORK:
		return {}
	if farm._menu.current == &"building":
		return {"text": card_text, "at": farm._building.spot(id), "in_menu": true}
	if not farm._menu.current.is_empty():
		return {"text": "%s Close this menu first." % icon_text, "at": farm._menu.close_spot(), "in_menu": true}
	return _lead_to_icon(&"building", icon_text)


## Points at the planks, and then at the icon in their menu.
func _lead_to_icon(menu: StringName, text: String) -> Dictionary:
	if farm._icons.is_open:
		return {"text": text, "at": farm._icons.spot(menu), "in_menu": true}
	return {"text": "%s It's behind these planks." % text, "at": farm._icons.planks_spot()}


func _teach_harvest() -> Dictionary:
	if farm.mode == Farm.Mode.PLACE:
		return {"text": "Crops grow on plots. Tap Place to put one here.", "at": farm._actions.confirm_spot()}
	if farm.plots.is_empty():
		var spot := farm._builder.find_spot(Vector2i.ONE)
		return {"text": "Now make a plot to grow crops on. Tap the grass.",
			"at": _spot(FarmMap.to_world(spot)) if spot != Ground.NO_CELL else Vector2.INF}
	# The plot that has come furthest.
	var plot: Plot = farm.plots.values().reduce(func(best: Plot, other: Plot) -> Plot:
		return other if other.state > best.state else best)
	var at := _spot(plot.position + Vector2(0, -20))
	if plot.is_lined_up:
		return {"text": "The farmer is on the way. Every plot takes a moment."}
	match plot.state:
		Plot.State.EMPTY:
			return {"text": "Tap the plot to plow it.", "at": at}
		Plot.State.PLOWED:
			return {"text": "The soil is ready. Tap it again to plant a %s." % Farm.CROPS[farm._seeds.selected].to_lower(), "at": at}
		Plot.State.READY:
			return {"text": "Your %s is ripe! Tap it to harvest it." % Farm.CROPS[plot.crop_id].to_lower(),
				"at": _spot(plot.position + plot.crop_middle())}
	if farm._care.offers_water(plot):
		return {"text": "This is how long it still needs. Tap the watering can to help it along!", "at": farm._care.water_spot()}
	return {"text": "Your %s is growing. Tap it to see how long it still needs." % Farm.CROPS[plot.crop_id].to_lower(),
		"at": _spot(plot.position + plot.crop_middle())}


func _shop_spot() -> Vector2:
	for structure: Structure in farm.structures.values():
		if structure.id == BuildPicker.SHOP:
			return _spot(structure.position + Vector2(0, -60))
	return Vector2.INF


func _teach_graves() -> Dictionary:
	var level := Unlocks.level_of(Grave.ID)
	if farm.experience.level < level:
		farm._guide.suggest(&"swiping")
		return {"text": "Well done! Keep planting and harvesting to reach level %d. Then you can grow zombies." % level}
	var graves := farm.structures.values().filter(func(structure: Structure) -> bool: return structure is Grave)
	if graves.is_empty():
		if farm.inventory.amount(Grave.ID) > 0:
			return _lead_to_building(Grave.ID, "", "Tap Grave to place it.", "You have a grave. Tap Building to place it.")
		if farm._menu.current == &"shop":
			return {"text": "Zombies grow in graves. Tap Grave, and then Buy.", "at": farm._shop.spot_to_buy(Grave.ID), "in_menu": true}
		if farm.inventory.gold < Prices.in_store(Grave.ID):
			return {"text": "Time to grow zombies! A grave costs %d gold. Harvest and sell a few more crops." % Prices.in_store(Grave.ID)}
		return {"text": "Time to grow zombies! They need a grave. Tap your shop.", "at": _shop_spot()}
	var grave: Grave = graves[0]
	var at := _spot(grave.position + Vector2(0, -60))
	if grave.is_empty():
		if farm._menu.current == &"zombies":
			return {"text": "Choose who to bury, and tap Buy. Shambo is a good first zombie.", "at": farm._zombies.spot_to_buy(&"shambo"), "in_menu": true}
		return {"text": "Tap the grave to bury someone in it.", "at": at}
	if grave.is_ready():
		return {"text": "%s wants to get out! Tap the grave." % ZombieTypes.title(grave.type), "at": at}
	return {"text": "%s rises in %s. Keep farming until then." % [
		ZombieTypes.title(grave.type), PlotSign.brief_time(grave.seconds_left())]}


func _teach_invasion() -> Dictionary:
	var ready := farm.army.zombies.filter(func(zombie: Zombie) -> bool: return not zombie.is_out()).size()
	if farm.army.zombies.size() < InvasionPicker.FEWEST:
		return {"text": "You have %d of the %d zombies you need to invade a neighbor. Grow some more!" % [
			farm.army.zombies.size(), InvasionPicker.FEWEST]}
	if ready < InvasionPicker.FEWEST:
		return {}
	if farm._menu.current == &"invasion":
		return {"text": "Your zombies fight by themselves, first in line first. Tap Invade when you're ready.",
			"at": farm._raid.go_spot(), "in_menu": true}
	return _lead_to_icon(&"invasion", "Your army is ready! Tap Invasion to raid Old Pete's farm.")
