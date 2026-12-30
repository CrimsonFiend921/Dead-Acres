class_name SeedPicker
extends HFlowContainer
## The seed cards in the bottom menu. One seed is always selected. A card the
## player has no seeds for leads to the Store.

signal seed_selected(crop_id: StringName)
signal shop_wanted(crop_id: StringName)

var selected := Prices.FREE_SEED

var _cards: Dictionary[StringName, PictureCard] = {}
var _inventory: Inventory


## `crops` maps a crop id to its display name.
func setup(crops: Dictionary[StringName, String]) -> void:
	custom_minimum_size.x = CardTabs.WIDTH
	last_wrap_alignment = LAST_WRAP_ALIGNMENT_CENTER
	add_theme_constant_override("h_separation", CardTabs.GAP)
	add_theme_constant_override("v_separation", CardTabs.GAP)
	var group := ButtonGroup.new()
	for id in crops:
		var card := PictureCard.new(crops[id], packet.bind(id))
		card.toggle_mode = true
		card.button_group = group
		card.pressed.connect(_choose.bind(id))
		add_child(card)
		_cards[id] = card
	select(selected)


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
		if id == Prices.FREE_SEED:
			_cards[id].set_note("Free")
		elif inventory.has_seed(id):
			_cards[id].set_note("You have %d" % inventory.amount(id))
		elif Unlocks.level_of(id) > level:
			_cards[id].set_locked(Unlocks.level_of(id))
			continue
		else:
			_cards[id].set_price(Prices.in_store(id), "%d for" % Prices.pack_size(id))
		_cards[id].set_enabled(true)


## Room for the rows beyond the usual ones.
func extra_height() -> float:
	var shown := get_children().filter(func(card: Control) -> bool: return card.visible).size()
	return maxi(0, ceili(float(shown) / CardTabs.COLUMNS) - CardTabs.MOST_ROWS) * CardTabs.ROW_HEIGHT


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
