class_name ClosetPicker
extends CardTabs
## The Closet menu: clothes and tools for the farmer. A tap puts on what the
## player owns. Everything else the farmer only tries on, until the player
## presses Buy.

signal pressed(id: StringName)
## The same for the look of a dog or cat, see Pets.
signal look_pressed(look: StringName)
## The farmer tries something on, or wears only their own clothes again.
signal tried_on(outfit: Outfit)

## Grey pictures, shown in the color of the clothes.
const PICTURES: Dictionary[StringName, Texture2D] = {
	&"hat": preload("res://assets/sprites/hats/farm_cap.png"),
	&"shirt": preload("res://assets/sprites/clothes/shirt.png"),
	&"overalls": preload("res://assets/sprites/clothes/overalls.png"),
	&"tool": preload("res://assets/sprites/clothes/fork.png"),
}

const PETS_TAB := "Pets"
const COSTUMES_TAB := "Costumes"

var _cards: Dictionary[StringName, PictureCard] = {}
var _looks: Dictionary[StringName, PictureCard] = {}
var _costumes: Dictionary[StringName, PictureCard] = {}
var _outfit: Outfit
var _inventory: Inventory
var _pets: Pets


func _init() -> void:
	super()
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
	if not Costumes.drawn().is_empty():
		var cards: Array[PictureCard] = []
		for id: StringName in [Costumes.NONE] + Costumes.drawn():
			var title: String = "No costume" if id == Costumes.NONE else Costumes.ALL[id]["title"]
			var card := PictureCard.new(title, Costumes.portrait.bind(id, Outfit.PEOPLE[0]))
			make_choice(id, card)
			_costumes[id] = card
			cards.append(card)
		add_tab(COSTUMES_TAB, cards)
	# With only one look for each there is nothing to choose.
	if Pets.drawn_looks().size() > Pets.ready_kinds().size():
		var cards: Array[PictureCard] = []
		for look in Pets.drawn_looks():
			var card := PictureCard.new(Pets.LOOKS[look]["title"], Pets.portrait(look))
			make_choice(look, card)
			_looks[look] = card
			cards.append(card)
		add_tab(PETS_TAB, cards)


## Only the metal of a tool has its color, not the handle.
static func _metal(about: Dictionary) -> ShaderMaterial:
	var painted := ShaderMaterial.new()
	painted.shader = preload("res://assets/shaders/tool_metal.gdshader")
	painted.set_shader_parameter("metal", about["color"])
	painted.set_shader_parameter("rainbow", about.get("pattern", "") == "rainbow")
	return painted


func refresh(outfit: Outfit, inventory: Inventory, pets: Pets) -> void:
	_pets = pets
	_outfit = outfit
	_inventory = inventory
	for id in _cards:
		var card := _cards[id]
		var about := Outfit.CLOTHES[id]
		card.visible = outfit.owns(id) or Holidays.sells(id)
		# A hat that is won with a crop nobody has seen yet.
		if not outfit.owns(id) and about.has("crop") and Secret.is_hidden(about["crop"], Rewards.level):
			card.set_locked()
			continue
		card.set_enabled(true)
		if outfit.is_worn(id):
			card.set_note("Wearing")
		elif outfit.owns(id):
			card.set_note("Wear it")
		elif about.has("crop"):
			card.set_note("Plant it first")
		elif about.has("gold"):
			card.set_price(about["gold"])
		else:
			card.set_note("%d brains" % about["brains"])
	for id in _costumes:
		var card := _costumes[id]
		var about: Dictionary = Costumes.ALL.get(id, {})
		card.show_picture(Costumes.portrait.bind(id, outfit.person_shown()))
		if outfit.is_worn(id):
			card.set_note("Wearing")
		elif outfit.owns(id):
			card.set_note("Wear it")
		else:
			card.set_note("%d brains" % about["brains"])
	for look in _looks:
		var card := _looks[look]
		var about := Pets.LOOKS[look]
		if inventory.amount(about["kind"]) == 0 and Secret.is_hidden(Pets.house_of(about["kind"]), Rewards.level):
			card.set_locked()
			continue
		card.set_enabled(inventory.amount(about["kind"]) > 0)
		if card.disabled:
			card.set_note("First get a dog" if about["kind"] == Pets.DOG else "First get a cat")
		elif pets.looks[about["kind"]] == look:
			card.set_note("Chosen")
		elif pets.owns(look):
			card.set_note("Choose it")
		elif about.has("gold"):
			card.set_price(about["gold"])
		else:
			card.set_note("%d brains" % about["brains"])
	show_choice()


func choose(id: StringName) -> void:
	super(id)
	if Pets.LOOKS.has(id):
		if _pets.owns(id):
			look_pressed.emit(id)
	elif not id.is_empty() and _outfit.owns(id):
		pressed.emit(id)


func show_choice() -> void:
	if _outfit == null:
		return
	bar.say("")
	for look in _looks:
		_looks[look].set_pressed_no_signal(look == chosen or not Pets.LOOKS.has(chosen) and _pets.looks[Pets.LOOKS[look]["kind"]] == look)
	if Pets.LOOKS.has(chosen):
		_offer_look(Pets.LOOKS[chosen])
		return
	var is_offer := not chosen.is_empty() and not _outfit.owns(chosen)
	for id in _costumes:
		_costumes[id].set_pressed_no_signal(id == chosen if is_offer else _outfit.is_worn(id))
	for id in _cards:
		# What the farmer wears stands out until something is tried on.
		_cards[id].set_pressed_no_signal(id == chosen if is_offer else _outfit.is_worn(id))
	tried_on.emit(_outfit.with(chosen) if is_offer else _outfit)
	if not is_offer:
		bar.explain("Tap something to try it on.")
		return
	var about: Dictionary = Costumes.ALL[chosen] if Costumes.ALL.has(chosen) else Outfit.CLOTHES[chosen]
	if about.has("crop"):
		bar.explain("Nobody sells this hat. Plant %s for the first time to win it." % Farm.CROPS[about["crop"]].to_lower())
		return
	var in_brains: bool = about.has("brains")
	bar.offer("Trying on: %s" % about["title"], about["brains"] if in_brains else about["gold"],
		_inventory.brains if in_brains else _inventory.gold, in_brains)


func _offer_look(about: Dictionary) -> void:
	tried_on.emit(_outfit)
	bar.say(Pets.luck_text(chosen))
	if _pets.owns(chosen):
		bar.explain("%s fights like any other dog." % about["title"] if about.has("luck") else "%s is only a look. Your pet stays as strong as it is." % about["title"])
		return
	var in_brains: bool = about.has("brains")
	bar.offer(about["title"], about["brains"] if in_brains else about["gold"],
		_inventory.brains if in_brains else _inventory.gold, in_brains)


func _buy(id: StringName) -> void:
	if Pets.LOOKS.has(id):
		look_pressed.emit(id)
	else:
		pressed.emit(id)
