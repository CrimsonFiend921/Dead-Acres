class_name Barn
extends Node2D
## The barn the player places on the farm. It stores harvested crops until they are sold.
## The node's position is the center of its footprint.

const SPAN := Vector2i(2, 2)
const TEXTURE := preload("res://assets/sprites/buildings/barn.png")
const SPRITE_SCALE := 3.0
## Where the bottom of the sprite sits, below the center of the footprint.
const BASE := 128.0
## Crops each barn level can hold. Upgrades add further levels here.
const CAPACITY: Array[int] = [100]
## Takes out every crop of a kind.
const ALL := -1

var level := 0
var crops: Dictionary[StringName, int] = {}


static func sprite_rect() -> Rect2:
	var size := TEXTURE.get_size() * SPRITE_SCALE
	return Rect2(Vector2(-size.x / 2.0, BASE - size.y), size)


func capacity() -> int:
	return CAPACITY[level]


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


## What everything in the barn would sell for.
func worth() -> int:
	var total := 0
	for id in crops:
		total += crops[id] * Prices.CROPS[id]
	return total


## Takes out up to `amount` crops, or ALL of them. Returns how many came out.
func take(crop_id: StringName, amount: int) -> int:
	var held: int = crops.get(crop_id, 0)
	var taken := held if amount == ALL else mini(amount, held)
	crops[crop_id] = held - taken
	return taken


func _draw() -> void:
	draw_texture_rect(TEXTURE, sprite_rect(), false)
