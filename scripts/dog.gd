class_name Dog
extends FarmPet
## The farm dog. It runs around, and now and then barks at a spot where
## something is buried, until the player digs there.

## What it finds is shown at this part of its own size.
const SIGN_SIZE := 0.5
const BARK_EVERY := 6.0
## How many things it finds in a day, and how long it sniffs around for each.
const FINDS_A_DAY := 3
const SNIFF_SECONDS := Vector2(90.0, 240.0)

## Where something is buried, or Ground.NO_CELL.
var spot := Ground.NO_CELL
## Gives a free cell to bury something in, or Ground.NO_CELL.
var find_cell: Callable
var finds := 0
## The day the finds are counted for.
var day := ""

var _sniff_for := randf_range(SNIFF_SECONDS.x, SNIFF_SECONDS.y)
var _bark_in := 0.0
var _sign := PlotSign.new()


func _init(ways: Paths, cells: Callable) -> void:
	super(Pets.DOG, ways)
	find_cell = cells
	_sign.icon = preload("res://assets/sprites/hud/find.png")
	_sign.has_tip = true
	add_child(_sign)
	wear(look)


func wear(new_look: StringName) -> void:
	super(new_look)
	_sign.scale = Vector2.ONE * SIGN_SIZE / _size
	if spot != Ground.NO_CELL and _way.is_empty():
		_play(&"bark")


func _process(delta: float) -> void:
	if spot != Ground.NO_CELL:
		_bark_in -= delta
		if _bark_in <= 0.0 and _way.is_empty():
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
		_play(&"bark")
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


func _may_leave() -> bool:
	return spot == Ground.NO_CELL
