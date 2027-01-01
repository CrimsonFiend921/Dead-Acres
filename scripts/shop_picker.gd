class_name ShopPicker
extends CardTabs
## What the shop on the farm sells: seeds and everything for the farm that costs gold. A tap
## chooses something, and the Buy button buys it. It then waits in the Seeds or
## Building menu.

signal buy_pressed(id: StringName)
signal packs_changed

const SEEDS := "Seeds"
const FARM_TAB := "Farm"
## What the things that aren't buildings do.
const USES: Dictionary[StringName, String] = {
	CropCare.ZOMB_GRO: "One bag saves a growing crop half of the time it has left.",
}
## How many seed packs the Buy button can buy. A large farm has hundreds of plots, so
## it can buy even more at a time.
const PACKS: Array[int] = [1, 5, 10, 50, 100]
const USUAL_PACKS := 3

## Chosen with the button under the seeds.
var packs := PACKS[0]

var _cards: Dictionary[StringName, PictureCard] = {}
var _inventory: Inventory
var _level := 1
var _most_packs := USUAL_PACKS
var _packs := HudStyle.button("", Vector2(300, 66), 30, HudStyle.CARD)


## `crops` maps a crop id to its display name.
func setup(crops: Dictionary[StringName, String]) -> void:
	add_bar()
	for style_name in ["normal", "hover", "pressed"]:
		_packs.get_theme_stylebox(style_name).content_margin_right = 24
	_packs.icon = preload("res://assets/sprites/stall/round_next.png")
	_packs.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_packs.add_theme_constant_override("icon_max_width", 48)
	bar.add_extra(_packs)
	var seeds: Array[PictureCard] = []
	for id in SeedPicker.in_order():
		if Prices.SEED_PACKS.has(id):
			seeds.append(_make_card(id, crops[id], SeedPicker.packet.bind(id)))
			# All packets have the same shape.
			_cards[id].silhouette = Sprites.crop.bind(id)
	_packs.pressed.connect(func() -> void:
		packs = PACKS[(PACKS.find(packs) + 1) % _most_packs]
		packs_changed.emit())
	add_tab(SEEDS, seeds)
	var things := BuildPicker.tabs()
	for tab: String in things:
		var cards: Array[PictureCard] = []
		if tab == FARM_TAB:
			cards.append(_make_card(CropCare.ZOMB_GRO, CropCare.ZOMB_GRO_TITLE, CropCare.BAG))
		for id: StringName in things[tab]:
			if Prices.STRUCTURES.has(id) and Holidays.sells(id):
				cards.append(_make_card(id, Structure.title(id), Structure.texture.bind(id)))
		if tab == DecorSets.TAB:
			add_sets(cards, things[tab])
		else:
			add_tab(tab, cards)


## How many packs of `id` one press buys.
func packs_of(id: StringName) -> int:
	return packs if Prices.SEED_PACKS.has(id) else 1


## Opens the tab that sells `id`, and chooses it.
func show_item(id: StringName) -> void:
	show_tab(FARM_TAB if Prices.SUPPLIES.has(id) else SEEDS)
	var things := BuildPicker.tabs()
	for tab: String in things:
		if id in things[tab]:
			show_tab(tab)
	if _cards.has(id) and Seasons.sells(id) and not _cards[id].disabled:
		choose(id)


## Shows how many the player owns, and what costs too much is paler.
func refresh(inventory: Inventory, level: int, farm_size: int) -> void:
	_inventory = inventory
	_level = level
	_most_packs = PACKS.size() if farm_size > Land.FIRST_ROOM else USUAL_PACKS
	for id in _cards:
		var card := _cards[id]
		# The season can change while the game is open.
		card.visible = Seasons.sells(id)
		# One house for each animal is enough.
		if Pets.HOUSES.has(id) and inventory.amount(id) + inventory.amount(Pets.HOUSES[id]) > 0:
			card.set_note("Yours")
			card.set_enabled(false)
			continue
		card.set_badge(inventory.amount(id))
		if Unlocks.level_of(id) > level:
			card.set_locked()
			continue
		if Prices.SEED_PACKS.has(id):
			card.set_season(Seasons.of(id), Seasons.is_quick(id), Seasons.is_scarce(id))
		var bought := packs_of(id)
		var count := Prices.pack_size(id) * bought
		card.set_price(Prices.in_store(id) * bought, "" if count == 1 else ("%d for" if bought == 1 else "x%d") % count)
		card.set_pale(not inventory.can_buy(id, bought))
	show_set_names(level)
	_packs.text = "Packs: %d" % packs
	show_choice()


## What the player gets out of buying it.
static func about(id: StringName) -> String:
	if USES.has(id):
		return USES[id]
	if Prices.SEED_PACKS.has(id):
		var time := PlotSign.brief_time(int(Farm.GROW_SECONDS[id] * Seasons.grow_time(id)))
		if Seasons.is_quick(id):
			time += ", 25% faster this season"
		if id == Prices.special:
			return "Ripe in %s. Crop of the day: each one sells for %d gold." % [time, Prices.in_season(id) * CropOfDay.TIMES]
		if Seasons.is_scarce(id):
			return "Ripe in %s. Out of season: each one sells for %d instead of %d gold." % [time, Prices.in_season(id), Prices.CROPS[id]]
		return "Ripe in %s. Each one sells for %d gold." % [time, Prices.CROPS[id]]
	var span := Structure.span(id)
	# On a line of its own, so that both parts find their translation.
	return Structure.about(id) + ("" if span == Vector2i.ONE else "\nSize: %d x %d." % [span.x, span.y])


func show_choice() -> void:
	_packs.visible = Prices.SEED_PACKS.has(chosen)
	var card: PictureCard = _cards.get(chosen)
	var nothing := card == null or card.disabled or not Seasons.sells(chosen) or _inventory == null
	bar.say("" if nothing else about(chosen))
	if nothing:
		bar.explain("Tap something to see what it does and what it costs.")
	else:
		var bought := packs_of(chosen)
		var count := Prices.pack_size(chosen) * bought
		bar.offer(card.text if count == 1 else "%s x%d" % [card.text, count], Prices.in_store(chosen) * bought, _inventory.gold)


func _buy(id: StringName) -> void:
	buy_pressed.emit(id)


func _make_card(id: StringName, title: String, texture: Variant) -> PictureCard:
	var card := PictureCard.new(title, texture)
	make_choice(id, card)
	_cards[id] = card
	return card


func spot(id: StringName) -> Rect2:
	return spot_of(_cards[id])
