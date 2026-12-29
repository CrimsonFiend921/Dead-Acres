class_name Perks
extends RefCounted
## What every second level from 22 on gives: a small bonus for good, and every tenth
## level is a chest of gold and brains instead. All of it follows from the level, so
## there is nothing to save but the level at which this changed, see Unlocks.early_level.

## The first level with one of these.
const FROM := 22
const STEP := 2
## Until version 0.56 every level had one.
const EARLY_FROM := 21
const GOLD := &"gold"
const ROOM := &"room"
const GROWTH := &"growth"
const STRENGTH := &"strength"
const CHEST := &"chest"
## They take turns, so that every fifth one is a chest: 22 is GOLD, and 30 a CHEST.
const TURNS: Array[StringName] = [GOLD, ROOM, GROWTH, STRENGTH, CHEST]
## What one of each adds: parts of a price, crops, parts of a time, and parts of a stat.
const STEPS: Dictionary[StringName, float] = {GOLD: 0.02, ROOM: 25.0, GROWTH: 0.01, STRENGTH: 0.01, CHEST: 2.0}
const TEXTS: Dictionary[StringName, String] = {
	GOLD: "2% more gold for harvests",
	ROOM: "Room for 25 more crops",
	GROWTH: "Crops grow 1% faster",
	STRENGTH: "Zombies 1% stronger",
	CHEST: "A chest, and two more trainings",
}
const PICTURES: Dictionary[StringName, Texture2D] = {
	GOLD: preload("res://assets/sprites/hud/reward_gold.png"),
	ROOM: preload("res://assets/sprites/hud/reward_room.png"),
	GROWTH: preload("res://assets/sprites/hud/reward_growth.png"),
	STRENGTH: preload("res://assets/sprites/hud/reward_strength.png"),
	CHEST: preload("res://assets/sprites/hud/reward_chest.png"),
}
## Gold for reaching a level, for each of its number, and for a chest.
const LEVEL_GOLD := 25
const CHEST_GOLD := 250


## Empty for the levels before.
static func at_level(level: int) -> StringName:
	return &"" if level < FROM or level % STEP != 0 else TURNS[(level - FROM) / STEP % TURNS.size()]


## Everything the levels so far add up to for one kind.
static func total(kind: StringName, level: int) -> float:
	var early := Unlocks.early_level
	var sum := _count(kind, level, FROM, STEP) * STEPS[kind]
	if early > 0:
		# A chest was for one training then, and there were twice as many.
		sum += _count(kind, early, EARLY_FROM, 1) * (1.0 if kind == CHEST else STEPS[kind]) - _count(kind, early, FROM, STEP) * STEPS[kind]
	return sum


## How many of one kind there are up to a level.
static func _count(kind: StringName, level: int, from: int, step: int) -> int:
	var past := level - from - TURNS.find(kind) * step
	return 0 if past < 0 else past / (TURNS.size() * step) + 1


## The gold that comes with a level.
static func gold(level: int) -> int:
	if at_level(level).is_empty():
		return 0
	return level * (CHEST_GOLD if at_level(level) == CHEST else LEVEL_GOLD)
