class_name Zompedia
extends CardTabs
## The Zompedia menu: every zombie and mutation. The ones the player hasn't
## grown yet are dark shapes, and what the player's level hasn't opened yet is in a chained box.

signal zombie_pressed(type: StringName)
signal mutation_pressed(crop_id: StringName)
signal collection_pressed(type: StringName)
signal plant_pressed(crop_id: StringName)

var _zombies: Dictionary[StringName, PictureCard] = {}
## How many mutations of each type were found.
var _collections: Dictionary[StringName, PictureCard] = {}
var _mutations: Dictionary[StringName, PictureCard] = {}
var _plants: Dictionary[StringName, PictureCard] = {}


func _init() -> void:
	super()
	for type in ZombieTypes.ALL:
		_zombies[type] = PictureCard.new(ZombieTypes.title(type), ZombieTypes.picture.bind(type))
		_zombies[type].pressed.connect(zombie_pressed.emit.bind(type))
	add_tab("Zombies", _zombies.values())
	for crop in ZombieTypes.MUTATIONS:
		_mutations[crop] = PictureCard.new(ZombieTypes.MUTATIONS[crop]["title"],
			Sprites.crop.bind(crop))
		_mutations[crop].pressed.connect(mutation_pressed.emit.bind(crop))
	add_tab("Mutations", _mutations.values())
	for type in ZombieTypes.ALL:
		_collections[type] = PictureCard.new(ZombieTypes.title(type), ZombieTypes.portrait.bind(type))
		_collections[type].silhouette = ZombieTypes.picture.bind(type)
		_collections[type].pressed.connect(collection_pressed.emit.bind(type))
	add_tab("Collection", _collections.values())
	for crop in SeedPicker.in_order():
		_plants[crop] = PictureCard.new(Farm.CROPS[crop], Sprites.crop.bind(crop))
		_plants[crop].pressed.connect(plant_pressed.emit.bind(crop))
	add_tab("Plants", _plants.values())


## How often each crop was harvested.
func show_plants(records: Records, level: int) -> void:
	for crop in _plants:
		var harvested := records.crop_count(crop)
		if harvested == 0 and Secret.is_hidden(crop, level):
			_plants[crop].set_locked()
			continue
		_plants[crop].set_enabled(true)
		_plants[crop].set_note("%s harvested" % HudStyle.number(harvested))
		_plants[crop].set_season(Seasons.of(crop), false, false)


func refresh(army: Army) -> void:
	for type in _zombies:
		_show(_zombies[type], ZombieTypes.title(type), army.grown.get(type, 0), Secret.is_hidden(type, army.level))
	for type in _collections:
		var is_known: bool = army.grown.get(type, 0) > 0
		if not is_known and Secret.is_hidden(type, army.level):
			_collections[type].set_locked()
			continue
		_collections[type].show_picture((ZombieTypes.portrait if is_known else ZombieTypes.picture).bind(type))
		_collections[type].tint_picture(Color.WHITE if is_known else Secret.SHAPE)
		_collections[type].rename(ZombieTypes.title(type) if is_known else "???")
		_collections[type].set_note("%d of %d" % [army.found(type).size(), ZombieTypes.MUTATIONS.size()])
		_collections[type].set_enabled(is_known)
	for crop in _mutations:
		_show(_mutations[crop], ZombieTypes.MUTATIONS[crop]["title"], army.mutated.get(crop, 0), Secret.is_hidden(crop, army.level))


func _show(card: PictureCard, title: String, count: int, is_hidden: bool) -> void:
	card.tint_picture(Color.WHITE)
	if count == 0 and is_hidden:
		card.set_locked()
		return
	card.set_enabled(true)
	card.rename(title if count > 0 else "???")
	card.set_note("%d grown" % count if count > 0 else "Not found")
	card.tint_picture(Color.WHITE if count > 0 else Secret.SHAPE)
