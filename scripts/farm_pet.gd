class_name FarmPet
extends AnimatedSprite2D
## An animal on the farm. It strolls around, sits down and now and then takes a nap.

const RUN_SPEED := 340.0  # World units per second.
const REST := Vector2(3.0, 9.0)
## How often it lies down, rather than sitting.
const NAPS := 0.3

var kind := Pets.DOG
var look := &"dog"
var paths: Paths

var _errand: Tween
## Where it is running to, as the arguments of _run(), or empty.
var _way := []
var _luck := RandomNumberGenerator.new()
var _size := 1.0


func _init(of_kind: StringName, ways: Paths) -> void:
	kind = of_kind
	paths = ways
	_luck.seed = randi()
	centered = false
	offset = -Sprites.FEET
	wear(Pets.first_look(kind))


func _ready() -> void:
	_rest()


func wear(new_look: StringName) -> void:
	if new_look == look and sprite_frames:
		return
	look = new_look
	var drawn := Pets.character(look)
	sprite_frames = Sprites.character(drawn)
	_size = Stature.on_farm(drawn)
	scale = Vector2(-_size if scale.x < 0.0 else _size, _size)
	_play(&"run" if not _way.is_empty() else &"sit")


## The farm has changed: finds another way, or gets out of what was just built here.
func make_way() -> void:
	if not _way.is_empty():
		_run.callv(_way)
	elif _may_leave() and paths.is_blocked(position):
		_run(paths.free_near(position), _rest)


## Whether this point of the farm is on the animal.
func covers(point: Vector2) -> bool:
	return Rect2(-75, -105, 150, 130).has_point(point - position)


func _may_leave() -> bool:
	return true


func _rest() -> void:
	_way = []
	_play(&"nap" if _luck.randf() < NAPS else &"sit")
	if _errand:
		_errand.kill()
	_errand = create_tween()
	_errand.tween_interval(randf_range(REST.x, REST.y))
	_errand.tween_callback(func() -> void: _run(paths.stroll_spot(position, _luck), _rest))


func _run(target: Vector2, then: Callable) -> void:
	var steps := paths.route(position, target, not _may_leave())
	if _errand:
		_errand.kill()
	_way = [target, then]
	_play(&"run")
	_errand = create_tween()
	Paths.walk(_errand, self, steps, RUN_SPEED, func(left: bool) -> void: scale.x = -_size if left else _size)
	_errand.tween_callback(then)


func _play(wanted: StringName) -> void:
	play(Pets.pose(look, wanted))


func _hop() -> void:
	var hop := create_tween()
	hop.tween_property(self, "offset:y", -Sprites.FEET.y - 34.0, 0.1)
	hop.tween_property(self, "offset:y", -Sprites.FEET.y, 0.12)
