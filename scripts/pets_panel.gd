class_name PetsPanel
extends Dialog
## The dog and the cat: what each does in an invasion, who goes along, and training.

signal go_pressed(kind: StringName)
signal train_pressed(kind: StringName)
signal shop_pressed(kind: StringName)
signal collar_pressed

const WIDTH := 860.0
const PICTURE_SIZE := Vector2(190, 170)
const HALF := Vector2(404, 116)

var _names: Dictionary[StringName, Label] = {}
var _effects: Dictionary[StringName, Label] = {}
var _pictures: Dictionary[StringName, TextureRect] = {}
var _go: Dictionary[StringName, Button] = {}
## Whether each of them fights along.
var _switches: Dictionary[StringName, Button] = {}
var _train: Dictionary[StringName, Button] = {}
var _cards: Dictionary[StringName, Control] = {}
var _about := HudStyle.paragraph("", 32, WIDTH)
var _collar := HudStyle.button("Get the double collar", Vector2(WIDTH, 100), 36)


func _init() -> void:
	super("Pets")
	rows.add_child(_about)
	for kind in Pets.KINDS:
		_cards[kind] = _make_card(kind)
		rows.add_child(_cards[kind])
	_collar.icon = Pets.COLLAR_PICTURE
	_collar.expand_icon = true
	_collar.pressed.connect(func() -> void:
		dismiss()
		collar_pressed.emit())
	rows.add_child(_collar)


func open(pets: Pets, inventory: Inventory, level: int) -> void:
	refresh(pets, inventory, level)
	popup()


func refresh(pets: Pets, inventory: Inventory, level: int) -> void:
	var has_both := Pets.KINDS.all(func(kind: StringName) -> bool: return inventory.amount(kind) > 0)
	_about.text = "Pets never get hurt. They fight for a while, and then they take a nap."
	if pets.has_collar:
		_about.text += "\nWith the double collar both can come along."
	elif Pets.is_ready(Pets.CAT):
		_about.text += "\nOne of them can come along to an invasion."
	_collar.visible = has_both and not pets.has_collar
	for kind in Pets.KINDS:
		var is_here := inventory.amount(kind) > 0
		_cards[kind].visible = Pets.is_ready(kind)
		_pictures[kind].texture = Pets.portrait(pets.looks[kind])
		_names[kind].text = "%s, level %d" % [Pets.LOOKS[pets.looks[kind]]["title"], pets.levels[kind]]
		_effects[kind].text = Pets.effect_text(kind, pets.levels[kind])
		var luck := Pets.luck_text(pets.looks[kind])
		if not luck.is_empty():
			_effects[kind].text += "\n" + luck
		if is_here and pets.next_house_level(kind) > 0:
			_effects[kind].text += "\nAt level %d its house gets a better look." % pets.next_house_level(kind)
		_go[kind].visible = not is_here
		_go[kind].text = "Get a dog house" if kind == Pets.DOG else "Get a cat house"
		_go[kind].add_theme_font_size_override("font_size", HudStyle.fitting_size(_go[kind].text, 34, HALF.x - 50.0))
		_go[kind].disabled = Unlocks.level_of(Pets.house_of(kind)) > level
		if _go[kind].disabled:
			_go[kind].text = "Level %d" % Unlocks.level_of(Pets.house_of(kind))
		_switches[kind].visible = is_here
		SettingsPanel.show_switch(_switches[kind], "Fights in invasions", kind in pets.going)
		var price := pets.training_price(kind)
		_train[kind].visible = is_here
		_train[kind].disabled = price == 0 or not inventory.has_unlimited_gold and inventory.gold < price
		_train[kind].text = "Fully trained" if price == 0 else "Train to level %d\nfor %s gold" % [pets.levels[kind] + 1, HudStyle.number(price)]


func _make_card(kind: StringName) -> Control:
	var card := PanelContainer.new()
	var style := HudStyle.box(HudStyle.PANEL, HudStyle.BORDER, 5)
	style.set_content_margin_all(20)
	card.add_theme_stylebox_override("panel", style)
	var parts := VBoxContainer.new()
	parts.add_theme_constant_override("separation", 16)
	card.add_child(parts)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 20)
	parts.add_child(top)
	_pictures[kind] = HudStyle.picture(null, PICTURE_SIZE)
	top.add_child(_pictures[kind])
	var words := VBoxContainer.new()
	words.size_flags_horizontal = SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_child(words)
	_names[kind] = HudStyle.label("", 40)
	words.add_child(_names[kind])
	_effects[kind] = HudStyle.label("", 31)
	_effects[kind].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(_effects[kind])
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	parts.add_child(buttons)
	_go[kind] = HudStyle.button("", HALF, 34, HudStyle.PANEL)
	_go[kind].name = "Go_%s" % kind
	_go[kind].pressed.connect(func() -> void:
		dismiss()
		shop_pressed.emit(kind))
	_switches[kind] = SettingsPanel.make_switch("", HALF)
	_switches[kind].name = "Switch_%s" % kind
	_switches[kind].pressed.connect(func() -> void: go_pressed.emit(kind))
	_train[kind] = HudStyle.button("", HALF, 32)
	_train[kind].name = "Train_%s" % kind
	_train[kind].pressed.connect(func() -> void: train_pressed.emit(kind))
	buttons.add_child(_go[kind])
	buttons.add_child(_switches[kind])
	buttons.add_child(_train[kind])
	return card
