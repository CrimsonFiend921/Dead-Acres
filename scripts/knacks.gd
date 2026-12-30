class_name Knacks
extends RefCounted
## What the player improves for good in the Upgrade menu, step by step: how the farmer
## walks and works, and how much energy the zombies have. Every step costs gold.

const BOOTS := &"boots"
const GLOVES := &"gloves"
const RAKE := &"rake"
const TANK := &"tank"
const GRAVES := &"soft_graves"

## For each step: from which level of the player, what it costs, and what it makes of the
## number in the text. "first" is that number before any step.
const ALL: Dictionary[StringName, Dictionary] = {
	BOOTS: {"title": "Good boots", "text": "Your farmer walks %d%% faster.", "first": 0,
		"levels": [8, 18, 30, 44, 60], "prices": [500, 5000, 30000, 120000, 400000], "steps": [20, 40, 60, 80, 100]},
	GLOVES: {"title": "Good gloves", "text": "Your farmer works %d%% faster.", "first": 0,
		"levels": [12, 22, 36, 50, 66], "prices": [800, 8000, 40000, 150000, 500000], "steps": [20, 40, 60, 80, 100]},
	RAKE: {"title": "Wide rake", "text": "Your farmer tends %d plots at once, if they are close together.", "first": 1,
		"levels": [26, 40, 56, 72], "prices": [20000, 100000, 400000, 1200000], "steps": [2, 3, 4, 6]},
	TANK: {"title": "Energy tank", "text": "Your zombies have up to %d energy.", "first": 100,
		"levels": [10, 20, 34, 48, 64], "prices": [1000, 8000, 40000, 150000, 500000], "steps": [120, 140, 160, 180, 200]},
	GRAVES: {"title": "Soft graves", "text": "Energy comes back %d%% faster.", "first": 0,
		"levels": [16, 28, 42, 54, 70], "prices": [1500, 12000, 60000, 200000, 600000], "steps": [15, 30, 45, 60, 75]},
}
const FARMER: Array[StringName] = [BOOTS, GLOVES, RAKE]
const ZOMBIES: Array[StringName] = [TANK, GRAVES]
const PICTURES: Dictionary[StringName, Texture2D] = {
	BOOTS: preload("res://assets/sprites/hud/upgrade_boots.png"),
	GLOVES: preload("res://assets/sprites/hud/upgrade_gloves.png"),
	RAKE: preload("res://assets/sprites/hud/upgrade_rake.png"),
	TANK: preload("res://assets/sprites/hud/upgrade_tank.png"),
	GRAVES: preload("res://assets/sprites/hud/upgrade_graves.png"),
}

var _steps: Dictionary[StringName, int] = {}


func step(id: StringName) -> int:
	return _steps.get(id, 0)


static func most(id: StringName) -> int:
	return ALL[id]["prices"].size()


func is_done(id: StringName) -> bool:
	return step(id) == most(id)


## What the next step costs, and the level it opens at.
func price(id: StringName) -> int:
	return ALL[id]["prices"][step(id)]


func level(id: StringName) -> int:
	return ALL[id]["levels"][step(id)]


## The number in the text, now or after the next step.
func value(id: StringName, is_next := false) -> int:
	var at := step(id) + int(is_next)
	return ALL[id]["first"] if at == 0 else ALL[id]["steps"][at - 1]


func text(id: StringName, is_next := false) -> String:
	return ALL[id]["text"] % value(id, is_next)


## How many times as fast as without any step.
func speed(id: StringName) -> float:
	return 1.0 + value(id) / 100.0


func improve(id: StringName) -> void:
	_steps[id] = mini(step(id) + 1, most(id))


func to_save() -> Dictionary:
	return {"knacks": _steps}


func restore(data: Dictionary) -> void:
	var saved: Dictionary = data.get("knacks", {})
	for id: String in saved:
		if ALL.has(StringName(id)):
			_steps[StringName(id)] = clampi(int(saved[id]), 0, most(StringName(id)))
