class_name UpgradePicker
extends CardTabs
## The Upgrade menu: everything that makes the farm better for good, for gold. A tap
## chooses something, and the Buy button buys it.

## `id` is a size of the land, a soil, an upgrade in Upgrades, a barn or one of the Knacks,
## by the names they have in Unlocks, or TRAIN with the place of a zombie in the army. `count` is only for soil: how many plots.
signal bought(id: StringName, count: int)

const LAND_TAB := "Land"
const SOIL_TAB := "Soil"
const FARMER_TAB := "Farmer"
const BUILDINGS_TAB := "Buildings"
const ZOMBIES_TAB := "Zombies"
const TRAIN := "train_"
const LAND_PICTURE := preload("res://assets/sprites/hud/reward_land.png")
const ABOUT_HEIGHT := 88.0

## What the menu has to know about the farm.
class Standing:
	var gold := 0
	var level := 1
	var farm_size := Land.START
	## How many plots there are of each soil.
	var soils: Array[int] = [0, 0, 0]
	var knacks := Knacks.new()
	## How many buildings wait for each upgrade.
	var buildings: Dictionary[StringName, int] = {}
	## Or -1 without one.
	var barn_level := -1
	## The whole army, or nobody while there is no training yet.
	var zombies: Array[Zombie] = []


var _now := Standing.new()
var _cards: Dictionary[StringName, PictureCard] = {}
## One for every zombie, in the order of the army.
var _trainees: Array[PictureCard] = []
var _trained: Array[Zombie] = []
var _about := HudStyle.paragraph("", 32, WIDTH)


func _init() -> void:
	super()
	add_bar()
	_about.custom_minimum_size.y = ABOUT_HEIGHT
	_about.max_lines_visible = 2
	_about.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_about)
	_add_cards(LAND_TAB, ([Land.START] + Land.sizes()).map(Land.id_of), func(id: StringName) -> PictureCard:
		return PictureCard.new(Land.title(_size_of(id)), LAND_PICTURE))
	_add_cards(SOIL_TAB, Soil.IDS.slice(1), func(id: StringName) -> PictureCard:
		return PictureCard.new(Soil.TITLES[Soil.IDS.find(id)], Soil.PLOWED[Soil.IDS.find(id)]))
	_add_cards(FARMER_TAB, Knacks.FARMER, _make_knack)
	var buildings: Array[StringName] = []
	for level in range(1, Barn.LEVELS.size()):
		buildings.append(_barn_id(level))
	for building in Upgrades.ALL:
		for level in range(1, Upgrades.TOP + 1):
			buildings.append(Upgrades.id_of(building, level))
	_add_cards(BUILDINGS_TAB, buildings, func(id: StringName) -> PictureCard:
		if _is_barn(id):
			return PictureCard.new(Barn.LEVELS[_barn_level(id)]["title"], Barn.texture(_barn_level(id)))
		return PictureCard.new(Upgrades.title(id), Upgrades.picture.bind(id)))
	_add_cards(ZOMBIES_TAB, Knacks.ZOMBIES, _make_knack)


func _make_knack(id: StringName) -> PictureCard:
	return PictureCard.new(Knacks.ALL[id]["title"], Knacks.PICTURES[id])


func _add_cards(tab: String, ids: Array, make: Callable) -> void:
	var cards: Array[PictureCard] = []
	for id: StringName in ids:
		_cards[id] = make.call(id)
		make_choice(id, _cards[id])
		cards.append(_cards[id])
	add_tab(tab, cards, tab == ZOMBIES_TAB)


## Shows what comes next for everything.
func refresh(now: Standing) -> void:
	var has_grown := now.farm_size != _now.farm_size
	_now = now
	var next := Land.id_of(Land.after(now.farm_size))
	for size in [Land.START] + Land.sizes():
		var id := Land.id_of(size)
		_cards[id].visible = size >= now.farm_size
		if size == now.farm_size:
			_cards[id].set_note("Your farm")
			_cards[id].set_enabled(false)
		elif id != next and Land.level_of(size) <= now.level:
			_cards[id].set_note("Later")
			_cards[id].set_enabled(false)
		else:
			_show_offer(id)
	for id in _cards:
		if Land.is_land(id):
			continue
		if Knacks.ALL.has(id) and now.knacks.is_done(id):
			_cards[id].set_note("Complete")
			_cards[id].set_enabled(false)
			continue
		if _is_barn(id):
			_cards[id].visible = _barn_level(id) == now.barn_level + 1 and now.barn_level >= 0
		elif Upgrades.is_one(id):
			_cards[id].visible = now.buildings.get(id, 0) > 0
			_cards[id].set_badge(now.buildings.get(id, 0) if now.buildings.get(id, 0) > 1 else 0)
		_show_offer(id)
		if id in Soil.IDS and _level_of(id) <= now.level and _ready_plots(id) == 0:
			_cards[id].set_note("1 plot" if _has_plots(id) == 1 else "%d plots" % _has_plots(id))
			_cards[id].set_enabled(false)
	_show_trainees()
	if _is_training(chosen):
		choose(chosen if _trainee(chosen) and _trainee(chosen).training_price() > 0 else &"")
	elif has_grown or not chosen.is_empty() and (_cards[chosen].disabled or not _cards[chosen].visible):
		choose(&"")
	else:
		show_choice()


## Everybody in the army can be trained here, one after the other.
func _show_trainees() -> void:
	if _trained != _now.zombies:
		for card in _trainees:
			_cards_page().remove_child(card)
			card.queue_free()
		_trainees.clear()
		for id: StringName in _choices.keys().filter(_is_training):
			_choices.erase(id)
		_trained = _now.zombies.duplicate()
		for index in _trained.size():
			var card := PictureCard.new(_trained[index].title(), ZombieTypes.portrait.bind(_trained[index].type))
			card.mouse_filter = MOUSE_FILTER_PASS
			make_choice(StringName(TRAIN + str(index)), card)
			_cards_page().add_child(card)
			_trainees.append(card)
	for index in _trained.size():
		var price := _trained[index].training_price()
		_trainees[index].text = _trained[index].title()
		_trainees[index].set_badge(_trained[index].training)
		_trainees[index].set_enabled(price > 0)
		if price > 0:
			_trainees[index].set_price(price)
			_trainees[index].set_pale(_now.gold < price)
		else:
			_trainees[index].set_note("Complete")


func _cards_page() -> Node:
	return _cards[Knacks.ZOMBIES[0]].get_parent()


static func _is_training(id: StringName) -> bool:
	return String(id).begins_with(TRAIN)


## The zombie a training is for, or null once it is gone.
func _trainee(id: StringName) -> Zombie:
	var index := int(String(id).trim_prefix(TRAIN))
	return _trained[index] if index < _trained.size() else null


func _show_offer(id: StringName) -> void:
	if _level_of(id) > _now.level:
		_cards[id].set_locked(_level_of(id))
	else:
		_cards[id].set_price(_price_of(id))
		_cards[id].set_pale(_now.gold < _price_of(id))


func choose(id: StringName) -> void:
	# There is only one step of land to buy, so it is chosen from the start.
	var next := Land.after(_now.farm_size)
	var is_open := next > 0 and Land.level_of(next) <= _now.level and _pages[LAND_TAB].visible
	super(Land.id_of(next) if id.is_empty() and is_open else id)


func show_choice() -> void:
	# Stays right above the Buy button.
	move_child(_about, -2)
	_say("")
	if chosen.is_empty():
		bar.explain(_explain())
		return
	if _is_training(chosen):
		var zombie := _trainee(chosen)
		_say("%s: training %d of %d.\nEach adds %d%% health and damage." % [zombie.title(), zombie.training + 1,
			Zombie.training_limit, roundi(Zombie.TRAINING_BONUS * 100.0)])
		bar.offer("Training", zombie.training_price(), _now.gold)
	elif Land.is_land(chosen):
		_say(Land.about(_now.farm_size, _size_of(chosen)))
		bar.offer(Land.title(_size_of(chosen)), _price_of(chosen), _now.gold)
	elif chosen in Soil.IDS:
		_say(Soil.TEXTS[Soil.IDS.find(chosen)])
		var count := maxi(1, _plots_to_buy(chosen))
		var ready := _ready_plots(chosen)
		bar.offer("1 plot" if ready == 1 else "All %d plots" % count if count == ready else "%d of %d plots" % [count, ready],
			count * _price_of(chosen), _now.gold)
	elif Knacks.ALL.has(chosen):
		_say(_now.knacks.text(chosen, true))
		bar.offer("Step %d of %d" % [_now.knacks.step(chosen) + 1, Knacks.most(chosen)], _price_of(chosen), _now.gold)
	elif _is_barn(chosen):
		var barn := Barn.LEVELS[_barn_level(chosen)]
		_say("Holds %d crops, and %d zombies can live on your farm." % [barn["capacity"], barn["army"]])
		bar.offer(barn["title"], _price_of(chosen), _now.gold)
	else:
		_say(Upgrades.text_of(chosen))
		bar.offer(Upgrades.title(chosen), _price_of(chosen), _now.gold)


## With nothing chosen.
func _explain() -> String:
	if _pages[LAND_TAB].visible:
		var next := Land.after(_now.farm_size)
		return "Your farm is as big as it gets." if next == 0 else "More land opens up at level %d." % Land.level_of(next)
	if _pages[BUILDINGS_TAB].visible and _cards.keys().all(func(id: StringName) -> bool:
			return not (_is_barn(id) or Upgrades.is_one(id)) or not _cards[id].visible):
		return "Nothing to upgrade right now. You can upgrade barns, wells, kitchens, greenhouses and sentry fences."
	var shown := _cards.keys().filter(func(id: StringName) -> bool: return _cards[id].is_visible_in_tree())
	if not shown.is_empty() and shown.all(func(id: StringName) -> bool: return _cards[id].disabled):
		return "More opens up as you reach higher levels." if shown.any(func(id: StringName) -> bool:
			return not (Knacks.ALL.has(id) and _now.knacks.is_done(id)) and _level_of(id) > _now.level) else "You have everything there is here."
	return "Tap something to see what it does."


## The next step of the land, for the tutorial.
func spot() -> Rect2:
	return bar.spot() if Land.is_land(chosen) else Pointer.NOWHERE


func _price_of(id: StringName) -> int:
	if Land.is_land(id):
		return Land.price(_size_of(id))
	if id in Soil.IDS:
		return Soil.PRICES[Soil.IDS.find(id)]
	if Knacks.ALL.has(id):
		return _now.knacks.price(id)
	return Barn.LEVELS[_barn_level(id)]["price"] if _is_barn(id) else Upgrades.price_of(id)


func _level_of(id: StringName) -> int:
	return _now.knacks.level(id) if Knacks.ALL.has(id) else Unlocks.level_of(id)


## Plots that can get this soil next, those the gold is enough for, and those that have it.
func _ready_plots(id: StringName) -> int:
	return _now.soils[Soil.IDS.find(id) - 1]


func _plots_to_buy(id: StringName) -> int:
	return mini(_ready_plots(id), floori(float(_now.gold) / _price_of(id)))


func _has_plots(id: StringName) -> int:
	return _now.soils[Soil.IDS.find(id)]


static func _size_of(id: StringName) -> int:
	return int(String(id).trim_prefix("land_"))


static func _barn_id(level: int) -> StringName:
	return StringName("barn_%d" % level)


static func _is_barn(id: StringName) -> bool:
	return String(id).begins_with("barn_")


static func _barn_level(id: StringName) -> int:
	return int(String(id).trim_prefix("barn_"))


func _say(words: String) -> void:
	_about.text = words
	_about.add_theme_font_size_override("font_size", HudStyle.fitting_size(words, 32, WIDTH * 1.75))


func _buy(id: StringName) -> void:
	bought.emit(id, _plots_to_buy(id) if id in Soil.IDS else 1)
