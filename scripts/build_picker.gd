class_name BuildPicker
extends VBoxContainer
## The Building menu: tabs with cards for everything the player can place.

signal build_pressed(id: StringName)

const PLOT := &"plot"
const BARN := &"barn"
const TABS: Dictionary[String, Array] = {
	"Farm": [PLOT, BARN, &"farmhouse", &"silo", &"well"],
	"Fences": [&"fence", &"corner", &"gate"],
	"Plants": [&"flowers", &"bush", &"oak_tree", &"dead_tree"],
	"Decor": [&"scarecrow", &"hay_bale", &"sign", &"rock"],
}
const TAB_SIZE := Vector2(238, 80)
## Two rows of cards, so the tabs stay put when a page has only one.
const PAGE_HEIGHT := 318.0

var _cards: Dictionary[StringName, PictureCard] = {}
var _pages: Dictionary[String, Control] = {}


func _init() -> void:
	add_theme_constant_override("separation", 20)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", SeedPicker.GAP)
	add_child(tabs)
	var group := ButtonGroup.new()
	for tab in TABS:
		var button := _make_tab(tab)
		button.button_group = group
		tabs.add_child(button)
		var page := GridContainer.new()
		page.columns = 3
		page.custom_minimum_size.y = PAGE_HEIGHT
		page.add_theme_constant_override("h_separation", SeedPicker.GAP)
		page.add_theme_constant_override("v_separation", SeedPicker.GAP)
		for id: StringName in TABS[tab]:
			page.add_child(_make_card(id))
		page.visible = _pages.is_empty()
		button.set_pressed_no_signal(page.visible)
		_pages[tab] = page
		add_child(page)


static func title(id: StringName) -> String:
	match id:
		PLOT:
			return "Plot"
		BARN:
			return "Barn"
	return Structure.title(id)


## Greys out what can't be placed right now.
func refresh(has_room: bool, has_barn: bool) -> void:
	for id in _cards:
		_cards[id].set_enabled(has_room and not (id == BARN and has_barn))
	_cards[BARN].text = "Barn built" if has_barn else "Barn"


func _make_card(id: StringName) -> PictureCard:
	var texture: Texture2D
	match id:
		PLOT:
			texture = Plot.SOIL
		BARN:
			texture = Barn.TEXTURE
		_:
			texture = Structure.texture(id)
	var card := PictureCard.new(title(id), texture)
	card.pressed.connect(build_pressed.emit.bind(id))
	_cards[id] = card
	return card


func _make_tab(tab: String) -> Button:
	var button := Button.new()
	button.text = tab
	button.custom_minimum_size = TAB_SIZE
	button.toggle_mode = true
	button.focus_mode = FOCUS_NONE
	button.add_theme_font_size_override("font_size", 36)
	HudStyle.color_text(button)
	for style_name in ["normal", "hover"]:
		button.add_theme_stylebox_override(style_name, HudStyle.box(HudStyle.PANEL, HudStyle.BORDER, 4))
	for style_name in ["pressed", "hover_pressed"]:
		button.add_theme_stylebox_override(style_name, HudStyle.box(HudStyle.SELECTED, HudStyle.TEXT, 6))
	button.pressed.connect(func() -> void:
		for other in _pages:
			_pages[other].visible = other == tab)
	return button
