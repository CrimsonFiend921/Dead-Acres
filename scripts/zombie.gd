class_name Zombie
extends RefCounted
## One zombie of the player's army.

signal hat_changed

## The longest name the player can give.
const NAME_LENGTH := 12

## Invasions a zombie has to win for each star.
const RANKS: Array[int] = [1, 3, 6, 10, 15]
## Health and damage that every star adds.
const RANK_BONUS := 0.08
## Bought with gold, from the level in Unlocks.
const TRAINING := &"training"
const TRAINING_TITLE := "Training"
const MOST_TRAINING := 10
## The chests of the late levels each allow one more. Nobody can have more than this.
const MOST_EVER := 26
## Health and damage that every training adds.
const TRAINING_BONUS := 0.05
## The first training costs this, and each one after it this many times the last.
const TRAINING_PRICE := 400
const TRAINING_GROWTH := 1.4

## What every zombie of the farm gains from the player's level, see Perks.
static var farm_strength := 0.0
## How often a zombie can be trained at the player's level.
static var training_limit := MOST_TRAINING

var type: StringName
## Invasions won with this zombie in the line, also when it was knocked out.
var wins := 0
## Trainings paid for, up to the limit.
var training := 0
## Given by the player, or empty.
var name := ""
## The crop that changed it in the grave, or empty.
var mutation: StringName = &""
## Its personality, from Natures, or empty.
var nature: StringName = &""
## The crop it ate for the next invasion, or empty.
var meal: StringName = &""
## A hat from the Closet, or empty.
var hat: StringName = &"":
	set(value):
		hat = value
		hat_changed.emit()
## Kept by the player: it can't be let go.
var is_favorite := false
## Does its job on the farm between invasions.
var is_helping := false
## Knocked out in an invasion, or on an errand, until this Unix time.
var back_at := 0.0
## Where it went, from Errands, until it was greeted again. Or empty.
var errand: StringName = &""
## Out on an invasion right now.
var is_away := false


func _init(zombie_type: StringName, crop := &"") -> void:
	type = zombie_type
	mutation = crop


func title() -> String:
	return name if not name.is_empty() else kind()


## What it is, whatever the player calls it.
func kind() -> String:
	var plain := ZombieTypes.title(type)
	return plain if mutation.is_empty() else "%s %s" % [ZombieTypes.MUTATIONS[mutation]["title"], plain]


## Favorites stay, and one on an errand still has something to bring home.
func can_leave() -> bool:
	return not is_favorite and errand.is_empty() and not is_away


## The whole zombie, as it looks.
func picture() -> Texture2D:
	return ZombieTypes.picture(type) if mutation.is_empty() else Sprites.mixed(type, mutation)


## For menus: its head on a shield, with its name on a sign.
func portrait() -> Texture2D:
	return ZombieTypes.portrait(type) if mutation.is_empty() else Sprites.mixed(type, mutation, "plaque")


func is_out() -> bool:
	return back_at > Time.get_unix_time_from_system()


func seconds_out() -> int:
	return maxi(0, ceili(back_at - Time.get_unix_time_from_system()))


## Stars earned, from none to five.
func rank() -> int:
	return RANKS.filter(func(needed: int) -> bool: return wins >= needed).size()


## What the next training costs, or 0 once it can't get any stronger.
func training_price() -> int:
	return roundi(TRAINING_PRICE * pow(TRAINING_GROWTH, training) / 10.0) * 10 if training < training_limit else 0


## "health", "damage", "speed" or "pause", with the mutation, meal, stars and training.
func stat(id: String) -> float:
	var value: float = ZombieTypes.ALL[type][id]
	if id in ["health", "damage"]:
		value *= 1.0 + RANK_BONUS * rank() + TRAINING_BONUS * training + farm_strength
	if not mutation.is_empty():
		value *= ZombieTypes.MUTATIONS[mutation].get(id, 1.0)
	if not meal.is_empty():
		var help: float = ZombieTypes.MEALS[meal].get(id, 1.0)
		value *= 1.0 + (help - 1.0) * Natures.effect(nature, "appetite")
	return value * Natures.effect(nature, id)


func to_save() -> Dictionary:
	return {"type": type, "mutation": mutation, "meal": meal, "helping": is_helping,
		"back_at": back_at, "name": name, "wins": wins, "hat": hat, "training": training, "nature": nature, "errand": errand,
		"favorite": is_favorite}


## Returns null for a zombie this version doesn't know.
static func from_save(saved: Dictionary) -> Zombie:
	var now := kind_now(saved["type"])
	if now.is_empty():
		return null
	var zombie := Zombie.new(now, crop_now(saved["type"], saved["mutation"]))
	zombie.meal = known(saved["meal"])
	zombie.is_helping = saved["helping"]
	zombie.is_favorite = saved.get("favorite", false)
	zombie.name = str(saved.get("name", "")).left(NAME_LENGTH)
	var hat_id: String = saved.get("hat", "")
	zombie.hat = StringName(hat_id) if Outfit.CLOTHES.has(hat_id) else &""
	zombie.wins = maxi(0, int(saved.get("wins", 0)))
	zombie.training = clampi(int(saved.get("training", 0)), 0, MOST_EVER)
	# Zombies from before there were personalities get one now.
	var known_nature: String = saved.get("nature", Natures.pick())
	zombie.nature = StringName(known_nature) if Natures.ALL.has(known_nature) else &""
	# A clock that was set back must not keep a zombie away for days.
	var gone_to: String = saved.get("errand", "")
	zombie.errand = StringName(gone_to) if Errands.ALL.has(gone_to) else &""
	var longest: float = Errands.SECONDS if not zombie.errand.is_empty() else ZombieTypes.ALL[zombie.type]["seconds"]
	zombie.back_at = minf(saved["back_at"], Time.get_unix_time_from_system() + longest)
	return zombie


## The kind that a saved one is today, or empty if there never was one like it.
static func kind_now(id: String) -> StringName:
	return ZombieTypes.FORMER[id][0] if ZombieTypes.FORMER.has(id) else StringName(id) if ZombieTypes.ALL.has(id) else &""


## The crop that changed a saved one. Those that looked like a crop have become zombies changed by it.
static func crop_now(id: String, crop: String) -> StringName:
	return ZombieTypes.FORMER[id][1] if known(crop).is_empty() and ZombieTypes.FORMER.has(id) else known(crop)


## The crop, or empty if there is no such crop.
static func known(crop: String) -> StringName:
	return StringName(crop) if ZombieTypes.MUTATIONS.has(crop) else &""
