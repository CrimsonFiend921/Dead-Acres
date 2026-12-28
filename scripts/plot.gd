class_name Plot
extends Node2D
## One isometric farm plot: its state, its crop, and how it looks.
## The node's position is the center of the plot's top face.

signal state_changed(plot: Plot)

enum State { EMPTY, PLOWED, PLANTED, GROWING, READY }

## Order of the sprites in a crop's stage list.
enum Stage { SEED_PACKET, SPROUT, MID, MATURE, HARVESTED }

const TILE := Vector2(284, 150)
const PRESSED_OFFSET := 8.0
const TILE_SCALE := 1.95
const CROP_SCALE := 1.55
const PACKET_SCALE := 1.2
const EFFECT_SCALE := 2.6
## Where the bottom of a crop sprite sits, below the tile center.
const CROP_BASE := 48.0

const GRASS := preload("res://assets/sprites/terrain/grass_tile.png")
const SOIL := preload("res://assets/sprites/terrain/dirt_plot_empty.png")
const HARVEST_EFFECT := preload("res://assets/sprites/effects/harvest_sparkle.png")

var state := State.EMPTY
var crop_id: StringName = &""

## How far a growing crop has come, from 0 to 1.
var growth := 0.0:
	set(value):
		growth = value
		queue_redraw()

var pressed := false:
	set(value):
		pressed = value
		queue_redraw()

var _stages: Array[Texture2D] = []
var _bounce: Tween


## Applies a tap and returns true if it changed the plot.
## Planted and growing plots only wobble: they have to ripen first.
func tap(seed_id: StringName) -> bool:
	match state:
		State.EMPTY:
			set_state(State.PLOWED)
		State.PLOWED:
			set_state(State.PLANTED, seed_id)
		State.READY:
			_pop(HARVEST_EFFECT, EFFECT_SCALE, 0.0)
			_pop(_stages[Stage.HARVESTED], CROP_SCALE, 130.0)
			set_state(State.EMPTY)
		_:
			_wobble()
			return false
	_wobble()
	return true


func set_state(new_state: State, new_crop: StringName = crop_id) -> void:
	state = new_state
	crop_id = &"" if state in [State.EMPTY, State.PLOWED] else new_crop
	_stages = Sprites.crop_stages(crop_id) if crop_id else ([] as Array[Texture2D])
	queue_redraw()
	state_changed.emit(self)


## True if a point, in the parent's coordinates, is on this plot's diamond.
func contains(point: Vector2) -> bool:
	var from_center := (point - position).abs() / (TILE / 2.0)
	return from_center.x + from_center.y <= 1.0


func _wobble() -> void:
	if _bounce:
		_bounce.kill()
	scale = Vector2(1.08, 0.88)
	_bounce = create_tween()
	_bounce.tween_property(self, "scale", Vector2.ONE, 0.45) \
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## Shows a sprite over the plot that rises, fades, and removes itself.
func _pop(sprite_texture: Texture2D, sprite_scale: float, rise: float) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = sprite_texture
	sprite.scale = Vector2.ONE * sprite_scale
	sprite.position.y = -40.0
	sprite.z_index = 1  # Above the plots in front of this one.
	add_child(sprite)
	var tween := sprite.create_tween().set_parallel()
	tween.tween_property(sprite, "position:y", sprite.position.y - rise, 0.7) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.3).set_delay(0.4)
	tween.chain().tween_callback(sprite.queue_free)


func _draw() -> void:
	if pressed:
		draw_set_transform(Vector2(0, PRESSED_OFFSET))
	var tile := GRASS if state == State.EMPTY else SOIL
	var tile_size := tile.get_size() * TILE_SCALE
	draw_texture_rect(tile, Rect2(-tile_size / 2.0, tile_size), false)
	match state:
		State.PLANTED:
			_draw_stage(Stage.SEED_PACKET, PACKET_SCALE)
		State.GROWING:
			_draw_stage(Stage.SPROUT if growth < 0.5 else Stage.MID, CROP_SCALE)
		State.READY:
			_draw_stage(Stage.MATURE, CROP_SCALE)


func _draw_stage(stage: Stage, stage_scale: float) -> void:
	var sprite := _stages[stage]
	var drawn := sprite.get_size() * stage_scale
	draw_texture_rect(sprite, Rect2(Vector2(-drawn.x / 2.0, CROP_BASE - drawn.y), drawn), false)
