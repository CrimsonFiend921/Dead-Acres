class_name BuildPicker
extends CardTabs
## The Building menu: everything the player can place. Plots, the barn and the
## shop are free. The rest comes from the shop, and a card the player owns none of
## leads there.

signal build_pressed(id: StringName)
signal shop_wanted(id: StringName)

const PLOT := &"plot"
## Several plots at once, on a farm that is large enough to need it.
const FIELD := &"field"
const FIELD_PICTURE := preload("res://assets/sprites/terrain/field.png")
const BARN := &"barn"
const SHOP := &"shop"
## These cost nothing, and a farm has only one barn and one shop.
const FREE: Array[StringName] = [PLOT, FIELD, BARN, SHOP]
const TABS: Dictionary[String, Array] = {
	"Farm": [PLOT, FIELD, BARN, SHOP, &"grave", &"silo", &"well", &"order_board", &"dog_house", &"cat_house", &"kitchen", &"greenhouse", &"wheelbarrow", &"windmill", &"zombie_hotel"],
	"Fences": [&"fence", &"gate", &"corner", &"corner_back", &"corner_side", SentryFence.ID],
	"Plants": [&"flowers", &"bush", &"oak_tree", &"dead_tree", &"topiary"],
	"Decor": [&"farmhouse", &"scarecrow", &"hay_bale", &"sign", &"rock",
		&"lamp_post", &"fountain", &"golden_shambo",
		&"heart_balloons", &"painted_eggs", &"campfire", &"jack_o_lantern", &"lit_tree",
		Structure.MONUMENT, Trophies.BRONZE, Trophies.SILVER, Trophies.GOLD,
		&"prize_pumpkin", &"lucky_coin", &"frog_pond", &"moon_lamp", &"victory_flag", &"parcel_pile",
		&"statue_shambo", &"statue_drizzle", &"statue_pip", &"statue_mort", &"statue_brutus", &"statue_farmhand", &"statue_sprig"],
}

var _cards: Dictionary[StringName, PictureCard] = {}
var _inventory: Inventory


func _init() -> void:
	super()
	var things := tabs()
	for tab: String in things:
		var cards: Array[PictureCard] = []
		for id: StringName in things[tab]:
			cards.append(_make_card(id))
		if tab == DecorSets.TAB:
			add_sets(cards, things[tab])
		else:
			add_tab(tab, cards)


## The tabs, with the one for the sets once there are any.
static func tabs() -> Dictionary:
	var all: Dictionary = TABS.duplicate()
	if not DecorSets.pieces().is_empty():
		all[DecorSets.TAB] = DecorSets.pieces()
	return all


static func title(id: StringName) -> String:
	match id:
		PLOT:
			return "Plot"
		FIELD:
			return "Field"
		BARN:
			return "Barn"
	return Structure.title(id)


## Shows what the player owns, and greys out what can't be placed right now.
func refresh(inventory: Inventory, level: int, has_room: bool, has_barn: bool, has_shop: bool, farm_size: int) -> void:
	_inventory = inventory
	for id in _cards:
		var card := _cards[id]
		# Trophies and prizes are won, not bought.
		card.visible = Holidays.sells(id) and id not in Structure.WON or inventory.amount(id) > 0
		if not card.visible:
			continue
		if id in FREE:
			card.set_note("Free" if id != FIELD else "16 plots")
			card.set_enabled(has_room)
		elif inventory.amount(id) > 0:
			card.set_note("You have %d" % inventory.amount(id))
			card.set_enabled(has_room)
		elif Pets.HOUSES.has(id) and inventory.amount(Pets.HOUSES[id]) > 0:
			card.set_note("Built")
			card.set_enabled(false)
		elif Unlocks.level_of(id) > level:
			card.set_locked()
		else:
			card.set_price(Prices.in_store(id))
			card.set_enabled(true)
	show_set_names(level)
	_bring_owned_forward()
	_cards[FIELD].visible = farm_size > Land.FIRST_ROOM
	if has_barn:
		_cards[BARN].set_note("Built")
		_cards[BARN].set_enabled(false)
	if has_shop:
		_cards[SHOP].set_note("Built")
		_cards[SHOP].set_enabled(false)


## What waits to be placed comes first, so that a prize isn't at the end of a long page.
func _bring_owned_forward() -> void:
	for tab in TABS:
		var ids: Array = TABS[tab]
		var waiting := ids.filter(func(id: StringName) -> bool: return id not in FREE and _inventory.amount(id) > 0)
		var free := ids.filter(func(id: StringName) -> bool: return id in FREE)
		var others := ids.filter(func(id: StringName) -> bool: return id not in free and id not in waiting)
		var order := free + waiting + others
		for i in order.size():
			_cards[order[i]].get_parent().move_child(_cards[order[i]], i)


func _make_card(id: StringName) -> PictureCard:
	var card := PictureCard.new(title(id), _picture_of.bind(id))
	card.pressed.connect(func() -> void:
		if id in FREE or _inventory.amount(id) > 0:
			build_pressed.emit(id)
		else:
			shop_wanted.emit(id))
	_cards[id] = card
	return card


static func _picture_of(id: StringName) -> Texture2D:
	match id:
		PLOT:
			return Plot.SOIL
		FIELD:
			return FIELD_PICTURE
		BARN:
			return Barn.texture()
		Structure.MONUMENT:
			return Structure.texture(id, Prestige.monument_look)
	return Structure.texture(id)


func spot(id: StringName) -> Rect2:
	return spot_of(_cards[id])
