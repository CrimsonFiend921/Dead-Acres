class_name Grave
extends Structure
## A grave plot. The player buries a corpse in it, and after a while a zombie
## is ready to join the army.

const ID := &"grave"
## Where the bottom of the zombie's picture sits, below the tile center.
const ZOMBIE_BASE := 62.0
const ZOMBIE_LEFT := -34.0
## What reaches out of a ripe grave when a crop changed the zombie in it: a hand of that crop.
## All kinds of zombies share these pictures, so who it is stays open until it climbs out.
const HAND := "graves/%s.png"
const HAND_SCALE := 0.54
## The soil in these pictures ends this far above their lower edge, in pixels.
const HAND_BELOW := 6.0
## A changed zombie climbs out in these poses after the tap, each for a part of CLIMB seconds.
const CLIMB_POSES: Array[String] = ["emerge_1", "emerge_2"]
const CLIMB := 0.9

## What lies in the grave, or empty.
var type: StringName = &""
var mutation: StringName = &""
## Whether a crop grew beside it when the corpse was buried.
var had_crop := false
var buried_at := 0.0
var rises_at := 0.0

var _sign := PlotSign.new()
var _pose := ""
## Who the picture shows. After the tap, that is the one who climbs out of the empty grave.
var _shown: StringName = &""
var _crop: StringName = &""
var _climb: Tween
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
		_show_pose("emerge_2" if mutation.is_empty() else HAND, type, mutation)
		_sign.show_ripe()
	else:
		# The head of a changed one would give away who it is.
		_show_pose("grave" if progress < 0.5 or not mutation.is_empty() else "emerge_1", type, mutation)
		_sign.show_time(seconds_left(), clampf(progress, 0.0, 1.0))


func is_empty() -> bool:
	return type.is_empty()


func is_ready() -> bool:
	return not is_empty() and seconds_left() == 0


func seconds_left() -> int:
	return maxi(0, ceili(rises_at - Time.get_unix_time_from_system()))


## `seconds` is how long the corpse takes by day.
func bury(new_type: StringName, crop: StringName, seconds: float) -> void:
	if _climb:
		_climb.kill()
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


## Empties the grave and returns the zombie that was in it. A changed one is still seen climbing out for CLIMB seconds.
func raise() -> Zombie:
	var zombie := Zombie.new(type, mutation)
	zombie.nature = Natures.pick()
	type = &""
	mutation = &""
	had_crop = false
	_sign.hide()
	if zombie.mutation.is_empty():
		_show_pose("", &"", &"")
	else:
		_climb_out(zombie)
	_pop(preload("res://assets/sprites/effects/rise_poof.png"))
	wobble()
	return zombie


func _climb_out(zombie: Zombie) -> void:
	_climb = create_tween()
	for pose in CLIMB_POSES:
		_climb.tween_callback(_show_pose.bind(pose, zombie.type, zombie.mutation))
		_climb.tween_interval(CLIMB / CLIMB_POSES.size())
	_climb.tween_callback(_show_pose.bind("", &"", &""))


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


func _show_pose(pose: String, who: StringName, crop: StringName) -> void:
	if pose == _pose and who == _shown and crop == _crop:
		return
	_pose = pose
	_shown = who
	_crop = crop
	if pose == HAND:
		_art = Sprites.texture(HAND % crop)
	elif not pose.is_empty():
		_art = ZombieTypes.picture(who, pose)
	queue_redraw()


func _draw() -> void:
	super()
	if _pose.is_empty():
		if _light:
			_light.put([])
		return
	var is_hand := _pose == HAND
	var drawn := _art.get_size() * (HAND_SCALE if is_hand else Stature.on_farm(_shown))
	var base := ZOMBIE_BASE + (HAND_BELOW * HAND_SCALE if is_hand else 0.0)
	var left := -ZOMBIE_LEFT if flipped else ZOMBIE_LEFT
	var tint: Color = Color.WHITE if is_hand or _crop.is_empty() else ZombieTypes.MUTATIONS[_crop]["tint"]
	var rect := Rect2(Vector2(left - drawn.x / 2.0, base - drawn.y), drawn)
	draw_texture_rect(_art, rect, false, tint)
	if _light:
		_light.put([[_art, rect]])
