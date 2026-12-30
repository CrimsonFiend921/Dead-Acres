class_name ClosetPicker
extends CardTabs
## The Closet menu: clothes and tools for the farmer. A tap puts on what the
## player owns. Everything else the farmer only tries on, until the player
## presses Buy.

signal pressed(id: StringName)
## The farmer tries something on, or wears only their own clothes again.
signal tried_on(outfit: Outfit)

## Grey pictures, shown in the color of the clothes.
const PICTURES: Dictionary[StringName, Texture2D] = {
	&"hat": preload("res://assets/sprites/hats/farm_cap.png"),
	&"shirt": preload("res://assets/sprites/clothes/shirt.png"),
	&"overalls": preload("res://assets/sprites/clothes/overalls.png"),
	&"tool": preload("res://assets/sprites/clothes/fork.png"),
}

var _cards: Dictionary[StringName, PictureCard] = {}
var _outfit: Outfit
var _inventory: Inventory


func _init() -> void:
	super()
	peeks = true
	add_bar()
	for kind in Outfit.KINDS:
		var cards: Array[PictureCard] = []
		for id in Outfit.of_kind(kind):
			var about := Outfit.CLOTHES[id]
			var card := PictureCard.new(about["title"], about.get("art", about.get("picture", PICTURES[kind])))
			if kind == &"tool":
				card.paint_picture(_metal(about))
			elif about.has("color"):
				card.tint_picture(about["color"])
				card.paint_picture(Outfit.fabric(id, PICTURES[kind].get_width() / 7.0))
			make_choice(id, card)
			_cards[id] = card
			cards.append(card)
		add_tab(Outfit.KINDS[kind], cards)


## Only the metal of a tool has its color, not the handle.
static func _metal(about: Dictionary) -> ShaderMaterial:
	var painted := ShaderMaterial.new()
	painted.shader = preload("res://assets/shaders/tool_metal.gdshader")
	painted.set_shader_parameter("metal", about["color"])
	painted.set_shader_parameter("rainbow", about.get("pattern", "") == "rainbow")
	return painted


func refresh(outfit: Outfit, inventory: Inventory) -> void:
	_outfit = outfit
	_inventory = inventory
	for id in _cards:
		var card := _cards[id]
		var about := Outfit.CLOTHES[id]
		card.visible = outfit.owns(id) or Holidays.sells(id)
		if outfit.is_worn(id):
			card.set_note("Wearing")
		elif outfit.owns(id):
			card.set_note("Wear it")
		elif about.has("gold"):
			card.set_price(about["gold"])
		else:
			card.set_note("%d brains" % about["brains"])
	show_choice()


func choose(id: StringName) -> void:
	super(id)
	if not id.is_empty() and _outfit.owns(id):
		pressed.emit(id)


func show_choice() -> void:
	if _outfit == null:
		return
	var is_offer := not chosen.is_empty() and not _outfit.owns(chosen)
	for id in _cards:
		# What the farmer wears stands out until something is tried on.
		_cards[id].set_pressed_no_signal(id == chosen if is_offer else _outfit.is_worn(id))
	tried_on.emit(_outfit.with(chosen) if is_offer else _outfit)
	if not is_offer:
		bar.explain("Tap something to try it on.")
		return
	var about := Outfit.CLOTHES[chosen]
	var in_brains: bool = about.has("brains")
	bar.offer("Trying on: %s" % about["title"], about["brains"] if in_brains else about["gold"],
		_inventory.brains if in_brains else _inventory.gold, in_brains)


func _buy(id: StringName) -> void:
	pressed.emit(id)
