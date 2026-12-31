class_name PetFighter
extends Node2D
## The dog or the cat in an invasion. Nobody hits it: it plays along for a while, and
## then takes a nap right there. The invasion tells it when to act.

signal bit(target: Fighter)
## The dog barks when it arrives, and the cat hisses again and again.
signal called

const SPEED := 270.0
const REACH := 0.9 * Fighter.TILE
const BITE_PAUSE := 1.3
const HISS_EVERY := 6.0
const HISS_REACH := 2.4 * Fighter.TILE
const WEAK_SECONDS := 5.0
const AWAKE_SECONDS := 16.0
const NAP_SECONDS := 6.0
## Where it comes to a stop when it arrives.
const ARRIVES_AT := 190.0

var kind := Pets.DOG
var level := 1
var look := &"dog"
var is_over := false

var _sprite := AnimatedSprite2D.new()
var _snore := HudStyle.label("Zzz", 44)
## Its name, so that nobody misses it between the zombies.
var _name := HudStyle.label("", 34)
var _size := 1.0
var _awake := AWAKE_SECONDS
var _nap := 0.0
var _bite_in := 0.0
var _call_in := 0.0


func _init(about: Dictionary) -> void:
	kind = about["kind"]
	look = about["look"]
	level = about["level"]
	var drawn := Pets.character(look)
	_size = Stature.in_battle(drawn)
	_sprite.sprite_frames = Sprites.character(drawn)
	_sprite.centered = false
	_sprite.offset = -Sprites.FEET
	_sprite.scale = Vector2.ONE * _size
	add_child(_sprite)
	_name.text = Pets.LOOKS[look]["title"]
	HudStyle.outline(_name, 12)
	_name.size = Vector2(300, 44)
	_name.position = Vector2(-150, 6)
	_name.z_index = 1
	add_child(_name)
	HudStyle.outline(_snore, 12)
	_snore.position = Vector2(20, -170)
	_snore.hide()
	add_child(_snore)


func is_napping() -> bool:
	return _nap > 0.0


## What a bite does, for a line whose usual hit does `usual`.
func harm(usual: float) -> float:
	return usual * Pets.at_level(Pets.HARM[kind], level)


func act(delta: float, guards: Array[Fighter]) -> void:
	if position.x < ARRIVES_AT and _awake == AWAKE_SECONDS:
		_play(&"run")
		position.x = minf(ARRIVES_AT, position.x + SPEED * delta * 1.6)
		if position.x >= ARRIVES_AT:
			_awake -= delta
			if kind == Pets.DOG:
				_call()
		return
	if is_napping():
		_nap -= delta
		_snore.position.y = -170.0 + sin(_nap * 3.0) * 8.0
		if not is_napping():
			_snore.hide()
			_awake = AWAKE_SECONDS - delta
		return
	_bite_in -= delta
	_call_in -= delta
	var target := _nearest(guards)
	if target == null:
		if _sprite.animation == &"run" or not _sprite.is_playing():
			_play(&"sit")
		return
	_awake -= delta
	if _awake <= 0.0:
		_nap = NAP_SECONDS
		_play(&"nap")
		_snore.show()
		return
	var way := target.position - position
	_sprite.scale.x = -_size if way.x < 0.0 else _size
	if way.length() > REACH:
		_play(&"run")
		position += way.normalized() * minf(SPEED * delta, way.length())
	elif kind == Pets.CAT and _call_in <= 0.0:
		_call_in = HISS_EVERY
		_bite_in = BITE_PAUSE
		_call()
	elif _bite_in <= 0.0:
		_bite_in = BITE_PAUSE
		_sprite.play(Pets.pose(look, &"bite"))
		_hop(20.0)
		bit.emit(target)
	elif _sprite.animation == &"run":
		_play(&"sit")


func celebrate() -> void:
	_nap = 0.0
	_snore.hide()
	_play(&"bark")
	for index in 3:
		_hop(34.0, index * 0.4)


func _call() -> void:
	_sprite.play(Pets.pose(look, &"bark"))
	_hop(34.0)
	called.emit()


func _hop(high: float, later := 0.0) -> void:
	var hop := create_tween()
	hop.tween_interval(later)
	hop.tween_property(_sprite, "position:y", -high, 0.1)
	hop.tween_property(_sprite, "position:y", 0.0, 0.12)


func _nearest(guards: Array[Fighter]) -> Fighter:
	var best: Fighter = null
	for guard in guards:
		if not guard.is_down and (best == null
				or position.distance_squared_to(guard.position) < position.distance_squared_to(best.position)):
			best = guard
	return best


func _play(wanted: StringName) -> void:
	var drawn := Pets.pose(look, wanted)
	if _sprite.animation != drawn or not _sprite.is_playing() and wanted == &"run":
		_sprite.play(drawn)
