class_name Upgrades
extends RefCounted
## What the player can improve about a building with gold: twice for each one. Every
## building has its own level, and keeps it when it is deleted and placed again.
## The levels of the player at which they open are in Unlocks, as "kitchen_2" and so on.

## For each building, what the second and the third level cost and do. "now" is what
## the building does before.
const ALL: Dictionary[StringName, Dictionary] = {
	&"well": {"titles": ["Better well", "Best well"], "prices": [10000, 60000], "texts": [
		"Crops you plant around it grow 25% faster.",
		"Crops you plant around it grow 40% faster.",
		"Crops you plant up to 2 tiles away grow 40% faster."]},
	&"kitchen": {"titles": ["Better kitchen", "Best kitchen"], "prices": [15000, 100000], "texts": [
		"It cooks one portion at a time.",
		"It cooks up to 2 portions at a time.",
		"It cooks up to 4 portions at a time."]},
	&"greenhouse": {"titles": ["Better greenhouse", "Best greenhouse"], "prices": [10000, 40000], "texts": [
		"It grows 5 crops at once, in 30 minutes.",
		"It grows 10 crops at once, in 30 minutes.",
		"It grows 20 crops at once, in 20 minutes."]},
	&"sentry_fence": {"titles": ["Better sentry", "Best sentry"], "prices": [25000, 150000], "texts": [
		"A nosy neighbor turns up every 8 hours.",
		"A nosy neighbor turns up every 6 hours and drops half as much gold again.",
		"A nosy neighbor turns up every 6 hours and drops three times as much gold."]},
}
## The highest Structure.level.
const TOP := 2


## The name of an upgrade in Unlocks.
static func id_of(building: StringName, level: int) -> StringName:
	return StringName("%s_%d" % [building, level + 1])


## Whether this is the name of an upgrade.
static func is_one(id: StringName) -> bool:
	return ALL.has(_building(id))


static func title(id: StringName) -> String:
	return ALL[_building(id)]["titles"][_level(id) - 1]


static func picture(id: StringName) -> Texture2D:
	return Structure.texture(_building(id), _level(id))


static func price(building: StringName, level: int) -> int:
	return ALL[building]["prices"][level - 1]


static func text(building: StringName, level: int) -> String:
	return ALL[building]["texts"][level]


## The same by the name of the upgrade.
static func price_of(id: StringName) -> int:
	return price(_building(id), _level(id))


static func text_of(id: StringName) -> String:
	return text(_building(id), _level(id))


## Whether the player should hear about the next level of this building: not before
## the first upgrade is open.
static func is_offered(structure: Structure, player_level: int) -> bool:
	return ALL.has(structure.id) and structure.level < TOP and Unlocks.level_of(id_of(structure.id, 1)) <= player_level


static func can_buy(structure: Structure, player_level: int, inventory: Inventory) -> bool:
	return is_offered(structure, player_level) and Unlocks.level_of(id_of(structure.id, structure.level + 1)) <= player_level \
		and inventory.gold >= price(structure.id, structure.level + 1)


static func _building(id: StringName) -> StringName:
	return StringName(String(id).left(-2)) if String(id).right(2) in ["_2", "_3"] else &""


static func _level(id: StringName) -> int:
	return int(String(id).right(1)) - 1
