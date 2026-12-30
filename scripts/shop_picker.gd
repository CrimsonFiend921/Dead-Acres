class_name ShopPicker
extends CardTabs
## What the shop on the farm sells: seeds and everything for the farm that costs gold. A tap
## chooses something, and the Buy button buys it. It then waits in the Seeds or
## Building menu.

signal buy_pressed(id: StringName)
signal packs_changed

const SEEDS := "Seeds"
const FARM_TAB := "Farm"
const PETS_TAB := "Decor"
## What the things that aren't buildings do.
const USES: Dictionary[StringName, String] = {
	CropCare.ZOMB_GRO: "One bag saves a growing crop half of the time it has left.",
	Prices.DOG: "Up to 3 times a day, it barks where gold, seeds or a brain are buried.",
	Pets.CAT: "It hisses at the guards in an invasion, so that they hit weaker.",
}
## Room for two lines about what is chosen.
const ABOUT_HEIGHT := 88.0
## How many seed packs the Buy button can buy. A large farm has hundreds of plots, so
## it can buy even more at a time.
const PACKS: Array[int] = [1, 5, 10, 50, 100]
const USUAL_PACKS := 3

## Two rows of seeds and the edge of the next one.
const SEEDS_HEIGHT := CardTabs.PAGE_HEIGHT - 116.0

## Chosen with the button under the seeds.
var packs := PACKS[0]

var _cards: Dictionary[StringName, PictureCard] = {}
var _inventory: Inventory
var _level := 1
var _most_packs := USUAL_PACKS
var _about := HudStyle.paragraph("", 32, WIDTH)
var _packs := HudStyle.button("", Vector2(780, 92), 34, HudStyle.CARD)


## `crops` maps a crop id to its display name.
func setup(crops: Dictionary[StringName, String]) -> void:
	add_bar()
	_about.custom_minimum_size.y = ABOUT_HEIGHT
	_about.max_lines_visible = 2
	_about.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_about)
	var seeds: Array[PictureCard] = []
	for id in crops:
		if Prices.SEED_PACKS.has(id) and Seasons.sells(id):
			seeds.append(_make_card(id, crops[id], SeedPicker.packet.bind(id)))
	_packs.pressed.connect(func() -> void:
		packs = PACKS[(PACKS.find(packs) + 1) % _most_packs]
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
		if tab == FARM_TAB:
			cards.append(_make_card(CropCare.ZOMB_GRO, CropCare.ZOMB_GRO_TITLE, CropCare.BAG))
		for id: StringName in BuildPicker.TABS[tab]:
			if Prices.STRUCTURES.has(id) and Holidays.sells(id):
				cards.append(_make_card(id, Structure.title(id), Structure.texture.bind(id)))
		if tab == PETS_TAB:
			for kind in Pets.ready_kinds():
				cards.append(_make_card(kind, LevelPanel.name_of(kind), Pets.portrait(Pets.first_look(kind))))
		add_tab(tab, cards)


## How many packs of `id` one press buys.
func packs_of(id: StringName) -> int:
	return packs if Prices.SEED_PACKS.has(id) else 1


## Opens the tab that sells `id`, and chooses it.
func show_item(id: StringName) -> void:
	show_tab(FARM_TAB if Prices.SUPPLIES.has(id) else SEEDS)
	if Prices.PETS.has(id):
		show_tab(PETS_TAB)
	for tab in BuildPicker.TABS:
		if id in BuildPicker.TABS[tab]:
			show_tab(tab)
	if _cards.has(id) and not _cards[id].disabled:
		choose(id)


## Shows how many the player owns, and what costs too much is paler.
func refresh(inventory: Inventory, level: int, farm_size: int) -> void:
	_inventory = inventory
	_level = level
	_most_packs = PACKS.size() if farm_size > Land.FIRST_ROOM else USUAL_PACKS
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
		card.set_pale(not inventory.can_buy(id, bought))
	_packs.text = "Packs at a time: %d. Tap to change" % packs
	show_choice()


## What the player gets out of buying it.
static func about(id: StringName) -> String:
	if USES.has(id):
		return USES[id]
	if Prices.SEED_PACKS.has(id):
		var time := PlotSign.brief_time(int(Farm.GROW_SECONDS[id]))
		if id == Prices.special:
			return "Ripe in %s. Crop of the day: each one sells for %d gold." % [time, Prices.CROPS[id] * CropOfDay.TIMES]
		return "Ripe in %s. Each one sells for %d gold." % [time, Prices.CROPS[id]]
	return Structure.about(id)


func show_choice() -> void:
	# Stays right above the Buy button.
	move_child(_about, -2)
	var card: PictureCard = _cards.get(chosen)
	var nothing := card == null or card.disabled or _inventory == null
	_say("" if nothing else about(chosen))
	if nothing:
		bar.explain("Tap something to see what it does and what it costs.")
	else:
		var bought := packs_of(chosen)
		var count := Prices.pack_size(chosen) * bought
		bar.offer(card.text if count == 1 else "%s x%d" % [card.text, count], Prices.in_store(chosen) * bought, _inventory.gold)


func _say(words: String) -> void:
	_about.text = words
	_about.add_theme_font_size_override("font_size", HudStyle.fitting_size(words, 32, WIDTH * 1.75))


func _buy(id: StringName) -> void:
	buy_pressed.emit(id)


func _make_card(id: StringName, title: String, texture: Variant) -> PictureCard:
	var card := PictureCard.new(title, texture)
	make_choice(id, card)
	_cards[id] = card
	return card


func spot(id: StringName) -> Rect2:
	return spot_of(_cards[id])
