class_name CardTabs
extends BoxContainer
## Tabs with a page of picture cards under each, for the menus. On a phone on its
## side the tabs stand to the left of the pages.

## Three cards beside each other, on a phone held upright.
const WIDTH := 916.0
const TAB_HEIGHT := 82.0
## Beside the pages.
const TAB_WIDTH := 206.0
const COLUMNS := 3
const GAP := 14
const SPACE := 18
## The name over the pieces of a set.
const SET_NAME_HEIGHT := 60.0
const ROW_HEIGHT := PictureCard.CARD_SIZE.y + GAP
## The most a page takes on a phone held upright: two rows and the top of the next one,
## to show that there is more.
const TALLEST := 790.0

## For menus that sell things, see add_bar(). The card chosen last, or empty.
var chosen: StringName = &""
var bar: BuyBar

var _tabs := BoxContainer.new()
## The pages, and the bar under them.
var _body := VBoxContainer.new()
var _group := ButtonGroup.new()
var _buttons: Dictionary[String, Button] = {}
var _pages: Dictionary[String, Control] = {}
var _choices: Dictionary[StringName, PictureCard] = {}
var _choice := ButtonGroup.new()
var _set_names: Dictionary[StringName, Label] = {}


func _init() -> void:
	vertical = true
	custom_minimum_size.x = WIDTH
	add_theme_constant_override("separation", SPACE)
	_tabs.add_theme_constant_override("separation", GAP)
	add_child(_tabs)
	_body.size_flags_horizontal = SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", SPACE)
	add_child(_body)


## Rows of cards. A last row that isn't full sits in the middle.
static func rows_of_cards() -> HFlowContainer:
	var rows := HFlowContainer.new()
	rows.custom_minimum_size.x = WIDTH
	rows.last_wrap_alignment = FlowContainer.LAST_WRAP_ALIGNMENT_CENTER
	rows.add_theme_constant_override("h_separation", GAP)
	rows.add_theme_constant_override("v_separation", GAP)
	return rows


## A list that scrolls without showing a bar.
static func make_scroll(content: Control) -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.scroll_deadzone = 20
	scroll.add_child(content)
	return scroll


## How many cards fit beside each other.
static func across(width: float) -> int:
	return maxi(1, floori((width + GAP) / (PictureCard.CARD_SIZE.x + GAP)))


static func width_of(cards: int) -> float:
	return cards * (PictureCard.CARD_SIZE.x + GAP) - GAP


static func height_of(rows: Node, columns: int) -> float:
	var height := 0.0
	var in_row := 0
	for child: Control in rows.get_children():
		if not child.visible:
			continue
		if child is Label:
			height += SET_NAME_HEIGHT + GAP
			in_row = 0
			continue
		if in_row == 0:
			height += ROW_HEIGHT
		in_row = (in_row + 1) % columns
	return maxf(height, ROW_HEIGHT) - GAP


## Lays everything out for this much room.
func fit(room: Vector2, is_wide: bool) -> void:
	vertical = not is_wide
	_tabs.vertical = is_wide
	_tabs.custom_minimum_size.x = TAB_WIDTH if is_wide else 0.0
	var columns := across(room.x - TAB_WIDTH - SPACE) if is_wide else COLUMNS
	var width := width_of(columns)
	custom_minimum_size.x = width + (TAB_WIDTH + SPACE if is_wide else 0.0)
	var tallest := room.y - (0.0 if is_wide else TAB_HEIGHT + SPACE)
	if bar:
		bar.fit(width)
		show_choice()
		tallest -= BuyBar.HEIGHT + SPACE
	var needed := 0.0
	for page: Control in _pages.values():
		var rows := page.get_child(0) as HFlowContainer if page is ScrollContainer else null
		if rows:
			rows.custom_minimum_size.x = width
			for set_name: Label in _set_names.values():
				set_name.custom_minimum_size.x = width
		page.custom_minimum_size.y = 0.0
		needed = maxf(needed, height_of(rows, columns) if rows else page.get_combined_minimum_size().y)
	for page: Control in _pages.values():
		page.custom_minimum_size.y = minf(needed, tallest if is_wide else minf(tallest, TALLEST))
	_fit_tabs(width)


func _fit_tabs(width: float) -> void:
	# The more tabs, the narrower they get.
	var shown := _buttons.values().filter(func(button: Button) -> bool: return button.visible).size()
	var room := TAB_WIDTH if _tabs.vertical else (width + GAP) / shown - GAP
	for tab in _buttons:
		_buttons[tab].add_theme_font_size_override("font_size", HudStyle.fitting_size(tab, 36, minf(room - 32.0, 165.0)))


## Adds a tab with cards, which scroll when they are more than fit.
func add_tab(tab: String, cards: Array[PictureCard]) -> void:
	var rows := rows_of_cards()
	for card in cards:
		# Lets a drag that starts on a card reach the list.
		card.mouse_filter = MOUSE_FILTER_PASS
		rows.add_child(card)
	add_page(tab, make_scroll(rows))


## Adds the tab with the sets of decorations. `ids` are the pieces on the cards, and each
## set starts with its name.
func add_sets(cards: Array[PictureCard], ids: Array) -> void:
	add_tab(DecorSets.TAB, cards)
	for i in ids.size():
		var of_set := DecorSets.set_of(ids[i])
		if _set_names.has(of_set):
			continue
		var set_name := HudStyle.label(DecorSets.title(of_set), 40)
		set_name.custom_minimum_size = Vector2(WIDTH, SET_NAME_HEIGHT)
		set_name.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		set_name.add_theme_color_override("font_color", HudStyle.CARD)
		HudStyle.outline(set_name, 10)
		_set_names[of_set] = set_name
		var rows := cards[i].get_parent()
		rows.add_child(set_name)
		rows.move_child(set_name, cards[i].get_index())


## The name of a set is a secret until its level, see Secret.
func show_set_names(level: int) -> void:
	for of_set in _set_names:
		_set_names[of_set].visible = not Secret.is_hidden(of_set, level)


## Adds a tab with anything in it. The first one starts out open.
func add_page(tab: String, page: Control) -> void:
	var button := _make_button(tab)
	_buttons[tab] = button
	_tabs.add_child(button)
	_fit_tabs(WIDTH)
	_pages[tab] = page
	_body.add_child(page)
	if bar:
		_body.move_child(bar, -1)
	if _pages.size() == 1:
		show_tab(tab)
	else:
		page.hide()


## Puts a row with a Buy button under the pages.
func add_bar() -> void:
	bar = BuyBar.new()
	bar.pressed.connect(func() -> void:
		if not chosen.is_empty():
			_buy(chosen))
	_body.add_child(bar)


## A tap on this card chooses `id`, and the Buy button buys it.
func make_choice(id: StringName, card: PictureCard) -> void:
	_choices[id] = card
	card.toggle_mode = true
	card.button_group = _choice
	card.pressed.connect(choose.bind(id))


func choose(id: StringName) -> void:
	chosen = id
	for other in _choices:
		_choices[other].set_pressed_no_signal(other == id)
	if _choices.has(id):
		_bring_into_view.call_deferred(_choices[id])
	show_choice()


## Scrolls to a card that is mostly out of sight.
func _bring_into_view(card: Control) -> void:
	var scroll := card.get_parent().get_parent() as ScrollContainer if card.is_visible_in_tree() else null
	if scroll and not scroll.get_global_rect().encloses(card.get_global_rect().grow(-40.0)):
		scroll.ensure_control_visible(card)


## Shows the chosen thing and its price next to the Buy button. Every menu that
## sells things has its own.
func show_choice() -> void:
	pass


func _buy(_id: StringName) -> void:
	pass


## Where to tap to buy this: its card, and then the Buy button.
func spot_to_buy(id: StringName) -> Rect2:
	return bar.spot() if chosen == id else spot_of(_choices[id])


## Where to tap for this card: the card itself, or its tab while another is open.
func spot_of(card: Control) -> Rect2:
	if card.is_visible_in_tree():
		_bring_into_view(card)
		return card.get_global_rect().grow(-20)
	for tab in _pages:
		if _pages[tab].is_ancestor_of(card):
			return _buttons[tab].get_global_rect().grow(-10)
	return Pointer.NOWHERE


func show_tab(tab: String) -> void:
	_buttons[tab].button_pressed = true
	for other in _pages:
		_pages[other].visible = other == tab
	if bar:
		choose(&"")


func _make_button(tab: String) -> Button:
	var button := Button.new()
	button.text = tab
	button.custom_minimum_size.y = TAB_HEIGHT
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	button.toggle_mode = true
	button.button_group = _group
	button.focus_mode = FOCUS_NONE
	HudStyle.color_text(button)
	for color_name in ["font_color", "font_hover_color"]:
		button.add_theme_color_override(color_name, HudStyle.CARD)
	for style_name in ["normal", "hover", "pressed", "hover_pressed"]:
		button.add_theme_stylebox_override(style_name, Stall.box(&"tab_open" if "pressed" in style_name else &"tab"))
	button.pressed.connect(show_tab.bind(tab))
	return button
