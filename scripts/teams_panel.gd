class_name TeamsPanel
extends Dialog
## All zombie teams: who belongs to each, and what it does. A tap on one puts it at
## the front of the line.

signal team_pressed(id: StringName)

const ROW_SIZE := Vector2(900, 158)
const FACE_SIZE := Vector2(104, 112)
const FACES_WIDTH := 336.0
const GAP := 12
const HIDDEN := Color(0.1, 0.07, 0.04, 0.75)
const MISSING := Color(1, 1, 1, 0.4)

var _list := VBoxContainer.new()


func _init() -> void:
	super("Zombie teams")
	_list.add_theme_constant_override("separation", GAP)
	rows.add_child(_list)


func open(army: Army, line: Array[Zombie]) -> void:
	for old in _list.get_children():
		_list.remove_child(old)
		old.queue_free()
	for id in Teams.ALL:
		_list.add_child(_make_row(id, army, line))
	popup()


func _make_row(id: StringName, army: Army, line: Array[Zombie]) -> Button:
	var team := Teams.ALL[id]
	var is_on := Teams.is_complete(id, line)
	var card := HudStyle.button("", ROW_SIZE, 34, HudStyle.SELECTED if is_on else HudStyle.CARD)
	card.name = team["title"]
	card.disabled = not is_on and Teams.pick(id, army.zombies).is_empty()
	card.pressed.connect(func() -> void: team_pressed.emit(id))
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 16)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 16)
	card.add_child(row)
	var faces := HBoxContainer.new()
	faces.custom_minimum_size.x = FACES_WIDTH
	faces.alignment = BoxContainer.ALIGNMENT_CENTER
	faces.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(faces)
	for kind: StringName in team.get("kinds", []):
		var face := HudStyle.picture(ZombieTypes.portrait.bind(kind), FACE_SIZE)
		var has_kind := army.zombies.any(func(zombie: Zombie) -> bool: return zombie.type == kind)
		if not has_kind:
			face.modulate = MISSING if army.grown.get(kind, 0) > 0 else HIDDEN
		faces.add_child(face)
	if not team.has("kinds"):
		faces.add_child(HudStyle.label("3 x" if team.has("same") else "7 x", 60))
		faces.add_child(HudStyle.picture(ZombieTypes.portrait(&"shambo"), FACE_SIZE))
	var words := VBoxContainer.new()
	words.size_flags_horizontal = SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(words)
	words.add_theme_constant_override("separation", 0)
	words.add_child(HudStyle.label(team["title"], 34))
	var text := HudStyle.label(team["text"], 25)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(text)
	return card
