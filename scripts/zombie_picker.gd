class_name ZombiePicker
extends CardTabs
## The Zombies menu: the army, and the corpses to bury in graves. A tap chooses
## one, and the Buy button buries it.

signal zombie_pressed(zombie: Zombie)
signal bury_pressed(type: StringName)
signal errands_pressed

const ARMY := "Army"
const GRAVES := "Bury"
const SLOT_SIZE := Vector2(140, 158)

## Whether a crop grows beside the grave that was tapped. Set before `beside`.
var has_crop_beside := false
## What the player hears about it, or empty without a grave.
var beside := "":
	set(value):
		beside = value
		show_choice()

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
	page.add_theme_constant_override("separation", 14)
	Stall.back(_count)
	page.add_child(_count)
	_slots.size_flags_horizontal = SIZE_SHRINK_CENTER | SIZE_EXPAND
	_slots.add_theme_constant_override("h_separation", 8)
	_slots.add_theme_constant_override("v_separation", 8)
	var list := CardTabs.make_scroll(_slots)
	list.size_flags_vertical = SIZE_EXPAND_FILL
	page.add_child(list)
	_errands.size_flags_horizontal = SIZE_SHRINK_CENTER
	_errands.hide()
	_errands.pressed.connect(errands_pressed.emit)
	page.add_child(_errands)
	add_page(ARMY, page)
	var corpses: Array[PictureCard] = []
	for type in ZombieTypes.ALL:
		var card := PictureCard.new(ZombieTypes.title(type), ZombieTypes.portrait.bind(type))
		# The portrait has the name on its sign.
		card.silhouette = ZombieTypes.picture.bind(type)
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
			_cards[type].set_locked()
			continue
		var about := ZombieTypes.ALL[type]
		var price := army.price(type)
		_cards[type].set_price(price, PlotSign.brief_time(int(about["seconds"])) + " ")
		_cards[type].set_detail("%d of %d" % [army.count(type), army.most(type)])
		if not army.has_room_for(type):
			var next := ZombieTypes.next_farmhand_level(army.count(type)) if type == ZombieTypes.FARMHAND else 0
			_cards[type].set_note("Level %d" % next if next > 0 else "No room")
		_cards[type].set_pale(gold < price or not army.has_room_for(type))
	show_choice()
	if is_visible_in_tree():
		_show_army()
	else:
		_refresh_in = 0.0


## The army has no bar under it, so it gets that room too.
func fit(room: Vector2, is_wide: bool) -> void:
	super(room, is_wide)
	_slots.columns = floori((custom_minimum_size.x - (TAB_WIDTH + SPACE if is_wide else 0.0) + 8.0) / (SLOT_SIZE.x + 8.0))
	_pages[ARMY].custom_minimum_size.y += BuyBar.HEIGHT + SPACE


func show_choice() -> void:
	# There is nothing to buy beside the army.
	bar.visible = _pages.has(GRAVES) and _pages[GRAVES].visible
	if _army == null or not _cards.has(chosen) or _cards[chosen].disabled:
		bar.say("")
		bar.explain("Tap one to see who it is and what it costs." + ("" if beside.is_empty() else "\n" + beside))
		return
	var count := "You have %d of %d." % [_army.count(chosen), _army.most(chosen)]
	if chosen == ZombieTypes.FARMHAND:
		_show_farmhand(count)
		return
	var can_grow := Land.after(_army.farm_size) > 0
	if not _army.has_room_for(chosen):
		bar.say(count)
		bar.explain("More land makes room for another %s. It's under Upgrade in the menu." % ZombieTypes.title(chosen) if can_grow
				else "Your farm has no room for another %s." % ZombieTypes.title(chosen))
		return
	if has_crop_beside and not beside.is_empty():
		bar.say(beside)
	else:
		bar.say(count + " " + "More land makes room for more." if can_grow else count)
	bar.offer(ZombieTypes.ALL[chosen]["ability"], _army.price(chosen), _gold)


## The level decides how many of these there can be, not the land.
func _show_farmhand(count: String) -> void:
	if not _army.has_room_for(chosen):
		var next := ZombieTypes.next_farmhand_level(_army.count(chosen))
		bar.say(count)
		bar.explain("You can have one more at level %d." % next if next > 0 else "There can't be more Farmhands than that.")
		return
	var next := ZombieTypes.next_farmhand_level(_army.most(chosen))
	bar.say(beside if has_crop_beside and not beside.is_empty() else count if next == 0 else "%s One more at level %d." % [count, next])
	bar.offer(ZombieTypes.ALL[chosen]["ability"], _army.price(chosen), _gold)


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
			made.mouse_filter = MOUSE_FILTER_PASS
			made.pressed.connect(func() -> void:
				if made.zombie:
					zombie_pressed.emit(made.zombie))
			_slots.add_child(made)
		var slot: ZombieSlot = _slots.get_child(index)
		slot.show_zombie(_army.zombies[index] if index < _army.zombies.size() else null)
	for index in _slots.get_child_count():
		_slots.get_child(index).visible = index < maxi(_army.capacity, _army.zombies.size())


## Where to tap for a zombie in the army, or on the tab that leads there.
func spot_of_zombie(zombie: Zombie) -> Rect2:
	for slot: ZombieSlot in _slots.get_children():
		if slot.zombie == zombie:
			return spot_of(slot)
	return Pointer.NOWHERE


func spot(id: StringName) -> Rect2:
	return spot_of(_cards[id])
