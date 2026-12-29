class_name KitchenPanel
extends Dialog
## What an empty kitchen can cook, and whether the barn holds enough for it.

signal cook_pressed(recipe: StringName)

const ROW_SIZE := Vector2(900, 146)
const PER_PAGE := 6
const DISH_SIZE := Vector2(104, 104)
const CROP_SIZE := Vector2(52, 52)

var _list := VBoxContainer.new()
var _page := 0
var _barn: Barn
var _level := 1
var _turn := HudStyle.button("", Vector2(0, 80), 34, HudStyle.CARD)


func _init() -> void:
	super("Kitchen")
	rows.add_child(HudStyle.paragraph("Dishes sell for much more than their crops.", 34, ROW_SIZE.x))
	_list.add_theme_constant_override("separation", 12)
	rows.add_child(_list)
	rows.add_child(_turn)
	_turn.pressed.connect(func() -> void:
		# A page with fewer dishes is as tall as the others.
		_list.custom_minimum_size.y = _list.size.y
		_page = (_page + 1) % _pages()
		refresh())


func open(barn: Barn, level: int) -> void:
	_barn = barn
	_level = level
	_page = 0
	refresh()
	popup()


func refresh() -> void:
	for old in _list.get_children():
		_list.remove_child(old)
		old.queue_free()
	for id: StringName in Recipes.ALL.keys().slice(_page * PER_PAGE, (_page + 1) * PER_PAGE):
		_list.add_child(_make_row(id, _barn, _level))
	_turn.text = "More dishes (%d / %d)" % [_page + 1, _pages()]


func _pages() -> int:
	return ceili(float(Recipes.ALL.size()) / PER_PAGE)


func _make_row(id: StringName, barn: Barn, level: int) -> Control:
	var recipe := Recipes.ALL[id]
	var card := PanelContainer.new()
	card.custom_minimum_size = ROW_SIZE
	var style := HudStyle.box(HudStyle.PANEL, HudStyle.BORDER, 5)
	style.set_content_margin_all(14)
	card.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	card.add_child(row)
	row.add_child(HudStyle.picture(Recipes.picture(id), DISH_SIZE))
	var words := VBoxContainer.new()
	words.size_flags_horizontal = SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 4)
	row.add_child(words)
	var title := HudStyle.label(recipe["title"], 38)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	words.add_child(title)
	if Recipes.level_of(id) > level:
		card.modulate.a = 0.55
		row.add_child(HudStyle.label("Level %d" % Recipes.level_of(id), 36))
		return card
	var needs := HBoxContainer.new()
	needs.add_theme_constant_override("separation", 6)
	words.add_child(needs)
	for crop: StringName in recipe["wants"]:
		var held: int = barn.crops.get(crop, 0) if barn else 0
		var wanted: int = recipe["wants"][crop]
		needs.add_child(HudStyle.picture(Sprites.crop_stages(crop)[Plot.Stage.HARVESTED], CROP_SIZE))
		var amount := HudStyle.label("%d/%d " % [mini(held, wanted), wanted], 32)
		if held >= wanted:
			amount.add_theme_color_override("font_color", OrderPanel.ENOUGH)
		needs.add_child(amount)
	var pay := VBoxContainer.new()
	pay.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(pay)
	var gold := HBoxContainer.new()
	gold.add_child(HudStyle.coin(40))
	gold.add_child(HudStyle.label(str(recipe["gold"]), 36))
	pay.add_child(gold)
	pay.add_child(HudStyle.label(PlotSign.brief_time(int(recipe["seconds"])), 32))
	var cook := HudStyle.button("Cook", Vector2(170, 92), 38)
	cook.disabled = not Recipes.can_cook(id, barn)
	cook.pressed.connect(cook_pressed.emit.bind(id))
	row.add_child(cook)
	return card
