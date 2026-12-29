class_name Perks
extends RefCounted
## What the levels after the last entry in Unlocks give. Each adds a small bonus for
## good, and every fifth one is a chest of gold and brains instead. All of
## it follows from the level, so there is nothing to save.

## The first level with one of these.
const FROM := 21
const GOLD := &"gold"
const ROOM := &"room"
const GROWTH := &"growth"
const STRENGTH := &"strength"
const CHEST := &"chest"
## They take turns, so that every fifth level is a chest: 21 is GOLD.
const TURNS: Array[StringName] = [GOLD, ROOM, GROWTH, STRENGTH, CHEST]
## What one of each adds: parts of a price, crops, parts of a time, and parts of a stat.
const STEPS: Dictionary[StringName, float] = {GOLD: 0.02, ROOM: 25.0, GROWTH: 0.01, STRENGTH: 0.01, CHEST: 1.0}
const TEXTS: Dictionary[StringName, String] = {
	GOLD: "2% more gold for harvests",
	ROOM: "Room for 25 more crops",
	GROWTH: "Crops grow 1% faster",
	STRENGTH: "Zombies 1% stronger",
	CHEST: "A chest, and more training for zombies",
}
const PICTURES: Dictionary[StringName, Texture2D] = {
	GOLD: preload("res://assets/sprites/ui/gold_coin.png"),
	ROOM: preload("res://assets/sprites/buildings/barn_monster.png"),
	GROWTH: preload("res://assets/sprites/menus/timer_clock.png"),
	STRENGTH: preload("res://assets/sprites/zombies/brutus_attack_1.png"),
	CHEST: preload("res://assets/sprites/menus/gift_daily_reward.png"),
}
## Gold for reaching a level, for each of its number, and for a chest.
const LEVEL_GOLD := 25
const CHEST_GOLD := 250


## Empty for the levels before.
static func at_level(level: int) -> StringName:
	return &"" if level < FROM else TURNS[(level - FROM) % TURNS.size()]


## Everything the levels so far add up to for one kind.
static func total(kind: StringName, level: int) -> float:
	var turn := TURNS.find(kind)
	var past := level - FROM - turn
	return 0.0 if past < 0 else (past / TURNS.size() + 1) * STEPS[kind]


## The gold that comes with a level.
static func gold(level: int) -> int:
	if level < FROM:
		return 0
	return level * (CHEST_GOLD if at_level(level) == CHEST else LEVEL_GOLD)
