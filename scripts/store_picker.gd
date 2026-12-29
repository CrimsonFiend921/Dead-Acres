class_name StorePicker
extends CardTabs
## The Store menu: seeds and everything for the farm that costs gold. What the
## player buys waits in the Seeds or Building menu.

signal buy_pressed(id: StringName)
signal land_pressed
signal packs_changed

const SEEDS := "Seeds"
const LAND_TAB := "Farm"
const PETS_TAB := "Decor"
## How many seed packs one tap can buy.
const PACKS: Array[int] = [1, 5, 10]

## Chosen on the last card of the seeds.
var packs := PACKS[0]

var _cards: Dictionary[StringName, PictureCard] = {}
var _packs := PictureCard.new("Packs", SeedPicker.packet(Prices.FREE_SEED))
var _land := PictureCard.new("More land", preload("res://assets/sprites/terrain/grass_tile.png"))


## `crops` maps a crop id to its display name.
func setup(crops: Dictionary[StringName, String]) -> void:
	var seeds: Array[PictureCard] = []
	for id in crops:
		if Prices.SEED_PACKS.has(id) and Seasons.sells(id):
			seeds.append(_make_card(id, crops[id], SeedPicker.packet(id)))
	_packs.pressed.connect(func() -> void:
		packs = PACKS[(PACKS.find(packs) + 1) % PACKS.size()]
		packs_changed.emit())
	seeds.append(_packs)
	add_tab(SEEDS, seeds)
	for tab in BuildPicker.TABS:
		var cards: Array[PictureCard] = []
		if tab == LAND_TAB:
			_land.pressed.connect(land_pressed.emit)
			cards.append(_land)
		for id: StringName in BuildPicker.TABS[tab]:
			if Prices.STRUCTURES.has(id) and Holidays.sells(id):
				cards.append(_make_card(id, Structure.title(id), Structure.texture(id)))
		if tab == PETS_TAB:
			cards.append(_make_card(Prices.DOG, "Farm dog", preload("res://assets/sprites/farmer/dog_bark.png")))
		add_tab(tab, cards)


## How many packs of `id` the next tap buys.
func packs_of(id: StringName) -> int:
	return packs if Prices.SEED_PACKS.has(id) else 1


## Opens the tab that sells `id`.
func show_item(id: StringName) -> void:
	show_tab(SEEDS)
	for tab in BuildPicker.TABS:
		if id in BuildPicker.TABS[tab]:
			show_tab(tab)


## Shows how many the player owns, and greys out what costs too much.
## `land_price` is what the next farm size costs, or 0 if there is none.
func refresh(inventory: Inventory, level: int, land_price: int) -> void:
	for id in _cards:
		var card := _cards[id]
		if Prices.PETS.has(id) and inventory.amount(id) > 0:
			card.set_note("Yours")
			card.set_enabled(false)
			continue
		card.set_badge(inventory.amount(id))
		if Unlocks.level_of(id) > level:
			card.set_locked(Unlocks.level_of(id))
			continue
		var bought := packs_of(id)
		var count := Prices.pack_size(id) * bought
		card.set_price(Prices.in_store(id) * bought, "" if count == 1 else ("%d for" if bought == 1 else "x%d") % count)
		card.set_enabled(inventory.can_buy(id, bought))
	_packs.set_note("%d at a time" % packs)
	if land_price > 0:
		_land.set_price(land_price)
	else:
		_land.set_note("Biggest size")
	_land.set_enabled(land_price > 0 and inventory.gold >= land_price)


func _make_card(id: StringName, title: String, texture: Texture2D) -> PictureCard:
	var card := PictureCard.new(title, texture)
	card.pressed.connect(buy_pressed.emit.bind(id))
	_cards[id] = card
	return card


func spot(id: StringName) -> Vector2:
	return spot_of(_cards[id])
