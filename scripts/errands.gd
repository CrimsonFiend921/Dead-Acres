class_name Errands
extends RefCounted
## Zombies who stay home can run errands: one goes to each place, comes back after
## some hours and brings something along. All starting values, to tune by playing.

const ID := &"errands"
const TITLE := "Zombie errands"
const SECONDS := 8 * 3600.0
const PICTURE := preload("res://assets/sprites/decorations/wooden_sign.png")

const TOWN := &"town"
const FAIR := &"seed_fair"
const WOODS := &"woods"
const ALL: Dictionary[StringName, Dictionary] = {
	TOWN: {"title": "Ghost town", "text": "Looks for gold in the old houses."},
	FAIR: {"title": "Seed fair", "text": "Brings seeds for one of your best crops."},
	WOODS: {"title": "Deep woods", "text": "Finds a brain, rare seeds or a garden gnome."},
}
## Gold, as so many of the player's best crop are worth.
const CROPS := 15
const SEEDS := 40
const SEED_KINDS := 3
const RARE_SEEDS := 2
## How likely the woods hide a brain, and how likely the gnome. Otherwise there are rare seeds.
const BRAIN_CHANCE := 0.5
const GNOME_CHANCE := 0.15
const GNOME := &"garden_gnome"
## Gold and seeds that every star of the zombie adds.
const STAR_BONUS := 0.1


static func picture(id: StringName) -> Texture2D:
	match id:
		TOWN:
			return preload("res://assets/sprites/hud/reward_chest.png")
		FAIR:
			return SeedPicker.packet(Rewards.best_crops()[0])
	return Structure.texture(&"dead_tree")


## Who is on the way there, or came back from there and wasn't greeted yet.
static func runner(id: StringName, army: Army) -> Zombie:
	for zombie in army.zombies:
		if zombie.errand == id:
			return zombie
	return null


## The best one who has nothing else to do: no job, and no place in the line for the next invasion.
static func pick(army: Army, line: Array[Zombie]) -> Zombie:
	var best: Zombie = null
	for zombie in army.zombies:
		if zombie.is_out() or zombie.is_away or zombie.is_helping or not zombie.errand.is_empty() or zombie in line:
			continue
		if best == null or zombie.rank() > best.rank():
			best = zombie
	return best


static func send(zombie: Zombie, id: StringName) -> void:
	zombie.errand = id
	zombie.back_at = Time.get_unix_time_from_system() + SECONDS


static func is_back(zombie: Zombie) -> bool:
	return not zombie.errand.is_empty() and not zombie.is_out()


## Puts what the zombie found into the player's bags. Returns a "picture" and a "text".
## `names` maps a crop to what it is called.
static func unpack(zombie: Zombie, inventory: Inventory, luck := randf(), names := {}) -> Dictionary:
	var id := zombie.errand
	zombie.errand = &""
	var more := 1.0 + STAR_BONUS * zombie.rank()
	match id:
		TOWN:
			# The farm pays it, because it also counts it.
			var gold := roundi(Rewards.crops_worth(CROPS) * more)
			return {"picture": HudStyle.COIN, "gold": gold, "text": "%s found %s gold" % [zombie.title(), HudStyle.number(gold)]}
		FAIR:
			var crop: StringName = Rewards.best_crops().slice(0, SEED_KINDS).pick_random()
			var count := roundi(SEEDS * more)
			inventory.add(crop, count)
			return {"picture": SeedPicker.packet(crop), "text": "%s brought %d seeds: %s" % [zombie.title(), count, names.get(crop, crop)]}
	if luck < BRAIN_CHANCE:
		inventory.add_brains(1)
		return {"picture": preload("res://assets/sprites/ui/brain_icon.png"), "text": "%s found a brain" % zombie.title()}
	if luck < BRAIN_CHANCE + GNOME_CHANCE:
		inventory.add(GNOME)
		return {"picture": Structure.texture(GNOME), "text": "%s found a garden gnome. It is under Building" % zombie.title()}
	inventory.add(&"brain_berry", RARE_SEEDS)
	return {"picture": SeedPicker.packet(&"brain_berry"), "text": "%s found %d brain berry seeds" % [zombie.title(), RARE_SEEDS]}
