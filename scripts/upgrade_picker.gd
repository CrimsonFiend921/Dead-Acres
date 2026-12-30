class_name UpgradePicker
extends CardTabs
## The Upgrade menu, for making the farm better with gold. So far it only has land. A tap
## chooses a size, and the Buy button buys it.

signal land_pressed

const LAND_TAB := "Land"
const LAND_PICTURE := preload("res://assets/sprites/hud/reward_land.png")
const ABOUT_HEIGHT := 88.0

var _cards: Dictionary[int, PictureCard] = {}
var _inventory: Inventory
var _size := Land.START
var _level := 1
var _about := HudStyle.paragraph("", 32, WIDTH)


func _init() -> void:
	super()
	add_bar()
	_about.custom_minimum_size.y = ABOUT_HEIGHT
	_about.max_lines_visible = 2
	_about.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_about)
	var cards: Array[PictureCard] = []
	for size in [Land.START] + Land.sizes():
		var card := PictureCard.new(Land.title(size), LAND_PICTURE)
		make_choice(Land.id_of(size), card)
		_cards[size] = card
		cards.append(card)
	add_tab(LAND_TAB, cards)


## Shows the size of the farm now, and every step after it.
func refresh(inventory: Inventory, level: int, farm_size: int) -> void:
	var has_grown := farm_size != _size
	_inventory = inventory
	_size = farm_size
	_level = level
	var next := Land.after(farm_size)
	for size in _cards:
		var card := _cards[size]
		card.visible = size >= farm_size
		if size == farm_size:
			card.set_note("Your farm")
			card.set_enabled(false)
		elif Land.level_of(size) > level:
			card.set_locked(Land.level_of(size))
		elif size == next:
			card.set_price(Land.price(size))
			card.set_pale(inventory.gold < Land.price(size))
		else:
			card.set_note("Later")
			card.set_enabled(false)
	if has_grown:
		choose(&"")
	else:
		show_choice()


func choose(id: StringName) -> void:
	# There is only one step to buy, so it is chosen from the start.
	super(Land.id_of(Land.after(_size)) if id.is_empty() and _can_reach() else id)


func show_choice() -> void:
	# Stays right above the Buy button.
	move_child(_about, -2)
	var next := Land.after(_size)
	if _inventory and _can_reach() and chosen == Land.id_of(next):
		_say(Land.about(_size, next))
		bar.offer(Land.title(next), Land.price(next), _inventory.gold)
		return
	_say("")
	bar.explain("Your farm is as big as it gets." if next == 0 else "More land opens up at level %d." % Land.level_of(next))


## The next step, for the tutorial.
func spot() -> Rect2:
	return bar.spot() if _can_reach() else Pointer.NOWHERE


func _can_reach() -> bool:
	var next := Land.after(_size)
	return next > 0 and Land.level_of(next) <= _level


func _say(words: String) -> void:
	_about.text = words
	_about.add_theme_font_size_override("font_size", HudStyle.fitting_size(words, 32, WIDTH * 1.75))


func _buy(_id: StringName) -> void:
	land_pressed.emit()
