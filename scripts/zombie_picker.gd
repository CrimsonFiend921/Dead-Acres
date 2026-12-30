class_name ZombiePicker
extends CardTabs
## The Zombies menu: the army, and the corpses to bury in graves. A tap chooses
## one, and the Buy button buries it.

signal zombie_pressed(zombie: Zombie)
signal bury_pressed(type: StringName)
signal errands_pressed

const ARMY := "Army"
const GRAVES := "Bury"
const SLOTS_ACROSS := 8
const SLOT_SIZE := Vector2(116, 128)

var _count := HudStyle.label("", 34)
var _slots := GridContainer.new()
var _errands := HudStyle.button("Errands", Vector2(420, 84), 36, HudStyle.SELECTED)
var _cards: Dictionary[StringName, PictureCard] = {}
var _refresh_in := 0.0
var _army: Army
var _gold := 0


func _init() -> void:
	super()
	add_bar()
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 6)
	page.add_child(_count)
	_slots.columns = SLOTS_ACROSS
	_slots.size_flags_horizontal = SIZE_SHRINK_CENTER
	_slots.add_theme_constant_override("h_separation", 10)
	_slots.add_theme_constant_override("v_separation", 6)
	page.add_child(_slots)
	_errands.size_flags_horizontal = SIZE_SHRINK_CENTER
	_errands.hide()
	_errands.pressed.connect(errands_pressed.emit)
	page.add_child(_errands)
	add_page(ARMY, page)
	var corpses: Array[PictureCard] = []
	for type in ZombieTypes.ALL:
		var card := PictureCard.new("Farmhand seed", preload("res://assets/sprites/zombies/farmhand_seed.png")) if type == ZombieTypes.FARMHAND \
				else PictureCard.new(ZombieTypes.title(type), ZombieTypes.portrait.bind(type))
		make_choice(type, card)
		_cards[type] = card
		corpses.append(card)
	add_tab(GRAVES, corpses)


func refresh(army: Army, gold: int, level: int) -> void:
	_army = army
	_gold = gold
	_errands.visible = level >= Unlocks.level_of(Errands.ID)
	for type in _cards:
		if Unlocks.level_of(type) > level:
			_cards[type].set_locked(Unlocks.level_of(type))
			continue
		var about := ZombieTypes.ALL[type]
		var price := ZombieTypes.price(type, army.seeds)
		_cards[type].set_price(price, PlotSign.brief_time(int(about["seconds"])) + " ")
		_cards[type].set_pale(gold < price)
	show_choice()
	if is_visible_in_tree():
		_show_army()
	else:
		_refresh_in = 0.0


func show_choice() -> void:
	# There is nothing to buy beside the army.
	bar.modulate.a = 1.0 if _cards.has(&"shambo") and _cards[&"shambo"].get_parent().visible else 0.0
	if _army == null or not _cards.has(chosen) or _cards[chosen].disabled:
		bar.explain("Tap one to see who it is and what it costs.")
		return
	bar.offer(ZombieTypes.ALL[chosen]["ability"], ZombieTypes.price(chosen, _army.seeds), _gold)


func _buy(id: StringName) -> void:
	bury_pressed.emit(id)


## Knocked out zombies count down.
func _process(delta: float) -> void:
	_refresh_in -= delta
	if _refresh_in <= 0.0 and is_visible_in_tree() and _army:
		_show_army()


func _show_army() -> void:
	_refresh_in = 1.0
	if _army.zombies.is_empty():
		_count.text = "No zombies yet. Place a grave and bury a corpse!"
	else:
		_count.text = "%d / %d zombies. Tap one to feed it or give it a job." % [_army.zombies.size(), _army.capacity]
	for index in maxi(_army.capacity, _army.zombies.size()):
		if index == _slots.get_child_count():
			var made := ZombieSlot.new(SLOT_SIZE)
			made.pressed.connect(func() -> void:
				if made.zombie:
					zombie_pressed.emit(made.zombie))
			_slots.add_child(made)
		var slot: ZombieSlot = _slots.get_child(index)
		slot.show_zombie(_army.zombies[index] if index < _army.zombies.size() else null)
	for index in _slots.get_child_count():
		_slots.get_child(index).visible = index < maxi(_army.capacity, _army.zombies.size())


func spot(id: StringName) -> Rect2:
	return spot_of(_cards[id])
