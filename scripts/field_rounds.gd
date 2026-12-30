class_name FieldRounds
extends RefCounted
## Follows the one-tap buttons: what they could do right now, and the round of harvesting,
## planting and watering, one after the other.

## How often the plots are counted.
const LOOK_SECONDS := 0.5

var farm: Farm

## The jobs of a round that are still to come.
var _to_do: Array[StringName] = []
var _look_in := 0.0


func _init(of: Farm) -> void:
	farm = of


func start(id: StringName) -> void:
	farm._icons.set_open(false)
	if id != Shortcuts.BUNDLE:
		_do(id)
		return
	_to_do.assign(Shortcuts.JOBS)
	follow(0.0)


## Goes on with the next job once the farmer is done with the last.
func follow(delta: float) -> void:
	_look_in -= delta
	if _look_in <= 0.0 and not farm.shortcuts.owned.is_empty():
		_look_in = LOOK_SECONDS
		farm._icons.field.show_work(count())
	while not _to_do.is_empty() and not farm._chores.is_busy():
		# Without a barn or in the middle of something else, the round is over.
		if farm.mode != Farm.Mode.WORK or farm._invasion:
			_to_do.clear()
			return
		var id: StringName = _to_do.pop_front()
		if count()[id] > 0:
			_do(id)


## The plots that wait for each job.
func count() -> Dictionary[StringName, int]:
	var ripe := 0
	var bare := 0
	var dry := 0
	for plot: Plot in farm.plots.values():
		match plot.state:
			Plot.State.READY:
				ripe += 1
			Plot.State.EMPTY, Plot.State.PLOWED:
				bare += 1
			_:
				dry += int(plot.is_growing() and not plot.is_watered)
	return {Shortcuts.HARVEST: ripe, Shortcuts.PLANT: bare, Shortcuts.WATER: dry}


func _do(id: StringName) -> void:
	match id:
		Shortcuts.HARVEST:
			farm._harvest_all()
		Shortcuts.PLANT:
			farm._plant_all()
		Shortcuts.WATER:
			farm._care.water_all()
