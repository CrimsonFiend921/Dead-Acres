class_name InvasionPicker
extends BoxContainer
## The Invasion menu: which neighbor to visit, who goes, and in which order.

signal invade_pressed(line: Array[Zombie], rival: StringName)
signal teams_pressed
signal pets_pressed
signal lines_changed

## Fewer zombies than this never leave the farm.
const FEWEST := 3
const FARM_SIZE := Vector2(174, 92)
const FARM_GAP := 10
## Where the farms and what they bring go on a phone on its side.
const ASIDE_WIDTH := 440.0
const SLOT_SIZE := Vector2(104, 116)
const GO_SIZE := Vector2(600, 104)
const TEAMS_SIZE := Vector2(290, 104)
## Both are narrower beside the rank.
const GO_BESIDE_RANK := 440.0
const TEAMS_BESIDE_RANK := 230.0

## The farm the player chose.
var rival := Rival.FIRST
## How many wins still bring brains today.
var brain_days := BrainDays.new()
## The rule and the prizes of the endless invasion this week.
var endless_week := EndlessWeek.new()

var _army: Army
var _records: Records
## Lines to come back to, see `saved`.
var _saved: Array[Array] = [[], [], []]
var _line_buttons: Array[Button] = []
var _save := HudStyle.button("Save line", Vector2(200, 72), 30, HudStyle.CARD)
## Who of the pets comes along. Only there once the player has one.
var _pets := HudStyle.button("", Vector2(230, 72), 30, HudStyle.CARD)
## The next tap on a line saves there.
var _is_saving := false
## The farm to visit and what it brings, and who goes.
var _goal := VBoxContainer.new()
var _party := VBoxContainer.new()
var _farm_row := GridContainer.new()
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
	vertical = true
	add_theme_constant_override("separation", 14)
	for part: BoxContainer in [_goal, _party]:
		part.add_theme_constant_override("separation", 14)
		add_child(part)
	_party.size_flags_horizontal = SIZE_EXPAND_FILL
	for words: Label in [_about, _tip]:
		Stall.back(words)
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var farms := _farm_row
	farms.columns = Rival.ALL.size() + 1
	farms.size_flags_horizontal = SIZE_SHRINK_CENTER
	farms.add_theme_constant_override("h_separation", FARM_GAP)
	farms.add_theme_constant_override("v_separation", FARM_GAP)
	for id: StringName in Rival.ALL.keys() + [EndlessInvasion.ID]:
		var farm := HudStyle.button("", FARM_SIZE, 30, HudStyle.CARD)
		farm.pressed.connect(func() -> void:
			rival = id
			_show())
		farms.add_child(farm)
		_farms[id] = farm
	_goal.add_child(farms)
	_goal.add_child(_about)
	_party.add_child(_line)
	var lines := HBoxContainer.new()
	lines.alignment = BoxContainer.ALIGNMENT_CENTER
	lines.add_theme_constant_override("separation", 12)
	for index in _saved.size():
		var button := HudStyle.button("Line %d" % (index + 1), Vector2(140, 72), 30, HudStyle.CARD)
		button.pressed.connect(_use_line.bind(index))
		lines.add_child(button)
		_line_buttons.append(button)
	lines.add_child(_save)
	_save.pressed.connect(func() -> void:
		_is_saving = not _is_saving
		_show())
	_pets.pressed.connect(pets_pressed.emit)
	_pets.hide()
	lines.add_child(_pets)
	_party.add_child(lines)
	_party.add_child(_tip)
	_slots.columns = LineUp.MOST
	_slots.size_flags_horizontal = SIZE_SHRINK_CENTER
	_slots.add_theme_constant_override("h_separation", 8)
	_slots.add_theme_constant_override("v_separation", 8)
	# Two rows fit, and a larger army scrolls.
	var scroll := CardTabs.make_scroll(_slots)
	scroll.custom_minimum_size.y = SLOT_SIZE.y * 2 + 8
	_slots.size_flags_horizontal = SIZE_SHRINK_CENTER | SIZE_EXPAND
	_party.add_child(scroll)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 20)
	buttons.add_child(_teams)
	buttons.add_child(_rank)
	buttons.add_child(_go)
	_rank.pressed.connect(func() -> void:
		_records.next_rank(rival)
		_show())
	_party.add_child(buttons)
	_teams.pressed.connect(teams_pressed.emit)
	_line.changed.connect(func() -> void:
		_is_arranged = true
		_show())
	_go.pressed.connect(func() -> void: invade_pressed.emit(_line.zombies.duplicate(), rival))


## On a phone on its side the farms go to the left of the zombies.
func fit(_room: Vector2, is_wide: bool) -> void:
	vertical = not is_wide
	_farm_row.columns = 2 if is_wide else Rival.ALL.size() + 1
	_goal.custom_minimum_size.x = ASIDE_WIDTH if is_wide else CardTabs.WIDTH
	_about.custom_minimum_size.x = _goal.custom_minimum_size.x
	_tip.custom_minimum_size.x = CardTabs.WIDTH
	for farm: Button in _farms.values():
		farm.custom_minimum_size.x = (ASIDE_WIDTH - FARM_GAP) / 2.0 if is_wide else FARM_SIZE.x


## The last line is kept, without the zombies that can't go.
func refresh(army: Army, energy: Energy, records: Records) -> void:
	_records = records
	_army = army
	if not is_visible_in_tree():
		_is_saving = false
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


func show_pets(pets: Pets, inventory: Inventory) -> void:
	_pets.visible = Pets.KINDS.any(func(kind: StringName) -> bool: return inventory.amount(kind) > 0)
	var team := pets.team(inventory)
	_pets.text = "No pet" if team.is_empty() else "Dog and cat" if team.size() == 2 else "With dog" if team[0]["kind"] == Pets.DOG else "With cat"
	_pets.add_theme_font_size_override("font_size", HudStyle.fitting_size(_pets.text, 30, 200))
	HudStyle.style_button(_pets, HudStyle.CARD if team.is_empty() else HudStyle.SELECTED)


func line() -> Array[Zombie]:
	return _line.zombies.duplicate()


## Puts these zombies first, and as many of the others behind them as fit.
func put_first(team: Array[Zombie]) -> void:
	_is_arranged = true
	var others := _line.zombies.filter(func(zombie: Zombie) -> bool: return zombie not in team)
	_line.zombies.assign(team + others.slice(0, LineUp.MOST - team.size()))
	_line.queue_redraw()
	_show()


## Goes back to a saved line, without those who can't go, or saves the one on the screen.
func _use_line(index: int) -> void:
	if _is_saving:
		_is_saving = false
		_saved[index] = _line.zombies.duplicate()
		_show()
		_tip.text = "Saved! Tap Line %d to send them again." % (index + 1)
		lines_changed.emit()
		return
	var kept := _saved[index].filter(func(zombie: Zombie) -> bool: return zombie in _army.zombies)
	var fit := kept.filter(func(zombie: Zombie) -> bool: return not zombie.is_out())
	_is_arranged = true
	var next: Array[Zombie] = []
	next.assign(fit)
	_line.zombies = next
	_show()
	if fit.size() < kept.size():
		_tip.text = "%d of them can't go right now." % (kept.size() - fit.size())


## Saved as places in the army, which is saved in the same order.
func to_save(army: Array[Zombie]) -> Dictionary:
	return {"lines": _saved.map(func(line: Array) -> Array:
		return line.map(func(zombie: Zombie) -> int: return army.find(zombie)).filter(func(place: int) -> bool: return place >= 0))}


func restore(data: Dictionary, army: Array[Zombie]) -> void:
	var lines: Array = data.get("lines", [])
	for index in _saved.size():
		_saved[index] = []
		if index < lines.size():
			for place: float in lines[index]:
				if place < army.size():
					_saved[index].append(army[int(place)])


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
		if not EndlessWeek.rule().is_empty():
			var next := endless_week.next_prize()
			_about.text = EndlessWeek.text() + "\n" + ("Best this week: %d. Prize at wave %d!" % [endless_week.best, next] if next > 0
				else "Best this week: %d. You won every prize!" % endless_week.best)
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
	for index in _saved.size():
		var is_empty := not _saved[index].any(func(zombie: Zombie) -> bool: return zombie in _army.zombies)
		_line_buttons[index].disabled = count == 0 if _is_saving else is_empty
		HudStyle.style_button(_line_buttons[index], HudStyle.GO if _is_saving
			else HudStyle.SELECTED if not is_empty and _saved[index] == _line.zombies else HudStyle.CARD)
	_save.text = "Cancel" if _is_saving else "Save line"
	_save.disabled = count == 0
	var teams := Teams.in_line(_line.zombies)
	_teams.text = "Teams" if teams.is_empty() else "Teams: %d" % teams.size()
	HudStyle.style_button(_teams, HudStyle.CARD if teams.is_empty() else HudStyle.SELECTED)
	if _is_saving:
		_tip.text = "Tap a number to keep these zombies there."
	elif _army.zombies.size() < FEWEST:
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
		made.mouse_filter = MOUSE_FILTER_PASS
		made.pressed.connect(func() -> void: _switch(made.zombie))
		_slots.add_child(made)
	for index in _slots.get_child_count():
		var slot: ZombieSlot = _slots.get_child(index)
		slot.visible = index < _army.zombies.size()
		if slot.visible:
			slot.show_zombie(_army.zombies[index])
			slot.disabled = slot.zombie.is_out()
			slot.modulate.a = 0.5 if slot.zombie in _line.zombies else 1.0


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
