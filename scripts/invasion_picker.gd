class_name InvasionPicker
extends VBoxContainer
## The Invasion menu: who the neighbor is, who goes, and in which order.

signal invade_pressed(line: Array[Zombie])

## Fewer zombies than this never leave the farm.
const FEWEST := 3
const SLOT_SIZE := Vector2(116, 120)

var _army: Army
var _energy: Energy
var _about := HudStyle.label("", 34)
var _tip := HudStyle.label("", 30)
var _line := LineUp.new()
var _slots := GridContainer.new()
var _go := HudStyle.button("", Vector2(700, 104), 42)
var _is_filled := false


func _init() -> void:
	add_theme_constant_override("separation", 14)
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
	_line.changed.connect(_show)
	_go.pressed.connect(func() -> void: invade_pressed.emit(_line.zombies.duplicate()))


## The last line is kept, without the zombies that can't go.
func refresh(army: Army, energy: Energy, wins: int) -> void:
	_army = army
	_energy = energy
	var kept: Array[Zombie] = []
	for zombie in _line.zombies:
		if zombie in army.zombies and not zombie.is_out():
			kept.append(zombie)
	if not _is_filled:
		for zombie in army.zombies:
			if kept.size() < LineUp.MOST and not zombie.is_out() and zombie not in kept:
				kept.append(zombie)
		_is_filled = not kept.is_empty()
	_line.zombies = kept
	_about.text = "%s: %d farmhands. Win %d gold and %s!" % [
		Rival.TITLE, Rival.hands(wins), Rival.gold(wins),
		"a brain" if Rival.brains(wins) == 1 else "%d brains" % Rival.brains(wins)]
	_show()


func _show() -> void:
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
	if zombie in _line.zombies:
		_line.zombies.erase(zombie)
	elif _line.zombies.size() < LineUp.MOST:
		_line.zombies.append(zombie)
	_line.queue_redraw()
	_show()
