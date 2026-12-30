class_name StorePicker
extends CardTabs
## The Store menu: boosters for gold or brains, and what will be for sale for
## real money later. Seeds, buildings and land are sold in the shop on the farm,
## see ShopPicker.

signal booster_bought(id: StringName)
signal shortcut_bought(id: StringName)
signal collar_bought

const BOOSTERS := "Boosters"
const SHORTCUTS := "Shortcuts"
## Room for two lines about what is chosen.
const ABOUT_HEIGHT := 88.0
const SOON := "Coming soon. It can't be bought yet."

var _boosters: Boosters
var _shortcuts: Shortcuts
var _pets: Pets
var _paid: PaidItems
var _inventory: Inventory
var _energy: Energy
var _level := 1
var _cards: Dictionary[StringName, PictureCard] = {}
var _about := HudStyle.paragraph("", 32, WIDTH)


func setup(with_paid := PaidItems.can_be_bought()) -> void:
	add_bar()
	_about.custom_minimum_size.y = ABOUT_HEIGHT
	_about.max_lines_visible = 2
	_about.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_about)
	var cards: Array[PictureCard] = []
	for id in Boosters.ALL:
		cards.append(_make_card(id, Boosters.ALL[id]["title"], Boosters.picture.bind(id)))
	add_tab(BOOSTERS, cards)
	var buttons: Array[PictureCard] = []
	for id in Shortcuts.ALL:
		buttons.append(_make_card(id, Shortcuts.ALL[id]["title"], Shortcuts.picture.bind(id)))
	if Pets.ready_kinds() == Pets.KINDS:
		buttons.append(_make_card(Pets.COLLAR, Pets.COLLAR_TITLE, Pets.COLLAR_PICTURE))
	add_tab(SHORTCUTS, buttons)
	# Tabs with nothing to buy yet would only be in the way.
	for tab: String in [PaidItems.LOOKS, PaidItems.BRAINS, PaidItems.GOLD] if with_paid else []:
		var paid: Array[PictureCard] = []
		for id in PaidItems.ALL:
			if PaidItems.ALL[id]["tab"] == tab:
				var card := _make_card(id, PaidItems.ALL[id]["title"], PaidItems.picture.bind(id))
				card.set_note(PaidItems.ALL[id].get("dollars", "Soon"))
				paid.append(card)
		add_tab(tab, paid)
	# Two rows of cards are enough here.
	for page: Control in _pages.values():
		page.custom_minimum_size.y = 2 * ROW_HEIGHT - GAP


func refresh(boosters: Boosters, inventory: Inventory, energy: Energy, shortcuts: Shortcuts, paid: PaidItems, pets: Pets, level: int) -> void:
	_paid = paid
	_pets = pets
	_shortcuts = shortcuts
	_boosters = boosters
	_inventory = inventory
	_energy = energy
	_level = level
	for id in Boosters.ALL:
		var card := _cards[id]
		var price := boosters.price(id, level)
		if Boosters.in_brains(id):
			card.set_note("%d brains" % price)
		else:
			card.set_price(price)
		card.set_pale(_has(id) < price)
	for id in Shortcuts.ALL:
		var card := _cards[id]
		if shortcuts.has(id):
			card.set_note("Yours")
			card.set_pale(false)
		elif Shortcuts.level_of(id) > level:
			card.set_locked(Shortcuts.level_of(id))
		else:
			card.set_enabled(true)
			card.set_note("%s brains" % HudStyle.number(shortcuts.price(id)))
			card.set_pale(inventory.brains < shortcuts.price(id))
	if _cards.has(Pets.COLLAR):
		var card := _cards[Pets.COLLAR]
		if pets.has_collar:
			card.set_note("Yours")
			card.set_pale(false)
		elif Unlocks.level_of(Pets.CAT) > level:
			card.set_locked(Unlocks.level_of(Pets.CAT))
		else:
			card.set_enabled(true)
			card.set_note("%d brains" % Pets.COLLAR_BRAINS)
			card.set_pale(inventory.brains < Pets.COLLAR_BRAINS)
	show_choice()


func show_choice() -> void:
	# Stays right above the Buy button.
	move_child(_about, -2)
	_say("")
	if chosen.is_empty() or _inventory == null:
		bar.explain("Tap something to see what it does.")
	elif PaidItems.ALL.has(chosen):
		_say(PaidItems.text(chosen))
		bar.explain(SOON if _paid.is_left(chosen) else "You had this one today. It is back tomorrow.")
	elif chosen == Pets.COLLAR:
		_offer_collar()
	elif Shortcuts.ALL.has(chosen):
		_offer_shortcut()
	else:
		_offer_booster()


func _offer_collar() -> void:
	_say("%s\nSoon also for %s with Google Play." % [Pets.COLLAR_TEXT, Pets.COLLAR_DOLLARS])
	if _pets.has_collar:
		bar.explain("This one is yours for good.")
	else:
		bar.offer(Pets.COLLAR_TITLE, Pets.COLLAR_BRAINS, _inventory.brains, true)


func _offer_shortcut() -> void:
	var about := Shortcuts.ALL[chosen]
	_say("%s\nSoon also for %s with Google Play." % [about["text"], about["dollars"]])
	if _shortcuts.has(chosen):
		bar.explain("This one is yours for good.")
	elif not _shortcuts.is_for_sale(chosen, _level):
		bar.explain("Only one is missing. Buy that one.")
	else:
		bar.offer(about["title"], _shortcuts.price(chosen), _inventory.brains, true)


func _offer_booster() -> void:
	var about := Boosters.ALL[chosen]
	_say(about["text"])
	if chosen == Boosters.ENERGY and _energy.amount == _energy.full:
		bar.explain("Your zombies already have all of their energy.")
	elif not _boosters.has_room(chosen):
		bar.explain("This one is on for %s already. Come back later." % PlotSign.brief_time(ceili(_boosters.seconds_left(chosen))))
	else:
		bar.offer(about["title"], _boosters.price(chosen, _level), _has(chosen), Boosters.in_brains(chosen))


func _has(id: StringName) -> int:
	return _inventory.brains if Boosters.in_brains(id) else _inventory.gold


func _say(words: String) -> void:
	_about.text = words
	_about.add_theme_font_size_override("font_size", HudStyle.fitting_size(words, 32, WIDTH * 1.75))


## Nothing for real money ever gets here while payments aren't connected.
func _buy(id: StringName) -> void:
	if Boosters.ALL.has(id):
		booster_bought.emit(id)
	elif Shortcuts.ALL.has(id):
		shortcut_bought.emit(id)
	elif id == Pets.COLLAR and not _pets.has_collar:
		collar_bought.emit()


func _make_card(id: StringName, title: String, texture: Variant) -> PictureCard:
	var card := PictureCard.new(title, texture)
	make_choice(id, card)
	_cards[id] = card
	return card
