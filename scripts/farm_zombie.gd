class_name FarmZombie
extends AnimatedSprite2D
## A zombie of the army strolling around the farm. Helpers also go off to do
## their job now and then.

## Asks the farm for something to do. The farm answers with send_to_work().
signal wants_work(walker: FarmZombie)

const SIZE := 1.35 * Sprites.SHARP
const WALK_SPEED := 130.0  # World units per second.
const WORK_SPEED := 260.0
const REST := Vector2(2.0, 7.0)
## A helper looks for work this often, in seconds.
const WORK_EVERY := 12.0
const WORK_SECONDS := 0.7
const BADGE_SCALE := 0.42 / Sprites.SHARP

var zombie: Zombie
## Where it may stroll: gives a random spot on the farm.
var find_spot: Callable

var _errand: Tween
var _work_in := randf_range(2.0, WORK_EVERY)
var _is_working := false


func _init(of: Zombie, spots: Callable) -> void:
	zombie = of
	find_spot = spots
	sprite_frames = Sprites.character(zombie.type)
	centered = false
	offset = -Sprites.FEET
	scale = Vector2.ONE * SIZE
	self_modulate = zombie.tint()
	dress(self, zombie)


## Adds what a zombie wears: its hat, or the crop that changed it.
static func dress(sprite: AnimatedSprite2D, of: Zombie) -> void:
	sprite.play(&"idle")
	sprite.add_child(ZombieHat.new(of, sprite))
	if of.mutation.is_empty():
		return
	var badge := make_badge(of)
	badge.visible = of.hat.is_empty()
	of.hat_changed.connect(func() -> void: badge.visible = of.hat.is_empty())
	sprite.add_child(badge)


## The crop that changed a zombie, worn on its head.
static func make_badge(of: Zombie) -> Sprite2D:
	var badge := Sprite2D.new()
	badge.texture = Sprites.crop_stages(of.mutation)[Plot.Stage.HARVESTED]
	badge.scale = Vector2.ONE * BADGE_SCALE * Sprites.crop_scale(of.mutation)
	badge.position.y = -ZombieTypes.picture(of.type).get_height() - 8.0
	return badge


func _ready() -> void:
	play(&"idle")
	_rest()


func _process(delta: float) -> void:
	visible = not zombie.is_out() and not zombie.is_away
	if not zombie.is_helping or not visible or _is_working:
		return
	_work_in -= delta
	if _work_in <= 0.0:
		_work_in = WORK_EVERY / Natures.effect(zombie.nature, "work")
		wants_work.emit(self)


## Walks to `target`, does `job` there, and goes back to strolling.
func send_to_work(target: Vector2, job: Callable) -> void:
	_is_working = true
	_walk(target, WORK_SPEED, func() -> void:
		play(&"attack")
		job.call()
		_errand = create_tween()
		_errand.tween_interval(WORK_SECONDS)
		_errand.tween_callback(func() -> void:
			_is_working = false
			_rest()))


func _stroll() -> void:
	_walk(find_spot.call(), WALK_SPEED, _rest)


func _rest() -> void:
	play(&"idle")
	_errand = create_tween()
	_errand.tween_interval(randf_range(REST.x, REST.y))
	_errand.tween_callback(_stroll)


func _walk(target: Vector2, speed: float, then: Callable) -> void:
	if _errand:
		_errand.kill()
	scale.x = -SIZE if target.x < position.x else SIZE
	play(&"walk")
	_errand = create_tween()
	_errand.tween_property(self, "position", target, maxf(0.05, position.distance_to(target) / speed))
	_errand.tween_callback(then)
