class_name Pets
extends RefCounted
## The dog and the cat: what they do in a battle, how well they are trained, and how
## they look. One of them goes along, or both with the double collar. The shop on the
## farm sells a house for each of them, and they move in when it is placed. Training makes the
## house prettier too. How they look changes nothing else, except for Jay, who sometimes
## finds a brain.

signal changed

const DOG := &"dog"
const CAT := &"cat"
const KINDS: Array[StringName] = [DOG, CAT]
## Who moves into which house.
const HOUSES: Dictionary[StringName, StringName] = {&"dog_house": DOG, &"cat_house": CAT}
## Training levels at which the house of the animal gets a better look by itself.
const HOUSE_LEVELS: Array[int] = [5, 10]
const COLLAR := &"double_collar"
const COLLAR_TITLE := "Double collar"
const COLLAR_TEXT := "Take your dog and your cat along to the same invasion."
const COLLAR_PICTURE := preload("res://assets/sprites/pets/collar.png")
const COLLAR_BRAINS := 100
## What Google Play will ask for. Nothing can be paid that way yet.
const COLLAR_DOLLARS := "$0.99"
## The first look of each kind comes with the animal. The others cost gold, or brains
## for the special ones, and never real money. A look without pictures isn't shown.
## "luck" is the chance to find a brain after a won battle.
const LOOKS: Dictionary[StringName, Dictionary] = {
	&"dog": {"kind": DOG, "title": "Farm dog"},
	&"hound": {"kind": DOG, "title": "Hound", "gold": 600},
	&"bulldog": {"kind": DOG, "title": "Bulldog", "gold": 900},
	&"corgi": {"kind": DOG, "title": "Corgi", "gold": 1500},
	&"shepherd": {"kind": DOG, "title": "German shepherd", "gold": 1200},
	&"husky": {"kind": DOG, "title": "Husky", "gold": 1500},
	&"dalmatian": {"kind": DOG, "title": "Dalmatian", "gold": 1200},
	&"zombie_dog": {"kind": DOG, "title": "Zombie dog", "brains": 15},
	&"ghost_dog": {"kind": DOG, "title": "Ghost dog", "brains": 20},
	&"golden_dog": {"kind": DOG, "title": "Golden Dog", "brains": 50},
	&"jay": {"kind": DOG, "title": "Jay", "brains": 500, "luck": 0.1},  # Or with a promo code.
	&"tabby": {"kind": CAT, "title": "Orange tabby"},
	&"black_cat": {"kind": CAT, "title": "Black cat", "gold": 600},
	&"gray_cat": {"kind": CAT, "title": "Gray cat", "gold": 900},
	&"calico": {"kind": CAT, "title": "Calico", "gold": 1500},
	&"siamese": {"kind": CAT, "title": "Siamese", "gold": 1200},
	&"zombie_cat": {"kind": CAT, "title": "Zombie cat", "brains": 15},
	&"ghost_cat": {"kind": CAT, "title": "Ghost cat", "brains": 20},
	&"golden_cat": {"kind": CAT, "title": "Golden Cat", "brains": 50},
}
const TOP_LEVEL := 10
## Gold for the second level. Every one after it costs this many times more.
const TRAINING_GOLD := 400
const TRAINING_GROWTH := 2.0
## The dog: extra health for every zombie, at level 1 and for each one after it.
const HEALTH := Vector2(0.05, 0.01)
## The cat: how much weaker the guards hit whom it hissed at.
const WEAKER := Vector2(0.1, 0.015)
## Their bites and scratches, compared with a hit by a zombie of the line.
const HARM: Dictionary[StringName, Vector2] = {DOG: Vector2(0.18, 0.01), CAT: Vector2(0.1, 0.005)}
## What an animal does and which picture shows it, best first. Until all are drawn
## another one stands in.
const POSES: Dictionary[StringName, Array] = {
	&"sit": [&"sit", &"bark"], &"nap": [&"nap", &"sit", &"bark"], &"bite": [&"bite", &"bark"], &"bark": [&"bark"], &"run": [&"run"],
}

## For the tests: as if everything were drawn. The dog stands in for the rest.
static var all_drawn := false

var levels: Dictionary[StringName, int] = {DOG: 1, CAT: 1}
## The look each of them wears now.
var looks: Dictionary[StringName, StringName] = {DOG: &"dog", CAT: &"tabby"}
var owned: Array[StringName] = []
var has_collar := false
## Who goes along, if the player has them.
var going: Array[StringName] = []


static func is_drawn(look: StringName) -> bool:
	return all_drawn or _has_pictures(look)


static func _has_pictures(look: StringName) -> bool:
	return Sprites.manifest()["animations"].has("%s_run" % look)


## Whether there are any pictures of this animal, so that it can be sold.
static func is_ready(kind: StringName) -> bool:
	return is_drawn(first_look(kind))


static func ready_kinds() -> Array[StringName]:
	return KINDS.filter(is_ready)


static func house_of(kind: StringName) -> StringName:
	return HOUSES.find_key(kind)


## Which look the house of this animal has now: 0 for the first. A look counts once it is drawn.
func house_look(kind: StringName) -> int:
	var look := HOUSE_LEVELS.filter(func(from: int) -> bool: return from <= levels[kind]).size()
	while look > 0 and not _has_house_look(kind, look):
		look -= 1
	return look


## The training level that brings the next look of its house, or 0.
func next_house_level(kind: StringName) -> int:
	for index in HOUSE_LEVELS.size():
		if HOUSE_LEVELS[index] > levels[kind] and _has_house_look(kind, index + 1):
			return HOUSE_LEVELS[index]
	return 0


static func _has_house_look(kind: StringName, look: int) -> bool:
	return ResourceLoader.exists("res://assets/sprites/buildings/%s_%d.png" % [house_of(kind), look + 1])


static func first_look(kind: StringName) -> StringName:
	return LOOKS.keys().filter(func(id: StringName) -> bool: return LOOKS[id]["kind"] == kind)[0]


static func drawn_looks() -> Array[StringName]:
	var drawn: Array[StringName] = []
	drawn.assign(LOOKS.keys().filter(is_drawn))
	return drawn


## The name of its pictures, for Sprites and Stature.
static func character(look: StringName) -> String:
	return String(look) if _has_pictures(look) else String(DOG)


static func pose(look: StringName, wanted: StringName) -> StringName:
	var frames := Sprites.character(character(look))
	for name: StringName in POSES[wanted]:
		if frames.has_animation(name):
			return name
	return &"run"


static func portrait(look: StringName) -> Texture2D:
	return Sprites.texture(Sprites.manifest()["animations"]["%s_%s" % [character(look), pose(look, &"sit")]]["frames"][0])


static func at_level(range: Vector2, level: int) -> float:
	return range.x + range.y * (level - 1)


func owns(look: StringName) -> bool:
	return look in owned or look == first_look(LOOKS[look]["kind"])


## A look for good, without wearing it yet.
func give(look: StringName) -> void:
	if not owns(look):
		owned.append(look)
		changed.emit()


func wear(look: StringName) -> void:
	if not owns(look):
		owned.append(look)
	looks[LOOKS[look]["kind"]] = look
	changed.emit()


## What the next level costs, or 0 at the last one.
func training_price(kind: StringName) -> int:
	return 0 if levels[kind] >= TOP_LEVEL else roundi(TRAINING_GOLD * TRAINING_GROWTH ** (levels[kind] - 1))


func train(kind: StringName) -> void:
	levels[kind] = mini(levels[kind] + 1, TOP_LEVEL)
	changed.emit()


func give_collar() -> void:
	has_collar = true
	changed.emit()


## How many may go along.
func room() -> int:
	return 2 if has_collar else 1


## Goes along from now on, or stays home. Without the collar it takes the place of the other.
func switch(kind: StringName) -> void:
	if kind in going:
		going.erase(kind)
	else:
		join(kind)
	changed.emit()


func join(kind: StringName) -> void:
	if kind not in going:
		going.append(kind)
	while going.size() > room():
		going.pop_front()
	changed.emit()


## What it does in a battle at this level.
static func effect_text(kind: StringName, level: int) -> String:
	if kind == DOG:
		return "Bites guards. All zombies have %d%% more health." % roundi(at_level(HEALTH, level) * 100.0)
	return "Hisses at guards. They hit %d%% weaker for a while." % roundi(at_level(WEAKER, level) * 100.0)


## What the luck of a look does, or nothing for a look without any.
static func luck_text(look: StringName) -> String:
	if not LOOKS[look].has("luck"):
		return ""
	return "Has a %d%% chance to find a brain after every battle you win together." % roundi(LOOKS[look]["luck"] * 100.0)


## Those who go, for a battle: the kind, look and level of each.
func team(inventory: Inventory) -> Array[Dictionary]:
	var all: Array[Dictionary] = []
	for kind in going:
		if inventory.amount(kind) > 0:
			all.append({"kind": kind, "look": looks[kind], "level": levels[kind]})
	return all


func to_save() -> Dictionary:
	return {"pets": {"levels": levels, "looks": looks, "owned": owned, "collar": has_collar, "going": going}}


## Whoever had a dog before pets could fight takes it along.
func restore(data: Dictionary) -> void:
	var saved: Dictionary = data.get("pets", {"going": ["dog"]})
	has_collar = saved.get("collar", false)
	owned.clear()
	for id: String in saved.get("owned", []):
		if LOOKS.has(StringName(id)):
			owned.append(StringName(id))
	going.clear()
	for id: String in saved.get("going", []):
		if StringName(id) in KINDS and going.size() < room():
			going.append(StringName(id))
	for kind in KINDS:
		levels[kind] = clampi(int(saved.get("levels", {}).get(String(kind), 1)), 1, TOP_LEVEL)
		var look := StringName(saved.get("looks", {}).get(String(kind), first_look(kind)))
		looks[kind] = look if LOOKS.has(look) and LOOKS[look]["kind"] == kind and owns(look) else first_look(kind)
