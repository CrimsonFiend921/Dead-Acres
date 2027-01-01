class_name CollectionPanel
extends Dialog
## One kind of zombie with all the ways it can turn out, and the next prize for finding them.

const ACROSS := 4
const CELL := Vector2(204, 178)
const PICTURE := Vector2(120, 104)

var _portrait := HudStyle.picture(null, Vector2(816, 200))
var _cells := GridContainer.new()
var _prize := HudStyle.label("", 34)


func _init() -> void:
	super()
	rows.add_child(_portrait)
	_cells.columns = ACROSS
	_cells.size_flags_horizontal = SIZE_SHRINK_CENTER
	for part: String in ["h_separation", "v_separation"]:
		_cells.add_theme_constant_override(part, 8)
	rows.add_child(_cells)
	rows.add_child(_prize)


func open(type: StringName, army: Army) -> void:
	var found := army.found(type)
	set_title("%s: %d of %d" % [ZombieTypes.title(type), found.size(), ZombieTypes.MUTATIONS.size()])
	_portrait.texture = ZombieTypes.picture(type)
	for old in _cells.get_children():
		_cells.remove_child(old)
		old.queue_free()
	for crop in ZombieTypes.MUTATIONS:
		_cells.add_child(_make_cell(crop, crop in found, Secret.is_hidden(crop, army.level)))
	var next := Army.next_prize(found.size())
	_prize.text = "You found them all!" if next == 0 else "Prize for %d of them: %d brains" % [next, Army.PRIZES[next]]
	popup()


func _make_cell(crop: StringName, is_found: bool, is_hidden: bool) -> Control:
	var cell := PanelContainer.new()
	cell.custom_minimum_size = CELL
	cell.add_theme_stylebox_override("panel", Stall.box(&"slip_gold" if is_found else &"card_locked" if is_hidden else &"slip_off", 4, 4))
	var parts := VBoxContainer.new()
	parts.alignment = BoxContainer.ALIGNMENT_CENTER
	cell.add_child(parts)
	var picture := HudStyle.picture(Sprites.crop(crop), PICTURE)
	picture.modulate = Color.WHITE if is_found else Secret.SHAPE
	parts.add_child(picture)
	if is_hidden and not is_found:
		return cell
	parts.add_child(HudStyle.label(ZombieTypes.MUTATIONS[crop]["title"] if is_found else "???", 28))
	return cell
