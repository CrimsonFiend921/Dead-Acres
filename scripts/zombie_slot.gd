class_name ZombieSlot
extends Button
## A small square with a zombie's portrait, or an empty place for one. Marks
## show its mutation, its meal, and whether it is a favorite, helping or knocked out.

const MARK_SIZE := Vector2(42, 42)
const OUT_TINT := Color(0.45, 0.45, 0.55)

var zombie: Zombie

var _portrait := TextureRect.new()
var _mutation := HudStyle.picture(null, MARK_SIZE)
var _meal := HudStyle.picture(null, MARK_SIZE)
var _job := HudStyle.picture(preload("res://assets/sprites/hud/job.png"), MARK_SIZE)
var _favorite := HudStyle.picture(preload("res://assets/sprites/ui/heart.png"), MARK_SIZE)
var _stars := StarRow.new(22)
var _time := HudStyle.label("", 28)


func _init(slot_size: Vector2) -> void:
	custom_minimum_size = slot_size
	focus_mode = FOCUS_NONE
	_show_place(&"slot_empty")
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.mouse_filter = MOUSE_FILTER_IGNORE
	_portrait.position = Vector2(12, 12)
	_portrait.size = slot_size - Vector2(24, 24)
	add_child(_portrait)
	_mutation.position = Vector2(2, 2)
	_meal.position = Vector2(slot_size.x - MARK_SIZE.x - 2, 2)
	_job.position = slot_size - MARK_SIZE - Vector2(2, 2)
	_favorite.position = Vector2(2, slot_size.y - MARK_SIZE.y - 28)
	for mark: TextureRect in [_mutation, _meal, _job, _favorite]:
		mark.size = MARK_SIZE
		add_child(mark)
	_stars.position = Vector2(4, slot_size.y - 27)
	_stars.size = Vector2(slot_size.x - 8, 22)
	add_child(_stars)
	HudStyle.outline(_time, 10)
	_time.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_time.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_time)


func show_zombie(shown: Zombie) -> void:
	zombie = shown
	disabled = zombie == null
	for mark: Control in [_portrait, _mutation, _meal, _job, _favorite, _stars, _time]:
		mark.visible = zombie != null
	_show_place(&"slot_empty" if zombie == null else &"slot_out" if zombie.is_out() else &"slot")
	if zombie == null:
		return
	_portrait.texture = ZombieTypes.portrait(zombie.type)
	_portrait.modulate = OUT_TINT if zombie.is_out() else Color.WHITE
	_mutation.texture = _crop(zombie.mutation)
	_meal.texture = _crop(zombie.meal)
	_stars.stars = zombie.rank()
	_job.visible = zombie.is_helping and not zombie.is_out()
	_favorite.visible = zombie.is_favorite
	_time.text = PlotSign.brief_time(zombie.seconds_out()) if zombie.is_out() else ""


## A little stall for the zombie: free, taken, or nailed shut while it rests.
func _show_place(piece: StringName) -> void:
	for style_name in ["normal", "hover", "pressed", "disabled"]:
		var style := Stall.box(piece)
		if style_name == "pressed":
			style.modulate_color = Color(0.86, 0.84, 0.82)
		add_theme_stylebox_override(style_name, style)


static func _crop(id: StringName) -> Texture2D:
	return null if id.is_empty() else Sprites.crop(id)
