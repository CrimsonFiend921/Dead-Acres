class_name Energy
extends RefCounted
## The zombies' stamina. Invasions use it up, and it refills over time, also
## while the game is closed. Farming never costs energy.

signal changed

const FULL := 100
## What one zombie needs for an invasion.
const PER_ZOMBIE := 5
## One point comes back after this long. An empty bar takes two and a half hours.
const REFILL_SECONDS := 90.0

## The most there can be, and how fast it comes back, see Knacks.
var full := FULL:
	set(value):
		full = value
		changed.emit()
var speed := 1.0

var amount := FULL:
	set(value):
		amount = clampi(value, 0, full)
		changed.emit()

## When the last point came back, in Unix time.
var _refilled_at := Time.get_unix_time_from_system()


func point_seconds() -> float:
	return REFILL_SECONDS / speed


## Adds what came back since the last time.
func refill() -> void:
	var now := Time.get_unix_time_from_system()
	var points := floori((now - _refilled_at) / point_seconds())
	# The clock can have been set back.
	if amount == full or points < 0:
		_refilled_at = now
	elif points > 0:
		_refilled_at += points * point_seconds()
		amount += points


func spend(points: int) -> bool:
	refill()
	if amount < points:
		return false
	amount -= points
	return true


## How long until there is this much energy.
func seconds_until(points: int) -> int:
	var next := point_seconds() - (Time.get_unix_time_from_system() - _refilled_at)
	return maxi(0, ceili(next + (points - amount - 1) * point_seconds()))


func to_save() -> Dictionary:
	return {"energy": amount, "energy_at": _refilled_at}


## Saves from before there was energy start with all of it.
func restore(data: Dictionary) -> void:
	amount = int(data.get("energy", FULL))
	_refilled_at = data.get("energy_at", Time.get_unix_time_from_system())
	refill()
