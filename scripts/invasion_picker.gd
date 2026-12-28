class_name InvasionPicker
extends VBoxContainer
## The Invasion menu: which neighbor to visit, who goes, and in which order.

signal invade_pressed(line: Array[Zombie], rival: StringName)

## Fewer zombies than this never leave the farm.
const FEWEST := 3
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
	for id in Rival.ALL:
		var farm := HudStyle.button("", Vector2(320, 92), 30, HudStyle.CARD)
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


## The button that starts the invasion.
func go_spot() -> Vector2:
	return _go.get_global_rect().position + Vector2(_go.size.x / 2.0, 0) if not _go.disabled else Vector2.INF


func _show() -> void:
	for id in _farms:
		var missing := Rival.wins_missing(id, _records)
		_farms[id].text = Rival.ALL[id]["short"] if missing == 0 else "Win %d more at\n%s" % [
			missing, Rival.ALL[Rival.before(id)]["short"]]
		# A farm further on says what it takes once the one before is open.
		if missing > 0 and not Rival.is_open(Rival.before(id), _records):
			_farms[id].text = "???"
		_farms[id].disabled = missing > 0
		HudStyle.style_button(_farms[id], HudStyle.SELECTED if id == rival else HudStyle.CARD)
	var wins := _records.wins_at(rival)
	var guards := Rival.hands(rival, wins)
	_about.text = "%s. Win %d gold and %s!" % [
		"%s and %d farmhands" % [Rival.ALL[rival]["short"], guards - 1] if Rival.ALL[rival].has("boss")
			else "%d farmhands" % guards,
		Rival.gold(rival, wins), Rival.brains_text(rival, wins)]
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


func _switch(zombie: Zombie) -> void:
	_is_arranged = true
	if zombie in _line.zombies:
		_line.zombies.erase(zombie)
	elif _line.zombies.size() < LineUp.MOST:
		_line.zombies.append(zombie)
	_line.queue_redraw()
	_show()
