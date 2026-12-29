class_name Chores
extends RefCounted
## What the farmer still has to do. The player lines up plots with taps and swipes,
## and the farmer walks to one after the other to plow, plant or harvest it.

## How long one plot takes, on top of the walk to it.
const WORK_SECONDS := 0.7
## What the farmer looks like at work, by the state the plot is in before.
const POSES: Dictionary[int, StringName] = {
	Plot.State.EMPTY: &"dig", Plot.State.PLOWED: &"plant", Plot.State.READY: &"pick",
}
## Nothing to line up: the plot is growing, or its harvest is already in the line.
const BUSY := -1

var farm: Farm
## For tests: without a pace every job is done the moment it is lined up.
var has_pace := true

## Every job has a "plot", the state it is in "from" the start, and a "seed".
var _line: Array[Dictionary] = []
var _is_started := false
var _seconds_left := 0.0
## What this round came to, for a few words at its end: plots by the job's "from".
var _done: Dictionary[int, int] = {}
var _xp := 0
var _planted: StringName = &""
var _level := 1
var _has_trouble := false


func _init(of: Farm) -> void:
	farm = of


func is_busy() -> bool:
	return not _line.is_empty()


func size() -> int:
	return _line.size()


## How many plots in the line are waiting for this seed.
func count_planting(crop_id: StringName) -> int:
	return _line.filter(func(job: Dictionary) -> bool:
		return job["from"] == Plot.State.PLOWED and job["seed"] == crop_id).size()


## The state the plot will be in after the jobs in the line, or BUSY.
func state_ahead(plot: Plot) -> int:
	var state: int = plot.state if plot.state in Farm.SWIPEABLE else BUSY
	for job in _line:
		if job["plot"] == plot:
			state = Plot.State.PLOWED if job["from"] == Plot.State.EMPTY else BUSY
	return state


## Lines up the next job on a plot.
func add(plot: Plot, crop_id: StringName) -> void:
	if _line.is_empty():
		_done.clear()
		_xp = 0
		_planted = &""
		_level = farm.experience.level
		_has_trouble = false
	_line.append({"plot": plot, "from": state_ahead(plot), "seed": crop_id})
	plot.is_lined_up = true
	if not has_pace:
		while not _line.is_empty():
			_finish_first()


## The farmer goes on with the line, unless the player is busy with something else.
func follow(delta: float) -> void:
	if _line.is_empty():
		return
	if farm.mode != Farm.Mode.WORK or farm._invasion or farm._photo_mode:
		_is_started = false
		return
	var job := _line[0]
	if not _still_fits(job):
		_drop(job)
		return
	if not _is_started:
		_is_started = true
		_seconds_left = WORK_SECONDS / farm._farmer.pace + farm._farmer.work_by(
			Rect2i(farm.plots.find_key(job["plot"]), Vector2i.ONE), POSES[job["from"]])
		return
	_seconds_left -= delta
	if _seconds_left <= 0.0:
		_finish_first()


func _finish_first() -> void:
	var job := _line[0]
	var plot: Plot = job["plot"]
	if not _still_fits(job):
		_drop(job)
		return
	var crop_id: StringName = plot.crop_id if job["from"] == Plot.State.READY else job["seed"]
	if farm._work(farm.plots.find_key(plot), true, job["seed"]):
		_done[job["from"]] = _done.get(job["from"], 0) + 1
		if job["from"] == Plot.State.READY:
			_xp += Experience.CROPS[crop_id]
		elif job["from"] == Plot.State.PLOWED:
			_planted = crop_id
	else:
		# A full barn or running out of seeds stops all jobs of this kind.
		_has_trouble = true
		for other: Dictionary in _line.filter(func(other: Dictionary) -> bool: return other["from"] == job["from"]):
			_line.erase(other)
			_unmark(other["plot"])
	_drop(job)
	if _line.is_empty():
		_sum_up()


## Someone else may have done the job, or the plot is gone.
func _still_fits(job: Dictionary) -> bool:
	return is_instance_valid(job["plot"]) and farm.plots.find_key(job["plot"]) != null and job["plot"].state == job["from"]


func _drop(job: Dictionary) -> void:
	_line.erase(job)
	_is_started = false
	if is_instance_valid(job["plot"]):
		_unmark(job["plot"])


func _unmark(plot: Plot) -> void:
	plot.is_lined_up = _line.any(func(job: Dictionary) -> bool: return job["plot"] == plot)


func _sum_up() -> void:
	if has_pace and _done.has(Plot.State.READY) and not _has_trouble:
		farm._farmer.work_at(farm._farmer.position, &"celebrate")
	# Reaching a level, or having nothing left to plant, is the bigger news.
	if _has_trouble or not _planted.is_empty() and not farm.inventory.has_seed(_planted) or farm.experience.level != _level:
		return
	if _done.get(Plot.State.READY, 0) > 1:
		farm._hint.text = "%d crops stored! +%d XP. Barn: %d / %d" % [
			_done[Plot.State.READY], _xp, farm.barn.stored(), farm.barn.capacity()]
	elif _done.get(Plot.State.PLOWED, 0) > 1:
		farm._hint.text = "%s planted in %d plots!" % [Farm.CROPS[_planted], _done[Plot.State.PLOWED]]
	elif _done.get(Plot.State.EMPTY, 0) > 1 and not _done.has(Plot.State.PLOWED):
		farm._hint.text = "%d plots plowed! Swipe again to plant." % _done[Plot.State.EMPTY]
