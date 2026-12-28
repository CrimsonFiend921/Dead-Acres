class_name Zompedia
extends CardTabs
## The Zompedia menu: every zombie and mutation. The ones the player hasn't
## grown yet are dark shapes.

signal zombie_pressed(type: StringName)
signal mutation_pressed(crop_id: StringName)

const UNKNOWN := Color(0, 0, 0, 0.75)

var _zombies: Dictionary[StringName, PictureCard] = {}
var _mutations: Dictionary[StringName, PictureCard] = {}


func _init() -> void:
	super()
	for type in ZombieTypes.ALL:
		_zombies[type] = PictureCard.new(ZombieTypes.title(type), ZombieTypes.picture(type))
		_zombies[type].pressed.connect(zombie_pressed.emit.bind(type))
	add_tab("Zombies", _zombies.values())
	for crop in ZombieTypes.MUTATIONS:
		_mutations[crop] = PictureCard.new(ZombieTypes.MUTATIONS[crop]["title"],
			Sprites.crop_stages(crop)[Plot.Stage.HARVESTED])
		_mutations[crop].pressed.connect(mutation_pressed.emit.bind(crop))
	add_tab("Mutations", _mutations.values())


func refresh(army: Army) -> void:
	for type in _zombies:
		_show(_zombies[type], ZombieTypes.title(type), army.grown.get(type, 0))
	for crop in _mutations:
		_show(_mutations[crop], ZombieTypes.MUTATIONS[crop]["title"], army.mutated.get(crop, 0))


func _show(card: PictureCard, title: String, count: int) -> void:
	card.text = title if count > 0 else "???"
	card.set_note("%d grown" % count if count > 0 else "Not found")
	card.tint_picture(Color.WHITE if count > 0 else UNKNOWN)
