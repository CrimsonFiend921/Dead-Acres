class_name Homecoming
extends RefCounted
## What went on while the player was away. The helpers do every job they find once,
## and the rest is a look around the farm.

## Shorter visits elsewhere are not worth a word.
const LEAST_SECONDS := 20 * 60.0
## Who does what, in the order the jobs follow from each other.
const JOBS: Array[StringName] = [&"shambo", &"brutus", &"corny", &"tommy"]
const NEWS: Dictionary[StringName, String] = {
	&"shambo": "%s harvested %d crops", &"brutus": "%s plowed %d plots",
	&"corny": "%s planted %d seeds", &"tommy": "%s watered %d crops",
}

var farm: Farm


func _init(of: Farm) -> void:
	farm = of


## Every line has a "picture" and a "text".
func look_around(seconds: float) -> Array[Dictionary]:
	var lines := _let_helpers_work()
	var ripe := farm._ripe_cells().size()
	if ripe > 0:
		var crop: StringName = farm.plots[farm._ripe_cells()[0]].crop_id
		_tell(lines, Sprites.crop(crop), "Crops ready to harvest: %d" % ripe)
	var risen := _ready_ones(Grave).size()
	if risen > 0:
		_tell(lines, preload("res://assets/sprites/terrain/grave_plot_fresh.png"), "Zombies waiting in their graves: %d" % risen)
	var now := Time.get_unix_time_from_system()
	# Before the errands, because nobody knocked those out.
	var errands := farm.army.zombies.filter(Errands.is_back)
	lines.append_array(farm._keeper.unpack_errands())
	var rested := farm.army.zombies.filter(func(zombie: Zombie) -> bool:
		return zombie not in errands and zombie.back_at <= now and zombie.back_at > now - seconds)
	if not rested.is_empty():
		_tell(lines, ZombieTypes.portrait(rested[0].type), "Back on their feet: %d" % rested.size())
	for workshop: Workshop in _ready_ones(Workshop):
		if not workshop.is_empty():
			_tell(lines, workshop.product_picture(), "Ready: %s (%s)" % [Structure.title(workshop.id), workshop.product_title()])
	return lines


func _tell(lines: Array[Dictionary], picture: Texture2D, text: String) -> void:
	lines.append({"picture": picture, "text": text})


func _ready_ones(kind: Script) -> Array:
	# A large building is there once for every cell it covers.
	return farm.structures.keys().map(func(cell: Vector2i) -> Structure:
		return farm.structures[cell] if farm.structures[cell].cells.position == cell else null).filter(
		func(structure: Structure) -> bool: return is_instance_of(structure, kind) and structure.is_ready())


func _let_helpers_work() -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	Sound.is_muted = true
	# A large farm has hundreds of these jobs.
	farm.is_in_bulk = true
	Plot.is_calm = true
	for job in JOBS:
		var worker: Zombie = null
		for zombie in farm.army.zombies:
			if zombie.is_helping and not zombie.is_out() and (zombie.type == job
					or zombie.type == ZombieTypes.FARMHAND and job != &"tommy" and worker == null
					or zombie.type == &"cobb" and job in [&"shambo", &"corny"] and worker == null):
				worker = zombie
		if worker == null:
			continue
		var done := 0
		for cell: Vector2i in farm.plots.keys():
			if farm._keeper._has_work(job, farm.plots[cell]):
				farm._keeper._help(job, cell)
				done += 1
		if done > 0:
			_tell(lines, ZombieTypes.portrait(worker.type), (NEWS[job] if done > 1 else NEWS[job].trim_suffix("s")) % [worker.title(), done])
	Sound.is_muted = false
	farm.is_in_bulk = false
	Plot.is_calm = false
	farm._catch_up()
	return lines
