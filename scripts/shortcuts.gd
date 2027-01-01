class_name Shortcuts
extends RefCounted
## Buttons on the farm for the jobs that take three taps in Tools. Each is bought once,
## for a lot of brains, and stays for good, also on a new farm. The cards in Tools stay
## free. Google Play will sell them for real money too once payments are connected.

signal changed

const HARVEST := ToolPicker.HARVEST_ALL
const PLANT := ToolPicker.PLANT_ALL
const WATER := CropCare.WATER_ALL
const BUNDLE := &"all_shortcuts"
## `dollars` is what Google Play will ask for. Nothing can be paid that way yet.
const ALL: Dictionary[StringName, Dictionary] = {
	HARVEST: {"title": "Harvest all", "text": "Harvest everything with one tap on your farm.", "dollars": "$1.99"},
	PLANT: {"title": "Plant all", "text": "Plant everything with one tap on your farm.", "dollars": "$1.99"},
	WATER: {"title": "Water all", "text": "Water everything with one tap on your farm.", "dollars": "$1.99"},
	BUNDLE: {"title": "Harvest, plant & water bundle", "text": "One button that harvests, plants and waters everything. You save 20%.", "dollars": "$4.79"},
}
const JOBS: Array[StringName] = [HARVEST, PLANT, WATER]
const BRAINS := 500
## What the ones that are missing cost together, compared with one at a time.
const BUNDLE_PART := 0.8

var owned: Array[StringName] = []


static func picture(id: StringName) -> Texture2D:
	match id:
		HARVEST:
			return ToolPicker.HARVEST_PICTURE
		PLANT:
			return ToolPicker.PLANT_PICTURE
		WATER:
			return CropCare.CAN
	return preload("res://assets/sprites/hud/upgrade_gloves.png")


## Every button opens with its card in Tools, and the bundle with the last of them.
static func level_of(id: StringName) -> int:
	return JOBS.map(Unlocks.level_of).max() if id == BUNDLE else Unlocks.level_of(id)


func missing() -> int:
	return JOBS.size() - owned.size()


func has(id: StringName) -> bool:
	return missing() == 0 if id == BUNDLE else id in owned


func price(id: StringName) -> int:
	return roundi(BRAINS * missing() * BUNDLE_PART) if id == BUNDLE else BRAINS


## A bundle of one is no bundle.
func is_for_sale(id: StringName, level: int) -> bool:
	return not has(id) and level_of(id) <= level and (id != BUNDLE or missing() > 1)


func give(id: StringName) -> void:
	for job: StringName in JOBS if id == BUNDLE else [id]:
		if job in JOBS and job not in owned:
			owned.append(job)
	changed.emit()


func to_save() -> Dictionary:
	return {"shortcuts": owned}


func restore(data: Dictionary) -> void:
	owned.clear()
	for id: String in data.get("shortcuts", []):
		if StringName(id) in JOBS and StringName(id) not in owned:
			owned.append(StringName(id))
	changed.emit()
