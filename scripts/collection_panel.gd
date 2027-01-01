class_name CollectionPanel
extends Dialog
## One kind of zombie with all the ways it can turn out, and the next prize for finding them.
## A tap on one that was found shows it large, with a way back to the others.

const ACROSS := 4
const CELL := Vector2(204, 214)
const PICTURE := Vector2(180, 146)
const WIDTH := 840.0
const LARGE := Vector2(WIDTH, 560)
## On a phone on its side there is less height.
const LARGE_SIDE := Vector2(WIDTH, 380)

var _gallery := VBoxContainer.new()
var _portrait := HudStyle.picture(null, Vector2(300, 220))
## The prize for all of them, a dark shape until it is won.
var _statue := HudStyle.picture(null, Vector2(300, 220))
var _cells := GridContainer.new()
var _prize := HudStyle.label("", 34)
var _single := VBoxContainer.new()
var _large := HudStyle.picture(null, LARGE)
var _name := HudStyle.label("", 46)
var _about := HudStyle.paragraph("", 36, WIDTH)
var _type: StringName
var _heading := ""


func _init() -> void:
	super()
	for page: VBoxContainer in [_gallery, _single]:
		page.add_theme_constant_override("separation", 20)
		rows.add_child(page)
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_theme_constant_override("separation", 60)
	top.add_child(_portrait)
	top.add_child(_statue)
	_gallery.add_child(top)
	_cells.columns = ACROSS
	_cells.size_flags_horizontal = SIZE_SHRINK_CENTER
	for part: String in ["h_separation", "v_separation"]:
		_cells.add_theme_constant_override(part, 8)
	_gallery.add_child(_cells)
	_gallery.add_child(_prize)
	for part: Control in [_large, _name, _about]:
		_single.add_child(part)
	var back := HudStyle.button("Back", Vector2(0, 100), 40)
	back.pressed.connect(show_gallery)
	_single.add_child(back)


func open(type: StringName, army: Army) -> void:
	_type = type
	var found := army.found(type)
	_heading = "%s: %d of %d" % [ZombieTypes.title(type), found.size(), ZombieTypes.MUTATIONS.size()]
	_portrait.texture = ZombieTypes.picture(type)
	_statue.texture = Structure.texture(Army.STATUE % type)
	_statue.modulate = Color.WHITE if army.has_all(type) else Secret.SHAPE
	for old in _cells.get_children():
		_cells.remove_child(old)
		old.queue_free()
	for crop in ZombieTypes.MUTATIONS:
		_cells.add_child(_make_cell(crop, crop in found, Secret.is_hidden(crop, army.level)))
	var next := Army.next_prize(found.size())
	_prize.text = "You found them all!" if army.has_all(type) \
			else "Prize for %d of them: %d brains" % [next, Army.PRIZES[next]] if next > 0 \
			else "Prize for all of them: its statue and %d brains" % Army.STATUE_BRAINS
	show_gallery()
	popup()


func show_gallery() -> void:
	set_title(_heading)
	_single.hide()
	_gallery.show()
	_large.texture = null


## One of them, as large as the screen allows.
func show_single(crop: StringName) -> void:
	var mutation := ZombieTypes.MUTATIONS[crop]
	_large.custom_minimum_size = LARGE_SIDE if Shape.is_wide(self) else LARGE
	_large.texture = Sprites.mixed(_type, crop)
	_name.text = "%s %s" % [mutation["title"], ZombieTypes.title(_type)]
	_about.text = "%s." % mutation["text"]
	if mutation.has("job"):
		_about.text += "\nWhile one helps on the farm: %s." % mutation["job"]
	_gallery.hide()
	_single.show()
	_scroll.scroll_vertical = 0


func _make_cell(crop: StringName, is_found: bool, is_hidden: bool) -> Control:
	var cell := Button.new()
	cell.custom_minimum_size = CELL
	cell.focus_mode = FOCUS_NONE
	cell.name = crop
	cell.disabled = not is_found
	var style := Stall.box(&"slip_gold" if is_found else &"card_locked" if is_hidden else &"slip_off", 4, 4)
	for style_name in ["normal", "hover", "pressed", "disabled"]:
		cell.add_theme_stylebox_override(style_name, style)
	HudStyle.squash(cell)
	cell.pressed.connect(show_single.bind(crop))
	var parts := VBoxContainer.new()
	parts.mouse_filter = MOUSE_FILTER_IGNORE
	parts.alignment = BoxContainer.ALIGNMENT_CENTER
	parts.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	cell.add_child(parts)
	var picture := HudStyle.picture(Sprites.mixed.bind(_type, crop), PICTURE)
	picture.modulate = Color.WHITE if is_found else Secret.SHAPE
	parts.add_child(picture)
	if is_hidden and not is_found:
		return cell
	parts.add_child(HudStyle.label(ZombieTypes.MUTATIONS[crop]["title"] if is_found else "???", 28))
	return cell
