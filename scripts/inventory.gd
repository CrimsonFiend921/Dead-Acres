class_name Inventory
extends RefCounted
## What the player owns but hasn't put on the farm: gold, brains, seeds, and things from
## the Store that wait to be placed.

signal changed

## What the counter shows for unlimited gold.
const UNLIMITED := 9999999

var gold := Prices.STARTING_GOLD
## The rare second currency. It hurries zombies along.
var brains := 0
## From a test code: buying things costs nothing.
var has_unlimited_gold := false

var _amounts: Dictionary[StringName, int] = {}


func amount(id: StringName) -> int:
	return _amounts.get(id, 0)


## Free seeds never run out.
func has_seed(crop_id: StringName) -> bool:
	return crop_id == Prices.FREE_SEED or amount(crop_id) > 0


func can_buy(id: StringName, packs := 1) -> bool:
	return gold >= Prices.in_store(id) * packs


## Buys packs or things. Returns false if there isn't enough gold.
func buy(id: StringName, packs := 1) -> bool:
	if not spend(Prices.in_store(id) * packs):
		return false
	add(id, Prices.pack_size(id) * packs)
	return true


func spend(price: int) -> bool:
	if has_unlimited_gold:
		return true
	if gold < price:
		return false
	gold -= price
	changed.emit()
	return true


func earn(earned: int) -> void:
	if not has_unlimited_gold:
		gold += earned
	changed.emit()


func make_gold_unlimited() -> void:
	has_unlimited_gold = true
	gold = UNLIMITED
	changed.emit()


func add_brains(count: int) -> void:
	brains += count
	changed.emit()


func spend_brains(count: int) -> bool:
	if brains < count:
		return false
	brains -= count
	changed.emit()
	return true


func add(id: StringName, count := 1) -> void:
	_amounts[id] = amount(id) + count
	changed.emit()


func use(id: StringName) -> void:
	if amount(id) > 0:
		_amounts[id] -= 1
		changed.emit()


func use_seed(crop_id: StringName) -> void:
	if crop_id != Prices.FREE_SEED:
		use(crop_id)


func to_save() -> Dictionary:
	return {"gold": gold, "brains": brains, "owned": _amounts, "unlimited_gold": has_unlimited_gold}


## Saves from before there was gold keep the starting amount.
func restore(data: Dictionary) -> void:
	gold = maxi(0, int(data.get("gold", Prices.STARTING_GOLD)))
	brains = maxi(0, int(data.get("brains", 0)))
	has_unlimited_gold = data.get("unlimited_gold", false)
	var owned: Dictionary = data.get("owned", {})
	for id: String in owned:
		if Prices.SEED_PACKS.has(id) or Prices.RARE.has(id) or Prices.STRUCTURES.has(id) or Prices.PETS.has(id) or Prices.SUPPLIES.has(id) or StringName(id) in Trophies.METALS:
			_amounts[StringName(id)] = maxi(0, int(owned[id]))
	changed.emit()
