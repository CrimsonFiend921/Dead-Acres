class_name Rival
extends RefCounted
## The neighbors that zombies invade. Each farm gets better guarded after every
## win on it. All starting values, to tune by playing.

## `needs` wins on the farm before it open the next one, and the player needs its level in Unlocks.
## `shields` hold off what is thrown, except from those who throw themselves. `hands` guard it at
## first, and `power` makes them stronger than the first farm's. Every
## `thrower_every`th stays back and throws tomatoes. They wear what is `worn` there. The `boss` comes out last.
const ALL: Dictionary[StringName, Dictionary] = {
	&"pete": {"title": "Old Pete's farm", "short": "Old Pete",
		"needs": 0, "hands": 3, "most_hands": 10, "power": 1.0, "thrower_every": 3,
		"worn": [&"shirt_green", &"overalls_brown"], "gold": 60, "gold_step": 20, "brains": 1, "xp": 15},
	&"plum": {"title": "Grandpa Plum's orchard", "short": "Grandpa Plum",
		"needs": 3, "hands": 5, "most_hands": 11, "power": 1.65, "thrower_every": 2,
		"worn": [&"shirt_cream", &"overalls_purple"], "gold": 140, "gold_step": 25, "brains": 2, "xp": 35,
		"boss": {"title": "Grandpa Plum", "health": 5.0, "damage": 1.7, "speed": 0.75, "pause": 2.0,
			"reach": 3.4, "splash": 1.5, "worn": [&"hat_party", &"shirt_pink", &"overalls_purple"], "thrown": &"pumpkin"}},
	&"bristle": {"title": "Baron Bristle's ranch", "short": "Baron Bristle",
		"needs": 3, "hands": 6, "most_hands": 12, "power": 1.75, "thrower_every": 4,
		"worn": [&"shirt_black", &"overalls_red"], "gold": 260, "gold_step": 35, "brains": 3, "xp": 70,
		"boss": {"title": "Baron Bristle", "health": 9.0, "damage": 2.4, "speed": 0.7, "pause": 1.8,
			"reach": 1.4, "splash": 1.8, "worn": [&"hat_top", &"shirt_black", &"overalls_gold"]}},
	&"brack": {"title": "Captain Brack's swamp", "short": "Captain Brack",
		"needs": 3, "hands": 6, "most_hands": 12, "power": 2.9, "thrower_every": 4, "shields": true,
		"twist": "Their shields stop most of what is thrown from afar.",
		"worn": [&"shirt_stripes", &"overalls_green"], "gold": 500, "gold_step": 45, "brains": 3, "xp": 130,
		"boss": {"title": "Captain Brack", "health": 8.0, "damage": 1.9, "speed": 0.8, "pause": 1.6,
			"reach": 1.6, "splash": 1.6, "worn": [&"hat_cap", &"shirt_stripes", &"overalls_brown"]}},
}
const FIRST := &"pete"

const HAND: Dictionary = {"health": 42, "damage": 7, "speed": 0.8, "pause": 1.1, "reach": 1.15}
const THROWER: Dictionary = {"health": 30, "damage": 6, "speed": 0.7, "pause": 1.7, "reach": 3.4}
## Health and damage grow by this much with every win.
const HEALTH_STEP := 0.14
const DAMAGE_STEP := 0.09
## After this many wins it stays as hard as it is.
const MOST_WINS := 20
## After the last of those wins the player can raise the farm to a higher rank: how many
## times as strong the guards are there. So many wins on one rank open the next.
const RANKS: Array[float] = [1.0, 1.25, 1.5, 1.75, 2.0, 2.25]
const RANK_WINS := 3
## Gold and XP that every rank adds, as a part of the usual.
const RANK_LOOT := 0.25
## Gold for getting some guards even in a lost invasion.
const CONSOLATION := 4


## The farm that has to be beaten to open this one, or empty for the first.
static func before(id: StringName) -> StringName:
	var index := ALL.keys().find(id)
	return ALL.keys()[index - 1] if index > 0 else &""


static func is_open(id: StringName, records: Records) -> bool:
	return wins_missing(id, records) == 0 and Rewards.level >= level_of(id)


static func level_of(id: StringName) -> int:
	return Unlocks.level_of(id)


## How many more wins on the farm before it open this one.
static func wins_missing(id: StringName, records: Records) -> int:
	return 0 if id == FIRST else maxi(0, ALL[id]["needs"] - records.wins_at(before(id)))


static func title(id: StringName) -> String:
	return ALL[id]["title"]


## The highest rank the player can choose there.
static func open_rank(id: StringName, records: Records) -> int:
	if not ALL.has(id) or records.wins_at(id) < MOST_WINS:
		return 0
	@warning_ignore("integer_division")
	return mini(1 + records.rank_wins(id) / RANK_WINS, RANKS.size() - 1)


## Everyone who guards the farm, the boss included.
static func hands(id: StringName, wins: int) -> int:
	@warning_ignore("integer_division")
	return mini(ALL[id]["hands"] + (wins + 1) / 2, ALL[id]["most_hands"])


static func is_boss(id: StringName, index: int, wins: int) -> bool:
	return ALL[id].has("boss") and index == hands(id, wins) - 1


static func is_thrower(id: StringName, index: int) -> bool:
	var every: int = ALL[id]["thrower_every"]
	return index % every == every - 1


## The stats of the one who comes out at `index`.
static func stats(id: StringName, index: int, wins: int, rank := 0) -> Dictionary:
	var result: Dictionary
	if is_boss(id, index, wins):
		result = HAND.duplicate()
		var boss: Dictionary = ALL[id]["boss"]
		result["health"] *= boss["health"]
		result["damage"] *= boss["damage"]
		for stat: String in ["speed", "pause", "reach"]:
			result[stat] = boss[stat]
	else:
		result = (THROWER if is_thrower(id, index) else HAND).duplicate()
	result["health"] *= strength(id, wins).x * RANKS[rank] * FarmRules.effect("guards")
	result["damage"] *= strength(id, wins).y * RANKS[rank] * FarmRules.effect("guards")
	return result


## How many times the first guard's health and damage they have.
static func strength(id: StringName, wins: int) -> Vector2:
	var grown := mini(wins, MOST_WINS)
	return Vector2(1.0 + HEALTH_STEP * grown, 1.0 + DAMAGE_STEP * grown) * float(ALL[id]["power"])


static func gold(id: StringName, wins: int, rank := 0) -> int:
	return roundi((ALL[id]["gold"] + ALL[id]["gold_step"] * mini(wins, MOST_WINS)) * Rewards.loot() * (1.0 + RANK_LOOT * rank))


@warning_ignore("integer_division")
static func brains(id: StringName, wins: int) -> int:
	return ALL[id]["brains"] + mini(wins, MOST_WINS) / 5


static func xp(id: StringName, wins: int, rank := 0) -> int:
	return roundi((ALL[id]["xp"] + 5 * mini(wins, MOST_WINS)) * (1.0 + RANK_LOOT * rank))


static func brains_text(id: StringName, wins: int) -> String:
	var count := brains(id, wins)
	return "a brain" if count == 1 else "%d brains" % count
