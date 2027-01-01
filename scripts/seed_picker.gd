class_name SeedPicker
extends HFlowContainer
## The seed cards in the bottom menu. One seed is always selected. A card the
## player has no seeds for leads to the Store.

signal seed_selected(crop_id: StringName)
signal shop_wanted(crop_id: StringName)

## Three rows on a phone held upright.
const TALLEST := 3 * CardTabs.ROW_HEIGHT - CardTabs.GAP

var selected := Prices.FREE_SEED

var _cards: Dictionary[StringName, PictureCard] = {}
var _inventory: Inventory
var _grow_seconds: Dictionary[StringName, float] = {}


## `crops` maps a crop id to its display name, and `grow_seconds` to how long it grows.
func setup(crops: Dictionary[StringName, String], grow_seconds: Dictionary[StringName, float]) -> void:
	_grow_seconds = grow_seconds
	custom_minimum_size.x = CardTabs.WIDTH
	last_wrap_alignment = LAST_WRAP_ALIGNMENT_CENTER
	add_theme_constant_override("h_separation", CardTabs.GAP)
	add_theme_constant_override("v_separation", CardTabs.GAP)
	var group := ButtonGroup.new()
	for id in in_order():
		var card := PictureCard.new(crops[id], packet.bind(id))
		# All packets have the same shape.
		card.silhouette = Sprites.crop.bind(id)
		card.mouse_filter = MOUSE_FILTER_PASS
		card.toggle_mode = true
		card.button_group = group
		card.pressed.connect(_choose.bind(id))
		add_child(card)
		_cards[id] = card
	select(selected)


## Where the card of a seed is, for the tutorial.
func spot(crop_id: StringName) -> Rect2:
	return _cards[crop_id].get_global_rect()


## Selects a seed without announcing it.
func select(crop_id: StringName) -> void:
	selected = crop_id
	_cards[crop_id].button_pressed = true


func refresh(inventory: Inventory, level: int) -> void:
	_inventory = inventory
	for id in _cards:
		_cards[id].visible = inventory.has_seed(id) or Seasons.sells(id) and not Prices.RARE.has(id)
		if not _cards[id].visible:
			continue
		_cards[id].set_badge(CropOfDay.TIMES if id == Prices.special else 0)
		_cards[id].set_season(Seasons.of(id), Seasons.is_quick(id), Seasons.is_scarce(id))
		if id == Prices.FREE_SEED:
			_cards[id].set_note("Free")
		elif inventory.has_seed(id):
			_cards[id].set_note("You have %d" % inventory.amount(id))
		elif Unlocks.level_of(id) > level:
			_cards[id].set_locked()
			continue
		else:
			_cards[id].set_price(Prices.in_store(id), "%d for" % Prices.pack_size(id))
		_cards[id].set_detail(describe(id))
		_cards[id].set_enabled(true)


## All crops in the order they open up, and those of one level by their price.
static func in_order() -> Array[StringName]:
	var sorted: Array[StringName] = Prices.CROPS.keys()
	sorted.sort_custom(func(a: StringName, b: StringName) -> bool: return _place(a) < _place(b))
	return sorted


static func _place(crop_id: StringName) -> int:
	return Unlocks.LEVELS.get(crop_id, 1) * 10000 + Prices.CROPS[crop_id]


## How long it grows, and what one seed earns.
func describe(crop_id: StringName) -> String:
	var cost := 0.0 if not Prices.SEED_PACKS.has(crop_id) else float(Prices.in_store(crop_id)) / Prices.pack_size(crop_id)
	return "%s, +%d gold" % [PlotSign.brief_time(int(_grow_seconds[crop_id] * Seasons.grow_time(crop_id))), roundi(Prices.of_crop(crop_id) - cost)]


## Lays the cards out for this much room. The list around them scrolls.
func fit(room: Vector2, _is_wide: bool) -> void:
	var columns := CardTabs.across(room.x)
	custom_minimum_size.x = CardTabs.width_of(columns)
	(get_parent() as Control).custom_minimum_size = Vector2(custom_minimum_size.x, minf(CardTabs.height_of(self, columns), minf(room.y, TALLEST)))


static func packet(crop_id: StringName) -> Texture2D:
	return Sprites.crop(crop_id, Plot.Stage.SEED_PACKET)


func _choose(crop_id: StringName) -> void:
	if _inventory.has_seed(crop_id):
		selected = crop_id
		seed_selected.emit(crop_id)
	else:
		# The tap pressed this card, so press the chosen seed's card again.
		select(selected)
		shop_wanted.emit(crop_id)
