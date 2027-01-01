class_name GreenhousePanel
extends Dialog
## The four seasonal crops an empty greenhouse can grow.

signal grow_pressed(crop_id: StringName)
signal upgrade_pressed

const ROW_SIZE := Vector2(860, 150)
const PICTURE_SIZE := Vector2(116, 116)
const SEASON_NAMES: Dictionary[StringName, String] = {
	&"spring": "Spring crop", &"summer": "Summer crop", &"autumn": "Autumn crop", &"winter": "Winter crop",
}

var _list := VBoxContainer.new()
var _upgrade := HudStyle.button("Upgrade", Vector2(0, 88), 36, HudStyle.SELECTED)


func _init() -> void:
	super("Greenhouse")
	rows.add_child(HudStyle.paragraph("Every season grows in here. Pick what to plant.", 34, ROW_SIZE.x))
	_list.add_theme_constant_override("separation", 14)
	rows.add_child(_list)
	rows.add_child(_upgrade)
	_upgrade.pressed.connect(upgrade_pressed.emit)


func open(inventory: Inventory, greenhouse: Greenhouse, has_upgrade := false) -> void:
	_upgrade.visible = has_upgrade
	for old in _list.get_children():
		_list.remove_child(old)
		old.queue_free()
	for season in Seasons.CROPS:
		_list.add_child(_make_row(season, inventory, greenhouse))
	popup()


func _make_row(season: StringName, inventory: Inventory, greenhouse: Greenhouse) -> Control:
	var crop_id := Seasons.CROPS[season]
	var card := PanelContainer.new()
	card.custom_minimum_size = ROW_SIZE
	var style := HudStyle.box(HudStyle.PANEL, HudStyle.BORDER, 5)
	style.set_content_margin_all(14)
	card.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	card.add_child(row)
	row.add_child(HudStyle.picture(Greenhouse.picture_of(crop_id), PICTURE_SIZE))
	var words := VBoxContainer.new()
	words.size_flags_horizontal = SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(words)
	for line: Array in [["%s x%d" % [Farm.CROPS[crop_id], greenhouse.batch()], 38], [SEASON_NAMES[season], 30]]:
		var text := HudStyle.label(line[0], line[1])
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		words.add_child(text)
	var cost := VBoxContainer.new()
	cost.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(cost)
	# Seeds the player already has go first.
	if inventory.amount(crop_id) >= greenhouse.batch():
		cost.add_child(HudStyle.label("Your seeds", 30))
	else:
		var gold := HBoxContainer.new()
		gold.alignment = BoxContainer.ALIGNMENT_CENTER
		gold.add_child(HudStyle.coin(40))
		gold.add_child(HudStyle.label(str(Prices.in_store(crop_id) * greenhouse.packs()), 36))
		cost.add_child(gold)
	cost.add_child(HudStyle.label(PlotSign.brief_time(int(Greenhouse.GROW_SECONDS[greenhouse.level])), 32))
	var grow := HudStyle.button("Grow" if inventory.amount(crop_id) >= greenhouse.batch() else "Buy", Vector2(170, 92), 38)
	grow.disabled = not greenhouse.can_grow(crop_id, inventory)
	grow.pressed.connect(grow_pressed.emit.bind(crop_id))
	row.add_child(grow)
	return card
