class_name Plot
extends Node2D
## A plot the player placed on the farm: its state, its crop, and how it looks.
## The node's position is the center of its cell.

signal state_changed(plot: Plot)

enum State { EMPTY, PLOWED, PLANTED, GROWING, READY }

## Order of the sprites in a crop's stage list.
enum Stage { SEED_PACKET, SPROUT, MID, MATURE, HARVESTED }

const PRESSED_OFFSET := 8.0
const TILE_SCALE := 1.95 * Sprites.SHARP
const CROP_SCALE := 1.225
const PACKET_SCALE := 1.2
const EFFECT_SCALE := 2.6 * Sprites.SHARP
## Where the bottom of a crop sprite sits, below the tile center.
const CROP_BASE := 43.0

const SOIL := preload("res://assets/sprites/terrain/dirt_plot_empty.png")
## All plots draw the same few pictures, in layers, so that the phone draws a whole field
## at once: the soil under everything, then the outlines, then what stands on it.
const SOIL_LAYER := -2
const WORM := preload("res://assets/sprites/terrain/rich_plot_worm.png")
## Where its foot is in the picture of the soil, and its size there.
const WORM_PLACE := Vector2(172, 43)
const WORM_SCALE := 0.75
const EDGE_LAYER := -1
const EDGE := preload("res://assets/sprites/terrain/cell_edge.png")
const WIDE_EDGE := preload("res://assets/sprites/terrain/cell_edge_wide.png")
## Outlines plots with the bonus for matching neighbors.
const MATCH_COLOR := Color(1.0, 0.83, 0.25, 0.75)
## Outlines plots that wait for the farmer.
const LINE_COLOR := Color(1.0, 0.97, 0.88, 0.95)
## What Zomb-Gro leaves on top of any soil.
const GRAINS := preload("res://assets/sprites/terrain/dirt_plot_grains.png")
const DIRT_EFFECT := preload("res://assets/sprites/effects/dirt_particles.png")
## A new planting shows its seed packet this long before it sprouts.
const PACKET_SECONDS := 2.0
## How long a tap shows the time a crop still needs.
const PEEK_SECONDS := 5.0
## A finger this close to the ripe badge means the badge.
const BADGE_TOUCH := 34.0
## Crops lean this far to each side in the wind, at the top of a plant 100 high.
const SWAY := preload("res://assets/shaders/sway.gdshader")
const DUST_COLOR := Color("b98a5e")
const HARVEST_EFFECT := preload("res://assets/sprites/effects/harvest_sparkle.png")

## Where it is on the farm.
var cell := Vector2i.ZERO
var state := State.EMPTY
## One of the kinds in Soil. It stays when crops come and go.
var soil := Soil.PLAIN:
	set(value):
		soil = value
		_soil.queue_redraw()
var crop_id: StringName = &""

## When the crop was planted, in Unix time, and how long it takes to ripen.
var planted_at := 0.0
var grow_seconds := 60.0
## The same crop stood beside this one when either was planted. Remembered,
## because the neighbor may be harvested first.
var is_matched := false:
	set(value):
		is_matched = value
		_show_edge()

## How far a growing crop has come, from 0 to 1.
var growth := 0.0:
	set(value):
		var was_small := growth < 0.5
		growth = value
		if was_small != (growth < 0.5):
			_crop.queue_redraw()

## This crop had water already, from the player, a helper or the rain.
var is_watered := false:
	set(value):
		is_watered = value
		_soil.queue_redraw()
## A rare one, which shines once it is ripe and sells for much more.
var is_golden := false:
	set(value):
		is_golden = value
		_show_gold()
## The player gave this crop a bag of Zomb-Gro.
var is_fed := false:
	set(value):
		is_fed = value
		_soil.queue_redraw()

## Sprig fed this crop. The player's own Zomb-Gro still works on it.
var is_tended := false

## The farmer is on the way to this plot.
var is_lined_up := false:
	set(value):
		if is_lined_up != value:
			is_lined_up = value
			_show_edge()

var pressed := false:
	set(value):
		pressed = value
		_soil.queue_redraw()
		_show_edge()
		_crop.queue_redraw()

## Seconds the time stays in view.
var _peek := 0.0
var _stages: Array[Texture2D] = []
var _bounce: Tween
var _sign := PlotSign.new()
var _shine: GoldenShine
## The plant, apart from its soil so that only the plant sways.
var _crop := Node2D.new()
var _soil := Node2D.new()
var _edge: Node2D

## One for all plots, so a whole field moves with the same wind.
static var _wind: ShaderMaterial
static var _golden_wind: ShaderMaterial
## A lot happens at once before the player looks, so nothing pops up or wobbles.
static var is_calm := false
static var _puff_texture: GradientTexture2D


func _ready() -> void:
	if _wind == null:
		_wind = ShaderMaterial.new()
		_wind.shader = SWAY
		_wind.set_shader_parameter("root", CROP_BASE)
		_golden_wind = _wind.duplicate()
		_golden_wind.set_shader_parameter("is_golden", true)
	_soil.z_index = SOIL_LAYER
	_soil.draw.connect(_draw_soil)
	add_child(_soil)
	_crop.material = _wind
	_crop.draw.connect(_draw_crop)
	add_child(_crop)
	add_child(_sign)
	set_process(false)
	_show_gold()


## Lets the crop grow up to `now`. The farm calls this all the time.
func grow(now: float) -> void:
	if not is_growing():
		return
	var age := now - planted_at
	if age >= grow_seconds:
		set_state(State.READY)
		wobble()
	elif age >= PACKET_SECONDS:
		if state == State.PLANTED:
			set_state(State.GROWING)
		growth = age / grow_seconds


## The crop itself shows how far it is. The time only comes up on a tap, and only
## then there is something to do in every frame.
func _process(delta: float) -> void:
	_peek -= delta
	if not is_growing():
		set_process(false)
	elif _peek > 0.0:
		_sign.show_time(seconds_left(), (Time.get_unix_time_from_system() - planted_at) / grow_seconds)
	else:
		_sign.hide()
		set_process(false)


## Planted, but not ripe yet.
func is_growing() -> bool:
	return state == State.PLANTED or state == State.GROWING


func seconds_left() -> int:
	return maxi(1, ceili(planted_at + grow_seconds - Time.get_unix_time_from_system()))


static func soil_rect() -> Rect2:
	var size := SOIL.get_size() * TILE_SCALE
	return Rect2(-size / 2.0, size)


## Whether a spot, seen from the plot's center, is on its crop or ripe badge.
## Crops stand taller than their cell, and players tap the face.
func is_crop_at(point: Vector2) -> bool:
	if state == State.READY and point.distance_to(PlotSign.RIPE_CENTER) < BADGE_TOUCH:
		return true
	if crop_id.is_empty():
		return false
	var stage := Stage.MATURE if state == State.READY else Stage.MID
	var drawn := _size_of(stage)
	return Rect2(Vector2(-drawn.x / 2.0, CROP_BASE - drawn.y), drawn).has_point(point)


## Applies a tap and returns true if it changed the plot.
## Planted and growing plots only wobble: they have to ripen first.
func tap(seed_id: StringName) -> bool:
	match state:
		State.EMPTY:
			set_state(State.PLOWED)
			_pop(DIRT_EFFECT, EFFECT_SCALE, 0.0)
			_raise_dust()
		State.PLOWED:
			planted_at = Time.get_unix_time_from_system()
			growth = 0.0
			set_state(State.PLANTED, seed_id)
		State.READY:
			_pop(HARVEST_EFFECT, EFFECT_SCALE, 0.0)
			_pop(_stages[Stage.HARVESTED], CROP_SCALE * Sprites.crop_scale(crop_id), 130.0)
			set_state(State.EMPTY)
		_:
			peek()
			wobble()
			return false
	wobble()
	return true


## Skips a part of the time the crop takes. Works once for each crop.
func water(part: float, is_quiet := false) -> void:
	is_watered = true
	planted_at -= grow_seconds * part
	if is_quiet:
		return
	_pop(HARVEST_EFFECT, EFFECT_SCALE, 60.0)
	wobble()


## The same for a bag of Zomb-Gro.
func feed(part: float) -> void:
	is_fed = true
	planted_at -= grow_seconds * part
	wobble()


## The same when Sprig feeds it.
func tend(part: float) -> void:
	is_tended = true
	planted_at -= grow_seconds * part
	wobble()


## Shows the time the crop still needs for a while.
func peek() -> void:
	_peek = PEEK_SECONDS
	set_process(true)


func is_peeking() -> bool:
	return is_growing() and _peek > 0.0


## The top of the drawn crop, from the plot's center.
func crop_top() -> float:
	if crop_id.is_empty():
		return 0.0
	return CROP_BASE - _size_of(Stage.MID).y


## Where to tap the crop, for the hand that shows new players around.
func crop_middle() -> Vector2:
	return Vector2(0, CROP_BASE - _size_of(Stage.MATURE if state == State.READY else Stage.MID).y / 2.0)


## Tips a picture over the crop, and drops fall out of it.
func sprinkle(texture: Texture2D, drops: Color) -> void:
	var tool := Sprite2D.new()
	tool.texture = texture
	tool.scale = Vector2.ONE * 0.62
	tool.position = Vector2(66, crop_top() - 30.0)
	tool.z_index = 3
	add_child(tool)
	var tip := tool.create_tween()
	tip.tween_property(tool, "rotation", -0.5, 0.2).set_ease(Tween.EASE_OUT)
	tip.tween_interval(0.5)
	tip.tween_property(tool, "modulate:a", 0.0, 0.2)
	tip.tween_callback(tool.queue_free)
	for index in 12:
		var drop := Sprite2D.new()
		drop.texture = puff()
		drop.modulate = drops
		drop.scale = Vector2(0.12, 0.17)
		drop.position = Vector2(randf_range(-46.0, 14.0), crop_top() - 10.0)
		drop.z_index = 3
		drop.hide()
		add_child(drop)
		var fall := drop.create_tween()
		fall.tween_interval(0.12 + index * 0.045)
		fall.tween_callback(drop.show)
		fall.tween_property(drop, "position:y", randf_range(10.0, 40.0), 0.3).set_ease(Tween.EASE_IN)
		fall.tween_callback(drop.queue_free)


## Takes an unripe crop out again. The plot stays plowed for the next seed.
func dig_up() -> void:
	set_state(State.PLOWED)
	_pop(DIRT_EFFECT, EFFECT_SCALE, 0.0)
	_raise_dust()
	wobble()


func set_state(new_state: State, new_crop: StringName = crop_id) -> void:
	state = new_state
	_peek = 0.0 if not is_growing() else _peek
	crop_id = &"" if state in [State.EMPTY, State.PLOWED] else new_crop
	if crop_id.is_empty():
		is_matched = false
		is_watered = false
		is_fed = false
		is_tended = false
		is_golden = false
	_stages = Sprites.crop_stages(crop_id) if crop_id else ([] as Array[Texture2D])
	if state == State.READY:
		_sign.show_ripe()
	elif not is_growing():
		_sign.hide()
	_show_gold()
	_soil.queue_redraw()
	_crop.queue_redraw()
	state_changed.emit(self)


## Nobody can tell a golden crop before it is ripe.
func shines() -> bool:
	return is_golden and state == State.READY


func _show_gold() -> void:
	if _wind:
		_crop.material = _golden_wind if shines() else _wind
		if shines() and _shine == null:
			_shine = GoldenShine.new()
			add_child(_shine)
			move_child(_shine, 0)
		elif not shines() and _shine:
			_shine.queue_free()
			_shine = null


func wobble() -> void:
	if is_calm:
		return
	if _bounce:
		_bounce.kill()
	scale = Vector2(1.08, 0.88)
	_bounce = create_tween()
	_bounce.tween_property(self, "scale", Vector2.ONE, 0.45) \
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## Shows a sprite over the plot that rises, fades, and removes itself.
func _pop(sprite_texture: Texture2D, sprite_scale: float, rise: float) -> void:
	if is_calm:
		return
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


## A few puffs of dust that drift off and fade.
func _raise_dust() -> void:
	if is_calm:
		return
	var dust := Node2D.new()
	dust.z_index = 1
	add_child(dust)
	var drift := dust.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	for index in 7:
		var puff := Sprite2D.new()
		puff.texture = puff()
		puff.modulate = DUST_COLOR.lightened(randf_range(0.0, 0.3))
		var side := lerpf(-1.0, 1.0, index / 6.0)
		puff.position = Vector2(side * 60.0, randf_range(0.0, 26.0))
		puff.scale = Vector2.ONE * randf_range(0.25, 0.45)
		dust.add_child(puff)
		var seconds := randf_range(0.6, 0.95)
		drift.tween_property(puff, "position", puff.position + Vector2(side * 70.0, randf_range(-80.0, -30.0)), seconds)
		drift.tween_property(puff, "scale", puff.scale * 2.4, seconds)
		drift.tween_property(puff, "modulate:a", 0.0, seconds)
	drift.chain().tween_callback(dust.queue_free)


## A soft round spot.
static func puff() -> Texture2D:
	if _puff_texture == null:
		var fade := Gradient.new()
		fade.set_color(0, Color(1, 1, 1, 0.75))
		fade.set_color(1, Color(1, 1, 1, 0))
		_puff_texture = GradientTexture2D.new()
		_puff_texture.gradient = fade
		_puff_texture.fill = GradientTexture2D.FILL_RADIAL
		_puff_texture.fill_from = Vector2(0.5, 0.5)
		_puff_texture.fill_to = Vector2(0.5, 0.0)
	return _puff_texture


## Where everything is drawn while a finger is on the plot, and otherwise.
func _sunk() -> Vector2:
	return Vector2(0, PRESSED_OFFSET if pressed else 0.0)


func _draw_soil() -> void:
	var place := soil_rect()
	place.position += _sunk()
	_soil.draw_texture_rect(Soil.STONES if has_stones() else (Soil.DRY if state == State.EMPTY else Soil.WET if is_watered else Soil.PLOWED)[soil], place, false)
	if is_fed:
		_soil.draw_texture_rect(GRAINS, place, false)
	if has_worm():
		var worm := WORM.get_size() * WORM_SCALE
		_soil.draw_texture_rect(WORM, Rect2(place.position + (WORM_PLACE - Vector2(worm.x / 2.0, worm.y)) * TILE_SCALE, worm * TILE_SCALE), false)


## A worm lives in some of the rich plots, always the same ones.
func has_worm() -> bool:
	return soil == Soil.RICH and posmod(cell.x * 3 + cell.y * 5, 11) == 0


## Stones lie on some of the unplowed plots, always the same ones, so a field stays calm.
func has_stones() -> bool:
	return soil == Soil.PLAIN and state == State.EMPTY and posmod(cell.x * 3 + cell.y * 5, 7) == 0


## The outline is only there for the plots that need one.
func _show_edge() -> void:
	if _edge == null:
		if not is_matched and not is_lined_up:
			return
		_edge = Node2D.new()
		_edge.z_index = EDGE_LAYER
		_edge.draw.connect(func() -> void:
			_edge.draw_texture_rect(WIDE_EDGE if is_lined_up else EDGE, Rect2(_sunk() - FarmMap.TILE / 2.0, FarmMap.TILE),
				false, LINE_COLOR if is_lined_up else MATCH_COLOR))
		add_child(_edge)
	_edge.visible = is_matched or is_lined_up
	_edge.queue_redraw()


func _draw_crop() -> void:
	if pressed:
		_crop.draw_set_transform(_sunk())
	match state:
		State.PLANTED:
			_draw_stage(Stage.SEED_PACKET, PACKET_SCALE)
		State.GROWING:
			_draw_stage(Stage.SPROUT if growth < 0.5 else Stage.MID, CROP_SCALE)
		State.READY:
			_draw_stage(Stage.MATURE, CROP_SCALE)


## Tall plants are drawn smaller, so that they stay below the farmer's head.
func _size_of(stage: Stage, stage_scale := CROP_SCALE) -> Vector2:
	var drawn := _stages[stage].get_size() * stage_scale * Sprites.crop_scale(crop_id)
	return drawn * minf(1.0, Stature.CROP / drawn.y)


func _draw_stage(stage: Stage, stage_scale: float) -> void:
	var sprite := _stages[stage]
	var drawn := _size_of(stage, stage_scale)
	_crop.draw_texture_rect(sprite, Rect2(Vector2(-drawn.x / 2.0, CROP_BASE - drawn.y), drawn), false)
