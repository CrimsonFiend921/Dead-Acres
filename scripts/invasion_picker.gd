class_name InvasionPicker
extends VBoxContainer
## The Invasion menu: which neighbor to visit, who goes, and in which order.

signal invade_pressed(line: Array[Zombie], rival: StringName)
signal teams_pressed

## Fewer zombies than this never leave the farm.
const FEWEST := 3
const FARM_SIZE := Vector2(192, 92)
const SLOT_SIZE := Vector2(116, 120)
const GO_SIZE := Vector2(640, 104)
const TEAMS_SIZE := Vector2(300, 104)
## Both are narrower beside the rank.
const GO_BESIDE_RANK := 470.0
const TEAMS_BESIDE_RANK := 240.0

## The farm the player chose.
var rival := Rival.FIRST
## How many wins still bring brains today.
var brain_days := BrainDays.new()

var _army: Army
var _records: Records
var _farms: Dictionary[StringName, Button] = {}
var _energy: Energy
var _about := HudStyle.label("", 34)
var _tip := HudStyle.label("", 30)
var _line := LineUp.new()
var _slots := GridContainer.new()
var _go := HudStyle.button("", GO_SIZE, 42)
## Only there once the chosen farm has more than one rank.
var _rank := HudStyle.button("", Vector2(210, 104), 36, HudStyle.CARD)
var _teams := HudStyle.button("Teams", TEAMS_SIZE, 36, HudStyle.CARD)
## The player arranged the line. Until then, new zombies join it by themselves.
var _is_arranged := false


func _init() -> void:
	add_theme_constant_override("separation", 14)
	var farms := HBoxContainer.new()
	farms.alignment = BoxContainer.ALIGNMENT_CENTER
	farms.add_theme_constant_override("separation", 12)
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
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 20)
	buttons.add_child(_teams)
	buttons.add_child(_rank)
	buttons.add_child(_go)
	_rank.pressed.connect(func() -> void:
		_records.next_rank(rival)
		_show())
	add_child(buttons)
	_teams.pressed.connect(teams_pressed.emit)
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


## Puts these zombies first, and as many of the others behind them as fit.
func put_first(team: Array[Zombie]) -> void:
	_is_arranged = true
	var others := _line.zombies.filter(func(zombie: Zombie) -> bool: return zombie not in team)
	_line.zombies.assign(team + others.slice(0, LineUp.MOST - team.size()))
	_line.queue_redraw()
	_show()


## The button that starts the invasion.
func go_spot() -> Rect2:
	return _go.get_global_rect() if not _go.disabled else Pointer.NOWHERE


func _show() -> void:
	for id in _farms:
		var is_endless := id == EndlessInvasion.ID
		var missing := EndlessInvasion.wins_missing(_records) if is_endless else Rival.wins_missing(id, _records)
		var before: StringName = EndlessInvasion.AFTER if is_endless else Rival.before(id)
		_farms[id].text = ("Endless" if is_endless else Rival.ALL[id]["short"]) if missing == 0 else "Win %d more at\n%s" % [
			missing, Rival.ALL[before]["short"]]
		# A farm further on says what it takes once the one before is open.
		if missing > 0 and not Rival.is_open(before, _records):
			_farms[id].text = "???"
		if not is_endless and Rewards.level < Rival.level_of(id):
			missing = 1
			_farms[id].text = "Level %d" % Rival.level_of(id)
		_farms[id].disabled = missing > 0
		var longest: String = Array(_farms[id].text.split("\n")).reduce(func(a: String, b: String) -> String: return a if a.length() > b.length() else b)
		_farms[id].add_theme_font_size_override("font_size", HudStyle.fitting_size(longest, 30 if missing == 0 else 25, FARM_SIZE.x - 24.0))
		HudStyle.style_button(_farms[id], HudStyle.SELECTED if id == rival else HudStyle.CARD)
	if rival == EndlessInvasion.ID:
		var best := _records.count(&"best_wave")
		_about.text = "Wave after wave of guards. Your best: %d" % best if best > 0 else "Wave after wave of guards. How far can you get?"
	else:
		_about.text = _describe()
	var left := brain_days.left()
	_about.text += "\n" + ("Brains come back tomorrow." if left == 0 else "Brains for one more win today." if left == 1
		else "Brains for %d more wins today." % left)
	if Rival.ALL.has(rival) and Rival.ALL[rival].has("twist"):
		_about.text += "\n" + Rival.ALL[rival]["twist"]
	_rank.visible = Rival.open_rank(rival, _records) > 0
	_rank.text = "Rank %d" % _records.rank_at(rival)
	HudStyle.style_button(_rank, HudStyle.SELECTED if _records.rank_at(rival) > 0 else HudStyle.CARD)
	_go.custom_minimum_size.x = GO_BESIDE_RANK if _rank.visible else GO_SIZE.x
	_teams.custom_minimum_size.x = TEAMS_BESIDE_RANK if _rank.visible else TEAMS_SIZE.x
	var count := _line.zombies.size()
	var cost := count * Energy.PER_ZOMBIE
	_go.text = "Invade for %d energy" % cost if count > 0 else "Invade"
	_go.add_theme_font_size_override("font_size", HudStyle.fitting_size(_go.text, 42, _go.custom_minimum_size.x - 40.0))
	_go.disabled = count < FEWEST or _energy.amount < cost
	var teams := Teams.in_line(_line.zombies)
	_teams.text = "Teams" if teams.is_empty() else "Teams: %d" % teams.size()
	HudStyle.style_button(_teams, HudStyle.CARD if teams.is_empty() else HudStyle.SELECTED)
	if _army.zombies.size() < FEWEST:
		_tip.text = "You need at least %d zombies. Grow them in graves." % FEWEST
	elif count < FEWEST:
		_tip.text = "Tap at least %d zombies to send them." % FEWEST
	elif _energy.amount < cost:
		_tip.text = "Tired zombies! Enough energy in %s." % PlotSign.brief_time(_energy.seconds_until(cost))
	elif not teams.is_empty():
		_tip.text = Teams.ALL[teams[0]]["text"] if teams.size() == 1 \
				else "%d teams are stronger together!" % teams.size()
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
	var gold := Rival.gold(rival, wins, _records.rank_at(rival))
	var loot := "%d gold" % gold if brain_days.left() == 0 else "%d gold and %s" % [gold, Rival.brains_text(rival, wins)]
	return "%s. Win %s!" % [
		"%s and %d guards" % [Rival.ALL[rival]["short"], guards - 1] if Rival.ALL[rival].has("boss")
			else "%d guards" % guards,
		loot]


func _switch(zombie: Zombie) -> void:
	_is_arranged = true
	if zombie in _line.zombies:
		_line.zombies.erase(zombie)
	elif _line.zombies.size() < LineUp.MOST:
		_line.zombies.append(zombie)
	_line.queue_redraw()
	_show()
