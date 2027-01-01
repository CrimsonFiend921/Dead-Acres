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
## The longer the line, the faster the farmer: twice as fast with this many jobs, three
## times with twice as many, and so on. Otherwise a large farm would take all day.
const RUSH := 40.0
const MOST_RUSH := 12.0
## With this many jobs left, whatever can wait does.
const LONG_LINE := 20
## How far down the line a wide rake looks for more to do, and how close a plot has to be,
## as the square of the distance in cells.
const LOOK_AHEAD := 24
const CLOSE_BY := 8

var farm: Farm
## For tests: without a pace every job is done the moment it is lined up.
var has_pace := true

## Every job has a "plot", the state it is in "from" the start, and a "seed".
var _line: Array[Dictionary] = []
## The jobs in the line for each plot, by its id: how many, and the state after them.
var _waiting: Dictionary[int, int] = {}
var _ahead: Dictionary[int, int] = {}
## The seeds that the line needs.
var _needed: Dictionary[StringName, int] = {}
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


## How much faster than usual the farmer is.
func rush() -> float:
	return minf(1.0 + maxi(0, _line.size() - 1) / RUSH, MOST_RUSH)


func is_long() -> bool:
	return has_pace and _line.size() > LONG_LINE


## How many plots in the line are waiting for this seed.
func count_planting(crop_id: StringName) -> int:
	return _needed.get(crop_id, 0)


## The state the plot will be in after the jobs in the line, or BUSY.
func state_ahead(plot: Plot) -> int:
	return _ahead.get(plot.get_instance_id(), plot.state if plot.state in Farm.SWIPEABLE else BUSY)


## Lines up the next job on a plot.
func add(plot: Plot, crop_id: StringName) -> void:
	if _line.is_empty():
		_done.clear()
		_xp = 0
		_planted = &""
		_level = farm.experience.level
		_has_trouble = false
	var from := state_ahead(plot)
	var id := plot.get_instance_id()
	_line.append({"plot": plot, "id": id, "from": from, "seed": crop_id})
	_waiting[id] = _waiting.get(id, 0) + 1
	_ahead[id] = Plot.State.PLOWED if from == Plot.State.EMPTY else BUSY
	if from == Plot.State.PLOWED:
		_needed[crop_id] = _needed.get(crop_id, 0) + 1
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
		# What the last job took too long. With a long line that adds up.
		_seconds_left = clampf(_seconds_left, -delta, 0.0) + WORK_SECONDS / (farm._farmer.pace * farm.knacks.speed(Knacks.GLOVES)) + farm._farmer.work_by(
			Rect2i(job["plot"].cell, Vector2i.ONE), POSES[job["from"]])
	_seconds_left -= delta
	if _seconds_left <= 0.0:
		_finish_round(farm.knacks.value(Knacks.RAKE))
	if _line.is_empty():
		_seconds_left = 0.0


## With a wide rake, the farmer does the same job on a few plots close by as well.
func _finish_round(plots: int) -> void:
	var first := _line[0]
	var here: Vector2i = first["plot"].cell if is_instance_valid(first["plot"]) else Ground.NO_CELL
	_finish_first()
	for more in plots - 1:
		var at := -1
		for index in mini(_line.size(), LOOK_AHEAD):
			var job := _line[index]
			if job["from"] == first["from"] and _still_fits(job) and (job["plot"].cell - here).length_squared() <= CLOSE_BY:
				at = index
				break
		if at < 0:
			return
		var next: Dictionary = _line.pop_at(at)
		_line.push_front(next)
		_finish_first()


func _finish_first() -> void:
	var job := _line[0]
	var plot: Plot = job["plot"]
	if not _still_fits(job):
		_drop(job)
		return
	var crop_id: StringName = plot.crop_id if job["from"] == Plot.State.READY else job["seed"]
	if farm._work(plot.cell, true, job["seed"]):
		_done[job["from"]] = _done.get(job["from"], 0) + 1
		if job["from"] == Plot.State.READY:
			_xp += Experience.CROPS[crop_id]
		elif job["from"] == Plot.State.PLOWED:
			_planted = crop_id
	else:
		# A full barn or running out of seeds stops all jobs of this kind.
		_has_trouble = true
		var stopped := _line.slice(1).filter(func(other: Dictionary) -> bool: return other["from"] == job["from"])
		_line = _line.filter(func(other: Dictionary) -> bool: return is_same(other, job) or other["from"] != job["from"])
		for other: Dictionary in stopped:
			_forget(other)
	_drop(job)
	if _line.is_empty():
		_sum_up()
		farm._catch_up()


## Someone else may have done the job, or the plot is gone.
func _still_fits(job: Dictionary) -> bool:
	return is_instance_valid(job["plot"]) and farm.plots.get(job["plot"].cell) == job["plot"] and job["plot"].state == job["from"]


## Takes the first job out of the line.
func _drop(job: Dictionary) -> void:
	_line.pop_front()
	_is_started = false
	_forget(job)


func _forget(job: Dictionary) -> void:
	var id: int = job["id"]
	_waiting[id] -= 1
	if job["from"] == Plot.State.PLOWED:
		_needed[job["seed"]] -= 1
	if _waiting[id] > 0:
		return
	_waiting.erase(id)
	_ahead.erase(id)
	if is_instance_valid(job["plot"]):
		job["plot"].is_lined_up = false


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
		farm._hint.text = ("%d plots plowed! Swipe again to plant." if farm.holds_seed else "%d plots plowed! Tap one to pick a seed.") % _done[Plot.State.EMPTY]
