class_name StorePicker
extends CardTabs
## The Store menu: boosters for gold or brains, and packs of brains and gold for
## real money, see Payments. Seeds, buildings and land are sold in the shop on the farm,
## see ShopPicker.

signal booster_bought(id: StringName)
signal shortcut_bought(id: StringName)
signal collar_bought
## The player wants to pay real money for this. Google Play asks once more.
signal pack_wanted(id: StringName)

const BOOSTERS := "Boosters"
const SHORTCUTS := "Shortcuts"
const PAID_TABS: Array[String] = [PaidItems.BRAINS, PaidItems.GOLD]
## Why the packs can't be bought right now.
const NOT_NOW: Dictionary[Payments.State, String] = {
	Payments.State.NO_PLAY: "Packs can only be bought in the game from Google Play. This copy isn't from there.",
	Payments.State.ASKING: "Asking Google Play for the prices...",
	Payments.State.NO_ANSWER: "Google Play doesn't answer. Is your phone online?",
}

var _boosters: Boosters
var _shortcuts: Shortcuts
var _pets: Pets
var _paid: PaidItems
## Given by the farm.
var payments: Payments
var _inventory: Inventory
var _energy: Energy
var _level := 1
var _cards: Dictionary[StringName, PictureCard] = {}


func setup() -> void:
	add_bar()
	var cards: Array[PictureCard] = []
	for id in Boosters.ALL:
		cards.append(_make_card(id, Boosters.ALL[id]["title"], Boosters.picture.bind(id)))
	add_tab(BOOSTERS, cards)
	var buttons: Array[PictureCard] = []
	for id in Shortcuts.ALL:
		buttons.append(_make_card(id, Shortcuts.ALL[id]["title"], Shortcuts.picture.bind(id)))
		if id == Shortcuts.BUNDLE:
			buttons.back().use_two_lines()
	if Pets.ready_kinds() == Pets.KINDS:
		buttons.append(_make_card(Pets.COLLAR, Pets.COLLAR_TITLE, Pets.COLLAR_PICTURE))
	add_tab(SHORTCUTS, buttons)
	# The looks have no price yet, so they stay away for now.
	for tab in PAID_TABS:
		var paid: Array[PictureCard] = []
		for id in PaidItems.ALL:
			if PaidItems.ALL[id]["tab"] == tab:
				var card := _make_card(id, PaidItems.ALL[id]["title"], PaidItems.picture.bind(id))
				paid.append(card)
		add_tab(tab, paid)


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
		elif Unlocks.level_of(Pets.house_of(Pets.CAT)) > level:
			card.set_locked(Unlocks.level_of(Pets.house_of(Pets.CAT)))
		else:
			card.set_enabled(true)
			card.set_note("%d brains" % Pets.COLLAR_BRAINS)
			card.set_pale(inventory.brains < Pets.COLLAR_BRAINS)
	for id in PaidItems.ALL:
		if _cards.has(id):
			_cards[id].set_detail(PaidItems.holds(id))
			var price := payments.price(id)
			_cards[id].set_note(price if not price.is_empty() else "Google Play")
			_cards[id].set_pale(price.is_empty() or not paid.is_left(id))
	show_choice()


## Opens on this tab, and on something in it if `id` is given.
func show_on(tab: String, id: StringName = &"") -> void:
	show_tab(tab)
	if not id.is_empty():
		choose(id)


func show_choice() -> void:
	bar.say("")
	if chosen.is_empty() and payments and NOT_NOW.has(payments.state) and shows_packs():
		bar.explain(NOT_NOW[payments.state])
	elif chosen.is_empty() or _inventory == null:
		bar.explain("Tap something to see what it does.")
	elif PaidItems.ALL.has(chosen):
		_offer_pack()
	elif chosen == Pets.COLLAR:
		_offer_collar()
	elif Shortcuts.ALL.has(chosen):
		_offer_shortcut()
	else:
		_offer_booster()


func shows_packs() -> bool:
	return PAID_TABS.any(func(tab: String) -> bool: return _pages.has(tab) and _pages[tab].visible)


func _offer_pack() -> void:
	bar.say(PaidItems.text(chosen))
	var price := payments.price(chosen)
	if NOT_NOW.has(payments.state):
		bar.explain(NOT_NOW[payments.state])
	elif payments.is_pending(chosen):
		bar.explain("Your payment isn't through yet. The pack comes once it is.")
	elif not _paid.is_left(chosen):
		bar.explain("You had this one today. It is back tomorrow.")
	elif price.is_empty():
		bar.explain("This one isn't for sale right now.")
	elif payments.is_paying():
		bar.explain("Waiting for Google Play...")
	else:
		bar.offer_for_money(PaidItems.ALL[chosen]["title"], price)


func _offer_collar() -> void:
	bar.say("%s\nSoon also for %s with Google Play." % [Pets.COLLAR_TEXT, Pets.COLLAR_DOLLARS])
	if _pets.has_collar:
		bar.explain("This one is yours for good.")
	else:
		bar.offer(Pets.COLLAR_TITLE, Pets.COLLAR_BRAINS, _inventory.brains, true)


func _offer_shortcut() -> void:
	var about := Shortcuts.ALL[chosen]
	bar.say("%s\nSoon also for %s with Google Play." % [about["text"], about["dollars"]])
	if _shortcuts.has(chosen):
		bar.explain("This one is yours for good.")
	elif not _shortcuts.is_for_sale(chosen, _level):
		bar.explain("Only one is missing. Buy that one.")
	else:
		bar.offer(about["title"], _shortcuts.price(chosen), _inventory.brains, true)


func _offer_booster() -> void:
	var about := Boosters.ALL[chosen]
	bar.say(about["text"])
	if chosen == Boosters.ENERGY and _energy.amount == _energy.full:
		bar.explain("Your zombies already have all of their energy.")
	elif not _boosters.has_room(chosen):
		bar.explain("This one is on for %s already. Come back later." % PlotSign.brief_time(ceili(_boosters.seconds_left(chosen))))
	else:
		bar.offer(about["title"], _boosters.price(chosen, _level), _has(chosen), Boosters.in_brains(chosen))


func _has(id: StringName) -> int:
	return _inventory.brains if Boosters.in_brains(id) else _inventory.gold


func _buy(id: StringName) -> void:
	if Boosters.ALL.has(id):
		booster_bought.emit(id)
	elif Shortcuts.ALL.has(id):
		shortcut_bought.emit(id)
	elif id == Pets.COLLAR and not _pets.has_collar:
		collar_bought.emit()
	elif PaidItems.ALL.has(id) and _paid.is_left(id):
		pack_wanted.emit(id)


func _make_card(id: StringName, title: String, texture: Variant) -> PictureCard:
	var card := PictureCard.new(title, texture)
	make_choice(id, card)
	_cards[id] = card
	return card
