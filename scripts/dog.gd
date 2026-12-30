class_name Dog
extends AnimatedSprite2D
## The farm dog. It runs around, and now and then barks at a spot where
## something is buried, until the player digs there.

## What it finds is shown at this part of its own size.
const SIGN_SIZE := 0.5
const RUN_SPEED := 340.0  # World units per second.
const REST := Vector2(3.0, 9.0)
const BARK_EVERY := 6.0
## How many things it finds in a day, and how long it sniffs around for each.
const FINDS_A_DAY := 3
const SNIFF_SECONDS := Vector2(90.0, 240.0)

## Where something is buried, or Ground.NO_CELL.
var spot := Ground.NO_CELL
var paths: Paths
## Gives a free cell to bury something in, or Ground.NO_CELL.
var find_cell: Callable
var finds := 0
## The day the finds are counted for.
var day := ""

var _errand: Tween
## Where it is running to, as the arguments of _run(), or empty.
var _way := []
var _luck := RandomNumberGenerator.new()
var _sniff_for := randf_range(SNIFF_SECONDS.x, SNIFF_SECONDS.y)
var _bark_in := 0.0
var _size := Stature.on_farm("dog")
var _sign := PlotSign.new()


func _init(ways: Paths, cells: Callable) -> void:
	paths = ways
	_luck.seed = randi()
	find_cell = cells
	sprite_frames = Sprites.character("dog")
	centered = false
	offset = -Sprites.FEET
	scale = Vector2.ONE * _size
	_sign.icon = preload("res://assets/sprites/hud/find.png")
	_sign.has_tip = true
	_sign.scale = Vector2.ONE * SIGN_SIZE / _size
	add_child(_sign)


func _ready() -> void:
	_rest()


func _process(delta: float) -> void:
	if spot != Ground.NO_CELL:
		_bark_in -= delta
		if _bark_in <= 0.0 and animation == &"bark":
			_bark_in = BARK_EVERY
			if is_visible_in_tree():
				Sound.play("bark")
			_hop()
		return
	if day != DailyReward.today():
		day = DailyReward.today()
		finds = 0
	if finds >= FINDS_A_DAY:
		return
	_sniff_for -= delta
	if _sniff_for <= 0.0:
		_sniff_for = randf_range(SNIFF_SECONDS.x, SNIFF_SECONDS.y)
		point_at(find_cell.call())


## Runs to a cell and barks there.
func point_at(cell: Vector2i) -> void:
	if cell == Ground.NO_CELL:
		return
	spot = cell
	_run(FarmMap.to_world(cell) + Vector2(-60, 0), func() -> void:
		_way = []
		scale.x = _size
		play(&"bark")
		_bark_in = 0.0
		_sign.show_ripe())


## The player dug here, or built over it.
func leave_spot(is_found: bool) -> void:
	spot = Ground.NO_CELL
	_sign.hide()
	if is_found:
		finds += 1
	_rest()


func to_save() -> Dictionary:
	return {"dog_finds": finds, "dog_day": day}


func restore(data: Dictionary) -> void:
	finds = int(data.get("dog_finds", 0))
	day = data.get("dog_day", "")


## The farm has changed: finds another way, or gets out of what was just built here.
func make_way() -> void:
	if not _way.is_empty():
		_run.callv(_way)
	elif spot == Ground.NO_CELL and paths.is_blocked(position):
		_run(paths.free_near(position), _rest)


func _rest() -> void:
	_way = []
	play(&"bark")
	if _errand:
		_errand.kill()
	_errand = create_tween()
	_errand.tween_interval(randf_range(REST.x, REST.y))
	_errand.tween_callback(func() -> void: _run(paths.stroll_spot(position, _luck), _rest))


func _run(target: Vector2, then: Callable) -> void:
	var steps := paths.route(position, target, spot != Ground.NO_CELL)
	if _errand:
		_errand.kill()
	_way = [target, then]
	play(&"run")
	_errand = create_tween()
	Paths.walk(_errand, self, steps, RUN_SPEED, func(left: bool) -> void: scale.x = -_size if left else _size)
	_errand.tween_callback(then)


func _hop() -> void:
	var hop := create_tween()
	hop.tween_property(self, "offset:y", -Sprites.FEET.y - 34.0, 0.1)
	hop.tween_property(self, "offset:y", -Sprites.FEET.y, 0.12)
