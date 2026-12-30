class_name StorePicker
extends CardTabs
## The Store menu: boosters for gold or brains, and what will be for sale for
## real money later. Seeds, buildings and land are sold in the shop on the farm,
## see ShopPicker.

signal booster_bought(id: StringName)

const BOOSTERS := "Boosters"
## Room for two lines about what is chosen.
const ABOUT_HEIGHT := 88.0
const SOON := "Coming soon. It can't be bought yet."

var _boosters: Boosters
var _inventory: Inventory
var _energy: Energy
var _level := 1
var _cards: Dictionary[StringName, PictureCard] = {}
var _about := HudStyle.paragraph("", 32, WIDTH)


func setup() -> void:
	add_bar()
	_about.custom_minimum_size.y = ABOUT_HEIGHT
	_about.max_lines_visible = 2
	_about.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_about)
	var cards: Array[PictureCard] = []
	for id in Boosters.ALL:
		cards.append(_make_card(id, Boosters.ALL[id]["title"], Boosters.picture.bind(id)))
	add_tab(BOOSTERS, cards)
	for tab: String in [PaidItems.LOOKS, PaidItems.BRAINS, PaidItems.GOLD]:
		var paid: Array[PictureCard] = []
		for id in PaidItems.ALL:
			if PaidItems.ALL[id]["tab"] == tab:
				var card := _make_card(id, PaidItems.ALL[id]["title"], PaidItems.picture.bind(id))
				card.set_note("Soon")
				paid.append(card)
		add_tab(tab, paid)
	# Two rows of cards are enough here.
	for page: Control in _pages.values():
		page.custom_minimum_size.y = 2 * ROW_HEIGHT - GAP


func refresh(boosters: Boosters, inventory: Inventory, energy: Energy, level: int) -> void:
	_boosters = boosters
	_inventory = inventory
	_energy = energy
	_level = level
	for id in Boosters.ALL:
		var card := _cards[id]
		var price := Boosters.price(id, level)
		if Boosters.in_brains(id):
			card.set_note("%d brains" % price)
		else:
			card.set_price(price)
		card.set_pale(_has(id) < price)
	show_choice()


func show_choice() -> void:
	# Stays right above the Buy button.
	move_child(_about, -2)
	_say("")
	if chosen.is_empty() or _inventory == null:
		bar.explain("Tap something to see what it does.")
	elif PaidItems.ALL.has(chosen):
		_say(PaidItems.ALL[chosen]["text"])
		bar.explain(SOON)
	else:
		_offer_booster()


func _offer_booster() -> void:
	var about := Boosters.ALL[chosen]
	_say(about["text"])
	if chosen == Boosters.ENERGY and _energy.amount == _energy.full:
		bar.explain("Your zombies already have all of their energy.")
	elif not _boosters.has_room(chosen):
		bar.explain("This one is on for %s already. Come back later." % PlotSign.brief_time(ceili(_boosters.seconds_left(chosen))))
	else:
		bar.offer(about["title"], Boosters.price(chosen, _level), _has(chosen), Boosters.in_brains(chosen))


func _has(id: StringName) -> int:
	return _inventory.brains if Boosters.in_brains(id) else _inventory.gold


func _say(words: String) -> void:
	_about.text = words
	_about.add_theme_font_size_override("font_size", HudStyle.fitting_size(words, 32, WIDTH * 1.75))


## Nothing for real money ever gets here while payments aren't connected.
func _buy(id: StringName) -> void:
	if Boosters.ALL.has(id):
		booster_bought.emit(id)


func _make_card(id: StringName, title: String, texture: Variant) -> PictureCard:
	var card := PictureCard.new(title, texture)
	make_choice(id, card)
	_cards[id] = card
	return card
