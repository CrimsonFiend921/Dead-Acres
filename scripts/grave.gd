class_name Grave
extends Structure
## A grave plot. The player buries a corpse in it, and after a while a zombie
## is ready to join the army.

const ID := &"grave"
## Where the bottom of the zombie's picture sits, below the tile center.
const ZOMBIE_BASE := 62.0
const ZOMBIE_LEFT := -34.0

## What lies in the grave, or empty.
var type: StringName = &""
var mutation: StringName = &""
## Whether a crop grew beside it when the corpse was buried.
var had_crop := false
var buried_at := 0.0
var rises_at := 0.0

var _sign := PlotSign.new()
var _pose := ""
## Held here, because a drawn picture has to stay loaded.
var _art: Texture2D


func _init(covered: Rect2i, is_flipped: bool) -> void:
	super(ID, covered, is_flipped)


func _ready() -> void:
	add_child(_sign)


func _process(_delta: float) -> void:
	if type.is_empty():
		return
	var progress := inverse_lerp(buried_at, rises_at, Time.get_unix_time_from_system())
	if progress >= 1.0:
		_show_pose("emerge_2")
		_sign.show_ripe()
	else:
		_show_pose("grave" if progress < 0.5 else "emerge_1")
		_sign.show_time(seconds_left(), clampf(progress, 0.0, 1.0))


func is_empty() -> bool:
	return type.is_empty()


func is_ready() -> bool:
	return not is_empty() and seconds_left() == 0


func seconds_left() -> int:
	return maxi(0, ceili(rises_at - Time.get_unix_time_from_system()))


## `seconds` is how long the corpse takes by day.
func bury(new_type: StringName, crop: StringName, seconds: float) -> void:
	type = new_type
	mutation = crop
	buried_at = Time.get_unix_time_from_system()
	rises_at = Daylight.rises_at(buried_at, seconds)
	_process(0.0)
	wobble()


func finish_now() -> void:
	rises_at = Time.get_unix_time_from_system()
	buried_at = minf(buried_at, rises_at - 1.0)
	wobble()


## Empties the grave and returns the zombie that was in it.
func raise() -> Zombie:
	var zombie := Zombie.new(type, mutation)
	zombie.nature = Natures.pick()
	type = &""
	mutation = &""
	had_crop = false
	_pose = ""
	_sign.hide()
	_pop(preload("res://assets/sprites/effects/rise_poof.png"))
	wobble()
	queue_redraw()
	return zombie


func to_save() -> Dictionary:
	return {"zombie": type, "mutation": mutation, "had_crop": had_crop, "buried_at": buried_at, "rises_at": rises_at}


func restore(saved: Dictionary) -> void:
	var now_kind := Zombie.kind_now(saved.get("zombie", ""))
	if now_kind.is_empty():
		return
	type = now_kind
	mutation = Zombie.crop_now(saved["zombie"], saved["mutation"])
	had_crop = saved.get("had_crop", false)
	# A clock that was set back must not keep a zombie down for days.
	var now := Time.get_unix_time_from_system()
	buried_at = minf(saved["buried_at"], now)
	rises_at = minf(saved["rises_at"], now + ZombieTypes.ALL[type]["seconds"])


func _show_pose(pose: String) -> void:
	if pose != _pose:
		_pose = pose
		_art = ZombieTypes.picture(type, pose)
		queue_redraw()


func _draw() -> void:
	super()
	if type.is_empty() or _pose.is_empty():
		return
	var drawn := _art.get_size() * Stature.on_farm(type)
	var left := -ZOMBIE_LEFT if flipped else ZOMBIE_LEFT
	var tint: Color = Color.WHITE if mutation.is_empty() else ZombieTypes.MUTATIONS[mutation]["tint"]
	draw_texture_rect(_art, Rect2(Vector2(left - drawn.x / 2.0, ZOMBIE_BASE - drawn.y), drawn), false, tint)
