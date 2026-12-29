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

## Two rows of seeds and the edge of the next one.
const SEEDS_HEIGHT := CardTabs.PAGE_HEIGHT - 116.0

## Chosen with the button under the seeds.
var packs := PACKS[0]

var _cards: Dictionary[StringName, PictureCard] = {}
var _packs := HudStyle.button("", Vector2(780, 92), 34, HudStyle.SELECTED)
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
	var rows := CardTabs.rows_of_cards()
	for card in seeds:
		card.mouse_filter = MOUSE_FILTER_PASS
		rows.add_child(card)
	# The button under the seeds stays in sight.
	var list := ScrollContainer.new()
	list.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	list.scroll_deadzone = 20
	list.custom_minimum_size.y = SEEDS_HEIGHT
	list.add_child(rows)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 28)
	page.add_child(list)
	_packs.size_flags_horizontal = SIZE_SHRINK_CENTER
	page.add_child(_packs)
	add_page(SEEDS, page)
	for tab in BuildPicker.TABS:
		var cards: Array[PictureCard] = []
		if tab == LAND_TAB:
			_land.pressed.connect(land_pressed.emit)
			cards.append(_land)
			cards.append(_make_card(CropCare.ZOMB_GRO, CropCare.ZOMB_GRO_TITLE, CropCare.BAG))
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
	show_tab(LAND_TAB if Prices.SUPPLIES.has(id) else SEEDS)
	for tab in BuildPicker.TABS:
		if id in BuildPicker.TABS[tab]:
			show_tab(tab)


## Shows how many the player owns, and greys out what costs too much.
## `land_price` is what the next farm size costs, or 0 if there is none.
func refresh(inventory: Inventory, level: int, land_price: int, land_level: int) -> void:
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
	_packs.text = "Buy %d at a time. Tap to change" % packs
	if land_price > 0:
		_land.set_price(land_price)
	else:
		_land.set_note("Biggest size")
	_land.set_enabled(land_price > 0 and inventory.gold >= land_price)
	if land_price > 0 and land_level > level:
		_land.set_locked(land_level)


func _make_card(id: StringName, title: String, texture: Texture2D) -> PictureCard:
	var card := PictureCard.new(title, texture)
	card.pressed.connect(buy_pressed.emit.bind(id))
	_cards[id] = card
	return card


func spot(id: StringName) -> Rect2:
	return spot_of(_cards[id])
