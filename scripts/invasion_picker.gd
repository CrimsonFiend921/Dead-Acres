class_name InvasionPicker
extends VBoxContainer
## The Invasion menu: which neighbor to visit, who goes, and in which order.

signal invade_pressed(line: Array[Zombie], rival: StringName)

## Fewer zombies than this never leave the farm.
const FEWEST := 3
const FARM_SIZE := Vector2(244, 92)
const SLOT_SIZE := Vector2(116, 120)

## The farm the player chose.
var rival := Rival.FIRST

var _army: Army
var _records: Records
var _farms: Dictionary[StringName, Button] = {}
var _energy: Energy
var _about := HudStyle.label("", 34)
var _tip := HudStyle.label("", 30)
var _line := LineUp.new()
var _slots := GridContainer.new()
var _go := HudStyle.button("", Vector2(700, 104), 42)
## The player arranged the line. Until then, new zombies join it by themselves.
var _is_arranged := false


func _init() -> void:
	add_theme_constant_override("separation", 14)
	var farms := HBoxContainer.new()
	farms.alignment = BoxContainer.ALIGNMENT_CENTER
	farms.add_theme_constant_override("separation", 14)
	for id: StringName in Rival.ALL.keys() + [EndlessInvasion.ID]:
		var farm := HudStyle.button("", FARM_SIZE, 30, HudStyle.CARD)
		farm.pressed.connect(func() -> void:
			rival = id
			_show())
		farms.add_child(farm)
		_farms[id] = farm
	add_child(farms)
	add_child(_about)
	add_child(_line)
	add_child(_tip)
	_slots.columns = LineUp.MOST
	_slots.size_flags_horizontal = SIZE_SHRINK_CENTER
	_slots.add_theme_constant_override("h_separation", 10)
	_slots.add_theme_constant_override("v_separation", 8)
	_slots.custom_minimum_size.y = SLOT_SIZE.y * 2 + 8
	add_child(_slots)
	_go.size_flags_horizontal = SIZE_SHRINK_CENTER
	add_child(_go)
	_line.changed.connect(func() -> void:
		_is_arranged = true
		_show())
	_go.pressed.connect(func() -> void: invade_pressed.emit(_line.zombies.duplicate(), rival))


## The last line is kept, without the zombies that can't go.
func refresh(army: Army, energy: Energy, records: Records) -> void:
	_records = records
	_army = army
	_energy = energy
	var kept: Array[Zombie] = []
	for zombie in _line.zombies:
		if zombie in army.zombies and not zombie.is_out():
			kept.append(zombie)
	if not _is_arranged:
		for zombie in army.zombies:
			if kept.size() < LineUp.MOST and not zombie.is_out() and zombie not in kept:
				kept.append(zombie)
	_line.zombies = kept
	_show()


func line() -> Array[Zombie]:
	return _line.zombies.duplicate()


## The button that starts the invasion.
func go_spot() -> Rect2:
	return _go.get_global_rect() if not _go.disabled else Pointer.NOWHERE


func _show() -> void:
	for id in _farms:
		var is_endless := id == EndlessInvasion.ID
		var missing := EndlessInvasion.wins_missing(_records) if is_endless else Rival.wins_missing(id, _records)
		var before: StringName = Rival.ALL.keys()[-1] if is_endless else Rival.before(id)
		_farms[id].text = ("Endless" if is_endless else Rival.ALL[id]["short"]) if missing == 0 else "Win %d more at\n%s" % [
			missing, Rival.ALL[before]["short"]]
		# A farm further on says what it takes once the one before is open.
		if missing > 0 and not Rival.is_open(before, _records):
			_farms[id].text = "???"
		_farms[id].disabled = missing > 0
		_farms[id].add_theme_font_size_override("font_size", 30 if missing == 0 else 25)
		HudStyle.style_button(_farms[id], HudStyle.SELECTED if id == rival else HudStyle.CARD)
	if rival == EndlessInvasion.ID:
		var best := _records.count(&"best_wave")
		_about.text = "Wave after wave of guards. Your best: %d" % best if best > 0 else "Wave after wave of guards. How far can you get?"
	else:
		_about.text = _describe()
	var count := _line.zombies.size()
	var cost := count * Energy.PER_ZOMBIE
	_go.text = "Invade for %d energy" % cost if count > 0 else "Invade"
	_go.disabled = count < FEWEST or _energy.amount < cost
	if _army.zombies.size() < FEWEST:
		_tip.text = "You need at least %d zombies. Grow them in graves." % FEWEST
	elif count < FEWEST:
		_tip.text = "Tap at least %d zombies to send them." % FEWEST
	elif _energy.amount < cost:
		_tip.text = "Tired zombies! Enough energy in %s." % PlotSign.brief_time(_energy.seconds_until(cost))
	else:
		_tip.text = "Drag to change who goes first. Tap to add or leave."
	while _slots.get_child_count() < _army.zombies.size():
		var made := ZombieSlot.new(SLOT_SIZE)
		made.pressed.connect(func() -> void: _switch(made.zombie))
		_slots.add_child(made)
	for index in _slots.get_child_count():
		var slot: ZombieSlot = _slots.get_child(index)
		slot.visible = index < _army.zombies.size()
		if slot.visible:
			slot.show_zombie(_army.zombies[index])
			slot.disabled = slot.zombie.is_out()
			slot.modulate.a = 0.35 if slot.zombie in _line.zombies else 1.0


## Who guards the chosen farm, and what a win brings.
func _describe() -> String:
	var wins := _records.wins_at(rival)
	var guards := Rival.hands(rival, wins)
	return "%s. Win %d gold and %s!" % [
		"%s and %d guards" % [Rival.ALL[rival]["short"], guards - 1] if Rival.ALL[rival].has("boss")
			else "%d guards" % guards,
		Rival.gold(rival, wins), Rival.brains_text(rival, wins)]


func _switch(zombie: Zombie) -> void:
	_is_arranged = true
	if zombie in _line.zombies:
		_line.zombies.erase(zombie)
	elif _line.zombies.size() < LineUp.MOST:
		_line.zombies.append(zombie)
	_line.queue_redraw()
	_show()
