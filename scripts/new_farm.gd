class_name NewFarm
extends RefCounted
## Starting over under a harvest moon, once the last level is reached. The farm
## begins again from nothing, but every moon makes the next one easier, for good.

## What each moon gives, up to the third one.
const GOLD_BONUS := 0.2
const XP_BONUS := 0.2
const MOST_MOONS := 3
## Counted in Records, like everything else that stays.
const MOONS := &"harvest_moons"
## Every moon also brings one gift of the player's choice, and each of them up to MOST_GIFTS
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


## The save of the new farm: what stays, with one more moon. `rule` is one of FarmRules.
static func save_of(farm: Farm, gifts: Array[StringName], rule: StringName = &"") -> Dictionary:
	farm.records.add(MOONS)
	for gift in gifts:
		if gift in gifts_left(farm.records):
			farm.records.add(gift)
	var data := {"guide_done": true, "tips_seen": farm._guide.seen, "grown": farm.army.grown, "mutated": farm.army.mutated,
		"collection": farm.army._found, "statues": farm.army.honored, "farm_rule": rule}
	for kept: Dictionary in [farm.records.to_save(), farm.goals.to_save(), farm.trophies.to_save(), farm.outfit.to_save(),
			farm.daily.to_save(), farm.promo_codes.to_save(), farm.challenges.to_save(), farm.brain_days.to_save(), farm.shortcuts.to_save(), farm.pets.to_save(), farm.paid_items.to_save(), farm.endless_week.to_save()]:
		data.merge(kept)
	# The neighbors have to be beaten again, one after the other.
	for beaten: String in ["wins_at", "rank_wins", "ranks"]:
		data[beaten] = {}
	var trophies: Dictionary[StringName, int] = {}
	for id in farm.trophies.won:
		var metal: StringName = Trophies.ALL[id]["metal"]
		trophies[metal] = trophies.get(metal, 0) + 1
	data["early_level"] = 0
	data["gold"] = Prices.STARTING_GOLD
	# So do the statues, to be placed again.
	for type in farm.army.honored:
		trophies[Army.STATUE % type] = 1
	data["owned"] = trophies
	var best := best_zombie(farm.army)
	if best:
		best.back_at = 0.0
		best.errand = &""
		data["army"] = [best.to_save()]
	return data
