class_name News
extends RefCounted
## The tip for everything that a new level opens: what it does, where it is and what it costs.
## It is put together from the numbers of the game, so it can't get out of date. Each line is
## a phrase of its own for the translation.

## These are explained by a tip in Guide.TIPS already, once they can be used.
const ELSEWHERE: Dictionary[StringName, StringName] = {
	Grave.ID: &"zombies", &"shambo": &"zombies", Knacks.BOOTS: &"knacks", &"zomb_gro": &"zomb_gro",
	ZombieTypes.FARMHAND: ZombieTypes.FARMHAND, &"sprig": &"planted", &"rich_soil": &"soil", Errands.ID: Errands.ID, &"brack": &"shields", &"prestige": &"prestige",
}
## The crops of the late levels, which are worth it for the zombies they make.
const STRONG_CROPS: Array[StringName] = [&"garlic", &"artichoke", &"beet", &"pineapple", &"ghost_pepper", &"dragon_fruit"]
const TOOLS: Dictionary[StringName, String] = {
	&"harvest_all": "It lines up every ripe crop with one tap.",
	&"water_all": "It waters all your growing crops with one tap.",
	&"plant_all": "It plants all your plowed plots with one tap.",
}


## Empty for seeds and for what is only pretty. The window of the new level shows those.
static func text(id: StringName) -> String:
	if ELSEWHERE.has(id):
		return ""
	if ZombieTypes.ALL.has(id):
		return _lines("New zombie: %s" % ZombieTypes.title(id), "On the farm: %s" % ZombieTypes.ALL[id]["job"],
			"Tap an empty grave to bury one, for %s gold." % HudStyle.number(ZombieTypes.ALL[id]["price"]))
	if id in ZombieTypes.MORE_FARMHANDS:
		var more := ZombieTypes.MORE_FARMHANDS.find(id) + 1
		return _lines("New: One more Farmhand", "You can have %d Farmhands now." % (more + 1),
			"Tap an empty grave to bury one, for %s gold." % HudStyle.number(ZombieTypes.price(ZombieTypes.FARMHAND, more)))
	if STRONG_CROPS.has(id):
		return _lines("New seeds: %s" % Farm.CROPS[id], "Plant some beside a grave: the later a crop, the stronger the zombies it can make.",
			"Tap your shop to buy them, for %s gold a pack." % HudStyle.number(Prices.in_store(id)))
	if DecorSets.ALL.has(id):
		return _lines("New decorations: %s" % DecorSets.title(id), "%d pieces that belong together. Collect them all." % DecorSets.ALL[id]["pieces"].size(),
			"Buy them in your shop, under %s, from %s gold." % [DecorSets.TAB, HudStyle.number(DecorSets.cheapest(id))])
	if Land.is_land(id):
		var size := int(String(id).trim_prefix("land_"))
		return _lines("New: More land", "Your farm can grow to %s." % Land.title(size), _under_upgrade("Land", Land.price(size)))
	if Knacks.ALL.has(id):
		return _lines("New: %s" % Knacks.ALL[id]["title"], Knacks.ALL[id]["text"] % Knacks.ALL[id]["steps"][0],
			_under_upgrade("Farmer" if id in Knacks.FARMER else "Zombies", Knacks.ALL[id]["prices"][0]))
	if id in Soil.IDS:
		var soil := Soil.IDS.find(id)
		return _lines("New: %s" % Soil.TITLES[soil], Soil.TEXTS[soil], _under_upgrade("Soil", Soil.PRICES[soil]))
	if Upgrades.is_one(id):
		return _lines("New: %s" % Upgrades.title(id), Upgrades.text_of(id),
			"Tap the one on your farm to upgrade it, for %s gold." % HudStyle.number(Upgrades.price_of(id)))
	if TOOLS.has(id):
		return _lines("New: %s" % LevelPanel.name_of(id), TOOLS[id], "It's free. Tap Tools in the menu.")
	match id:
		Zombie.TRAINING:
			return _lines("New: %s" % Zombie.TRAINING_TITLE, "Every training makes a zombie tougher and stronger, for good.",
				"Tap Zombies in the menu, and then one of them.")
		&"barn_3":
			return _lines("New: %s" % Barn.LEVELS[3]["title"], "It holds %d crops, and %d zombies can live on your farm." % [Barn.LEVELS[3]["capacity"], Barn.LEVELS[3]["army"]],
				"Tap your barn to upgrade it, for %s gold." % HudStyle.number(Barn.LEVELS[3]["price"]))
		&"brain_berry":
			return _lines("New: %s" % Farm.CROPS[id], "Every ripe berry has a brain in it.", "Nobody sells the seeds, but harvests hide one now and then.")
	if is_building(id):
		return _lines("New: %s" % Structure.title(id), Structure.about(id),
			"Buy it in your shop, under %s, for %s gold. Then place it on your farm." % [_tab_of(id), HudStyle.number(Prices.STRUCTURES[id])])
	return ""


## Whether the shop sells it and it does something.
static func is_building(id: StringName) -> bool:
	return Prices.STRUCTURES.has(id) and (Structure.JOBS.has(id) or Structure.USES.has(id))


## Which building on the farm the hand points at, or empty for the planks.
static func leads_to(id: StringName) -> StringName:
	if ZombieTypes.ALL.has(id) or id in ZombieTypes.MORE_FARMHANDS:
		return Grave.ID
	if Upgrades.is_one(id):
		return Upgrades._building(id)
	if id == &"barn_3":
		return BuildPicker.BARN
	return BuildPicker.SHOP if is_building(id) or DecorSets.ALL.has(id) else &""


static func _under_upgrade(tab: String, price: int) -> String:
	return "Tap Upgrade in the menu, then %s. It costs %s gold." % [tab, HudStyle.number(price)]


static func _tab_of(id: StringName) -> String:
	var things := BuildPicker.tabs()
	for tab: String in things:
		if id in things[tab]:
			return tab
	return ""


static func _lines(title: String, about: String, where: String) -> String:
	return "\n".join([title, about, where])
