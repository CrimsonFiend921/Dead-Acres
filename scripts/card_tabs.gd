class_name CardTabs
extends VBoxContainer
## Tabs with a page of picture cards under each, for the bottom menu.

const WIDTH := 1008.0
const TAB_HEIGHT := 80.0
const COLUMNS := 3
const GAP := 18
## This many rows fit, and the rest scrolls. Every page is this tall, so that
## the tabs stay put.
const MOST_ROWS := 3
const ROW_HEIGHT := PictureCard.CARD_SIZE.y + GAP
const PAGE_HEIGHT := ROW_HEIGHT * MOST_ROWS - GAP
## How far the next row looks out from under the third one, to show that there is more.
const PEEK := 62.0

## Whether the pages are a bit taller for that. Set it before adding any.
var peeks := false
## For menus that sell things, see add_bar(). The card chosen last, or empty.
var chosen: StringName = &""
var bar: BuyBar

var _tabs := HBoxContainer.new()
var _group := ButtonGroup.new()
var _buttons: Dictionary[String, Button] = {}
var _pages: Dictionary[String, Control] = {}
var _choices: Dictionary[StringName, PictureCard] = {}
var _choice := ButtonGroup.new()


func _init() -> void:
	custom_minimum_size.x = WIDTH
	add_theme_constant_override("separation", 20)
	_tabs.add_theme_constant_override("separation", GAP)
	add_child(_tabs)


## Rows of cards. A last row that isn't full sits in the middle.
static func rows_of_cards() -> HFlowContainer:
	var rows := HFlowContainer.new()
	rows.custom_minimum_size.x = WIDTH
	rows.last_wrap_alignment = FlowContainer.LAST_WRAP_ALIGNMENT_CENTER
	rows.add_theme_constant_override("h_separation", GAP)
	rows.add_theme_constant_override("v_separation", GAP)
	return rows


## Adds a tab with cards. `scrolls` is for a page that gets more of them later.
func add_tab(tab: String, cards: Array[PictureCard], scrolls := false) -> void:
	var page := rows_of_cards()
	for card in cards:
		page.add_child(card)
	var rows := ceili(float(cards.size()) / COLUMNS)
	if rows <= MOST_ROWS and not scrolls:
		add_page(tab, page)
		return
	for card in cards:
		# Lets a drag that starts on a card reach the list.
		card.mouse_filter = MOUSE_FILTER_PASS
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = 20
	scroll.add_child(page)
	add_page(tab, scroll)


## Adds a tab with anything in it. The first one starts out open.
func add_page(tab: String, page: Control) -> void:
	var button := _make_button(tab)
	_buttons[tab] = button
	_tabs.add_child(button)
	# The more tabs, the narrower they get.
	var room := (WIDTH + GAP) / _buttons.size() - GAP - 26.0
	for name in _buttons:
		_buttons[name].add_theme_font_size_override("font_size", HudStyle.fitting_size(name, 36, minf(room, 165.0)))
	_pages[tab] = page
	page.custom_minimum_size.y = PAGE_HEIGHT + (PEEK if peeks else 0.0)
	add_child(page)
	if bar:
		move_child(bar, -1)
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
	add_child(bar)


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
	show_choice()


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
	for style_name in ["normal", "hover"]:
		button.add_theme_stylebox_override(style_name, HudStyle.box(HudStyle.PANEL, HudStyle.BORDER, 4))
	for style_name in ["pressed", "hover_pressed"]:
		button.add_theme_stylebox_override(style_name, HudStyle.box(HudStyle.SELECTED, HudStyle.TEXT, 6))
	button.pressed.connect(show_tab.bind(tab))
	return button
