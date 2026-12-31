class_name Trophies
extends RefCounted
## Trophies for the big milestones of a farm. Each can be won once. A trophy also
## is a decoration, which the player can place on the farm.

const BRONZE := &"trophy_bronze"
const SILVER := &"trophy_silver"
const GOLD := &"trophy_gold"
const METALS: Array[StringName] = [BRONZE, SILVER, GOLD]

## `needs` is the number that `counts` has to reach. See count().
const ALL: Dictionary[StringName, Dictionary] = {
	&"green_thumb": {"title": "Green Thumb", "text": "Harvest 250 crops", "metal": BRONZE, "counts": &"crops_harvested", "needs": 250},
	&"good_neighbor": {"title": "Good Neighbor", "text": "Fill 10 orders", "metal": BRONZE, "counts": &"orders_filled", "needs": 10},
	&"raider": {"title": "Raider", "text": "Win 5 invasions", "metal": BRONZE, "counts": &"invasions_won", "needs": 5},
	&"full_house": {"title": "Full House", "text": "Have 8 zombies at once", "metal": BRONZE, "counts": &"army", "needs": 8},
	&"master_chef": {"title": "Master Chef", "text": "Cook 50 dishes", "metal": SILVER, "counts": &"dishes_cooked", "needs": 50},
	&"zombie_expert": {"title": "Zombie Expert", "text": "Grow all 7 kinds of zombies", "metal": SILVER, "counts": &"kinds", "needs": 7},
	&"money_bags": {"title": "Money Bags", "text": "Earn 10,000 gold", "metal": SILVER, "counts": &"gold_earned", "needs": 10000},
	&"boss_beater": {"title": "Boss Beater", "text": "Beat 10 bosses", "metal": SILVER, "counts": &"bosses_beaten", "needs": 10},
	&"crop_collector": {"title": "Crop Collector", "text": "Find half of all crop zombies", "metal": GOLD, "counts": &"variants", "needs": 66},
	&"harvest_hero": {"title": "Harvest Hero", "text": "Harvest 2500 crops", "metal": GOLD, "counts": &"crops_harvested", "needs": 2500},
	&"star_trainer": {"title": "Star Trainer", "text": "Get a zombie to five stars", "metal": GOLD, "counts": &"stars", "needs": 5},
	&"land_owner": {"title": "Land Owner", "text": "Buy all the land", "metal": GOLD, "counts": &"land", "needs": Land.MOST},
	&"legend": {"title": "Farm Legend", "text": "Reach level 20", "metal": GOLD, "counts": &"level", "needs": 20},
	&"old_hand": {"title": "Old Hand", "text": "Reach level 50", "metal": SILVER, "counts": &"level", "needs": 50},
	&"wave_breaker": {"title": "Wave Breaker", "text": "Beat 20 endless waves", "metal": SILVER, "counts": &"best_wave", "needs": 20},
	&"courier": {"title": "Star Courier", "text": "Fill 250 orders", "metal": SILVER, "counts": &"orders_filled", "needs": 250},
	&"millionaire": {"title": "Millionaire", "text": "Earn 1,000,000 gold", "metal": GOLD, "counts": &"gold_earned", "needs": 1000000},
	&"top_rank": {"title": "Top Rank", "text": "Win an invasion at rank 5", "metal": GOLD, "counts": &"best_rank", "needs": 5},
	&"moonstruck": {"title": "Moonstruck", "text": "Begin again under a harvest moon", "metal": GOLD, "counts": &"harvest_moons", "needs": 1},
	&"immortal": {"title": "True Legend", "text": "Reach level 100", "metal": GOLD, "counts": &"level", "needs": 100},
}

var won: Array[StringName] = []


## Notes every trophy the farm has earned by now, and returns the new ones.
func win(farm: Farm) -> Array[StringName]:
	var new: Array[StringName] = []
	for id in ALL:
		if id not in won and count(id, farm) >= ALL[id]["needs"]:
			new.append(id)
	won.append_array(new)
	return new


## How far the player is, up to what the trophy needs.
static func count(id: StringName, farm: Farm) -> int:
	var reached := 0
	match ALL[id]["counts"]:
		&"army":
			reached = farm.army.zombies.size()
		&"kinds":
			reached = farm.army.grown.size()
		&"variants":
			reached = farm.army.found_in_all()
		&"stars":
			for zombie in farm.army.zombies:
				reached = maxi(reached, zombie.rank())
		&"land":
			reached = farm.farm_size
		&"level":
			reached = farm.experience.level
		var record:
			reached = farm.records.count(record)
	return mini(reached, ALL[id]["needs"])


static func picture(id: StringName) -> Texture2D:
	return Structure.texture(ALL[id]["metal"])


func to_save() -> Dictionary:
	return {"trophies": won}


func restore(data: Dictionary) -> void:
	won.clear()
	for id: String in data.get("trophies", []):
		if ALL.has(id) and StringName(id) not in won:
			won.append(StringName(id))
