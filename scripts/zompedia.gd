class_name Zompedia
extends CardTabs
## The Zompedia menu: every zombie and mutation. The ones the player hasn't
## grown yet are dark shapes.

signal zombie_pressed(type: StringName)
signal mutation_pressed(crop_id: StringName)
signal collection_pressed(type: StringName)

const UNKNOWN := Color(0, 0, 0, 0.75)

var _zombies: Dictionary[StringName, PictureCard] = {}
## How many mutations of each type were found.
var _collections: Dictionary[StringName, PictureCard] = {}
var _mutations: Dictionary[StringName, PictureCard] = {}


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
		_collections[type].pressed.connect(collection_pressed.emit.bind(type))
	add_tab("Collection", _collections.values())


func refresh(army: Army) -> void:
	for type in _zombies:
		_show(_zombies[type], ZombieTypes.title(type), army.grown.get(type, 0))
	for type in _collections:
		var is_known: bool = army.grown.get(type, 0) > 0
		_collections[type].rename(ZombieTypes.title(type) if is_known else "???")
		_collections[type].set_note("%d of %d" % [army.found(type).size(), ZombieTypes.MUTATIONS.size()])
		_collections[type].set_enabled(is_known)
	for crop in _mutations:
		_show(_mutations[crop], ZombieTypes.MUTATIONS[crop]["title"], army.mutated.get(crop, 0))


func _show(card: PictureCard, title: String, count: int) -> void:
	card.rename(title if count > 0 else "???")
	card.set_note("%d grown" % count if count > 0 else "Not found")
	card.tint_picture(Color.WHITE if count > 0 else UNKNOWN)
