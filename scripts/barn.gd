class_name Barn
extends Node2D
## The barn the player places on the farm. It stores harvested crops until they are sold.
## The node's position is the center of its footprint.

const SPAN := Vector2i(2, 2)
## How wide every barn is drawn, whatever the size of its picture.
const WIDTH := 1191.0 * Sprites.SHARP
## Where the bottom of the sprite sits, below the center of the footprint.
const BASE := 130.0
## `capacity` is how many crops the barn holds and `army` how many zombies live
## on the farm. `price` is what it costs to upgrade to this level.
const LEVELS: Array[Dictionary] = [
	{"title": "Beginner barn", "capacity": 100, "army": 8, "price": 0,
		"art": preload("res://assets/sprites/buildings/barn.png")},
	{"title": "Big barn", "capacity": 200, "army": 12, "price": 400,
		"art": preload("res://assets/sprites/buildings/barn_big.png")},
	{"title": "Grand barn", "capacity": 400, "army": 16, "price": 1500,
		"art": preload("res://assets/sprites/buildings/barn_grand.png")},
	{"title": "Monster barn", "capacity": 800, "army": 20, "price": 10000,
		"art": preload("res://assets/sprites/buildings/barn_monster.png")},
]
## Each silo on the farm adds room for this many crops.
const SILO_CAPACITY := 50
## Takes out every crop of a kind.
const ALL := -1

var level := 0:
	set(value):
		level = value
		queue_redraw()
var flipped := false:
	set(value):
		flipped = value
		queue_redraw()
var silos := 0
## From the player's level, see Perks.
var extra_room := 0
## From the size of the farm, see Land.
var land_room := 0
var crops: Dictionary[StringName, int] = {}

var _light: LampGlow


static func texture(at_level := 0) -> Texture2D:
	return LEVELS[at_level]["art"]


## Every barn is equally wide. A negative width mirrors the sprite in place.
static func sprite_rect(at_level := 0, is_flipped := false) -> Rect2:
	var art := texture(at_level).get_size()
	var size := art * (WIDTH / art.x)
	return Rect2(Vector2(-size.x / 2.0, BASE - size.y), size * Vector2(-1 if is_flipped else 1, 1))


func title() -> String:
	return LEVELS[level]["title"]


func can_upgrade() -> bool:
	return level < LEVELS.size() - 1


func capacity() -> int:
	return LEVELS[level]["capacity"] + silos * SILO_CAPACITY + extra_room + land_room


func stored() -> int:
	var total := 0
	for amount: int in crops.values():
		total += amount
	return total


## Adds one crop and returns true, or returns false if the barn is full.
func store(crop_id: StringName) -> bool:
	if stored() >= capacity():
		return false
	crops[crop_id] = crops.get(crop_id, 0) + 1
	return true


## What everything in the barn would sell for, except the crops to keep.
func worth(kept: Dictionary[StringName, int] = {}) -> int:
	var total := 0
	for id in crops:
		total += maxi(0, crops[id] - kept.get(id, 0)) * Prices.of_crop(id)
	return total


## Takes out up to `amount` crops, or ALL of them. Returns how many came out.
func take(crop_id: StringName, amount: int) -> int:
	var held: int = crops.get(crop_id, 0)
	var taken := held if amount == ALL else mini(amount, held)
	crops[crop_id] = held - taken
	return taken


func _draw() -> void:
	var rect := sprite_rect(level, flipped)
	draw_texture_rect(texture(level), rect, false)
	SnowCover.lay(self, texture(level), rect)
	if _light:
		_light.put([[texture(level), rect]])


## Lights its lamps, from 0 by day to 1 at night.
func glow(darkness: float) -> void:
	_light = LampGlow.of(self, _light, darkness)
