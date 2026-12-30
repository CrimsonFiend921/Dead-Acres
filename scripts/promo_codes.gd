class_name PromoCodes
extends RefCounted
## The codes players can type in Settings. Each one works once per farm.
## This repository is public, so anyone can read the codes in here.

## What each code gives, in capitals: "gold" and "brains" are amounts, and "look" is
## one of Pets.LOOKS. For example
## "HARVESTMOON": {"gold": 500, "brains": 2}
const CODES: Dictionary[String, Dictionary] = {
	"KAMANO": {"look": &"jay"},
}
## Codes for trying the game out. They can also give "unlimited_gold" and
## "max_level". The file isn't in the repository: only the builds of pull requests
## get it, see .github/workflows/android.yml.
const TEST_FILE := "res://test_codes.json"

static var test_codes := _read_test_codes()

var used: Array[String] = []


## What was typed, the way codes are written.
static func clean(typed: String) -> String:
	return typed.replace(" ", "").to_upper()


## Empty if there is no such code.
static func reward(code: String) -> Dictionary:
	return CODES.get(code, test_codes.get(code, {}))


func to_save() -> Dictionary:
	return {"promo_codes": used}


func restore(data: Dictionary) -> void:
	used.assign(data.get("promo_codes", []))


static func _read_test_codes() -> Dictionary:
	return (load(TEST_FILE) as JSON).data if ResourceLoader.exists(TEST_FILE) else {}
