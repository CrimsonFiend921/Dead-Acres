class_name Prestige
extends RefCounted
## Starting over under a harvest moon, from level 50 on. The farm begins again from nothing,
## but every moon makes the next one easier, for good. A badge, a title and a monument show
## how often the player did it.

## Its name in Unlocks.
const ID := &"prestige"
## How often, in Records.
const COUNT := &"prestiges"
## From which level it brings how many harvest moons, and how many brains on top. A farm
## reaches level 50 in less than half of the time to level 100, so waiting has to pay more.
const REWARDS: Dictionary[int, Dictionary] = {
	50: {"moons": 1, "brains": 10},
	75: {"moons": 2, "brains": 30},
	100: {"moons": 3, "brains": 75},
}
## The badge, from this many times on.
const METALS: Dictionary[int, String] = {
	1: "hud/prestige_1.png",
	3: "hud/prestige_2.png",
	5: "hud/prestige_3.png",
	10: "hud/prestige_4.png",
}
## What the player is called, from this many times on.
const TITLES: Dictionary[int, String] = {
	1: "Grave Farmer",
	2: "Night Sower",
	3: "Crypt Keeper",
	5: "Moon Reaper",
	7: "Lord of the Crypt",
	10: "Blood Moon Legend",
}

## What each moon gives, up to the third one.
const GOLD_BONUS := 0.2
const XP_BONUS := 0.2
const MOST_MOONS := 3
## Counted in Records, like everything else that stays.
const MOONS := &"harvest_moons"
## Every moon also brings one gift of the player's choice, or two with one of FarmRules, and each of them up to MOST_GIFTS
## times. Counted in Records too. `step` is what one adds.
const GOLD := &"moon_gold"
const GROWTH := &"moon_growth"
const STRENGTH := &"moon_strength"
const GIFTS: Dictionary[StringName, Dictionary] = {
	GOLD: {"title": "Golden moon", "text": "15% more gold for every harvest", "step": 0.15},
	GROWTH: {"title": "Green moon", "text": "Crops grow 8% faster", "step": 0.08},
	STRENGTH: {"title": "Wild moon", "text": "Zombies 10% tougher and stronger", "step": 0.1},
}
const MOST_GIFTS := 3
const PICTURE := preload("res://assets/sprites/hud/harvest_moon.png")


## How the monument looks now: 0 for the first time. Only a new farm changes it.
static var monument_look := 0


## The reward at this level, or empty if it is too early.
static func reward(level: int) -> Dictionary:
	var best := {}
	for from in REWARDS:
		if level >= from:
			best = REWARDS[from]
	return best


## The next level that brings more, or 0.
static func better_from(level: int) -> int:
	for from in REWARDS:
		if from > level:
			return from
	return 0


static func badge(count: int) -> Texture2D:
	return Sprites.texture(_reached(METALS, count))


static func title(count: int) -> String:
	return _reached(TITLES, count)


static func _reached(steps: Dictionary, count: int) -> String:
	var best := ""
	for from: int in steps:
		if count >= from:
			best = steps[from]
	return best


static func look_of(count: int) -> int:
	return clampi(count, 1, Structure.MONUMENT_PIECES) - 1


## "1 harvest moon", with the brains that come along.
static func reward_text(level: int) -> String:
	var about := reward(level)
	return ("%d harvest moon and %d brains" if about["moons"] == 1 else "%d harvest moons and %d brains") % [about["moons"], about["brains"]]


## How many gifts the player chooses.
static func gifts_for(level: int, rule: StringName) -> int:
	return reward(level)["moons"] * (1 if rule.is_empty() else 2)


static func moons(records: Records) -> int:
	return mini(records.count(MOONS), MOST_MOONS)


## Extra gold for every harvest.
static func gold_bonus(records: Records) -> float:
	return GOLD_BONUS * moons(records) + gift_bonus(GOLD, records)


## What all gifts of one kind add up to.
static func gift_bonus(gift: StringName, records: Records) -> float:
	return GIFTS[gift]["step"] * mini(records.count(gift), MOST_GIFTS)


## The ones the player can still choose.
static func gifts_left(records: Records) -> Array[StringName]:
	return GIFTS.keys().filter(func(gift: StringName) -> bool: return records.count(gift) < MOST_GIFTS)


## The part of the usual XP that every level takes.
static func level_part(records: Records) -> float:
	return 1.0 - XP_BONUS * moons(records)


static func text(of_moons: int) -> String:
	return "%d%% more gold for every harvest, and levels that take %d%% less XP" % [
		roundi(GOLD_BONUS * 100.0) * of_moons, roundi(XP_BONUS * 100.0) * of_moons]


## The zombie that comes along: the one with the most wins and training.
static func best_zombie(army: Army) -> Zombie:
	var best: Zombie = null
	for zombie in army.zombies:
		if best == null or zombie.rank() * 2 + zombie.training > best.rank() * 2 + best.training:
			best = zombie
	return best


## The save of the new farm: what stays, with the new moons. What was won stays too, and what
## was paid for with brains, but nothing that was bought with gold. `rule` is one of FarmRules.
static func save_of(farm: Farm, gifts: Array[StringName], rule: StringName = &"") -> Dictionary:
	var about := reward(farm.experience.level)
	farm.records.add(MOONS, about.get("moons", 0))
	farm.records.add(COUNT)
	for gift in gifts:
		if gift in gifts_left(farm.records):
			farm.records.add(gift)
	var data := {"guide_done": true, "tips_seen": farm._guide.seen, "grown": farm.army.grown, "mutated": farm.army.mutated,
		"collection": farm.army._found, "statues": farm.army.honored, "farm_rule": rule, "has_prestiged": true}
	for kept: Dictionary in [farm.records.to_save(), farm.goals.to_save(), farm.trophies.to_save(), farm.outfit.to_save(),
			farm.daily.to_save(), farm.promo_codes.to_save(), farm.challenges.to_save(), farm.brain_days.to_save(), farm.shortcuts.to_save(), farm.pets.to_save(), farm.paid_items.to_save(), farm.endless_week.to_save()]:
		data.merge(kept)
	# The neighbors have to be beaten again, one after the other.
	for beaten: String in ["wins_at", "rank_wins", "ranks"]:
		data[beaten] = {}
	# Prizes, statues and trophies, wherever they are now, to be placed again.
	var owned: Dictionary[StringName, int] = {}
	for id in Structure.WON:
		owned[id] = farm.inventory.amount(id)
	for cell in farm.structures:
		var structure := farm.structures[cell]
		if structure.id in Structure.WON and cell == structure.cells.position:
			owned[structure.id] += 1
	for metal in Trophies.METALS:
		owned[metal] = farm.trophies.won.filter(func(id: StringName) -> bool: return Trophies.ALL[id]["metal"] == metal).size()
	# The pets come along, and get their houses as a gift, see FarmSaver.
	for kind in Prices.PETS:
		owned[kind] = farm.inventory.amount(kind)
	data["early_level"] = 0
	data["gold"] = Prices.STARTING_GOLD
	data["brains"] = farm.inventory.brains + about.get("brains", 0)
	data["owned"] = owned
	var best := best_zombie(farm.army)
	if best:
		best.back_at = 0.0
		best.errand = &""
		data["army"] = [best.to_save()]
	return data
