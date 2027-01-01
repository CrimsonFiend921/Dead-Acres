class_name TeamsPanel
extends Dialog
## All zombie teams: who belongs to each, and what it does. A tap on one puts it at
## the front of the line.

signal team_pressed(id: StringName)

const ROW_SIZE := Vector2(900, 158)
const FACE_SIZE := Vector2(104, 112)
const FACES_WIDTH := 336.0
const GAP := 12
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
		var hidden: Array = Teams.kinds(id).filter(func(kind: StringName) -> bool: return Secret.is_hidden(kind, army.level) and army.grown.get(kind, 0) == 0)
		_list.add_child(_make_row(id, army, line) if hidden.is_empty() or Teams.is_complete(id, line)
				else Secret.row((hidden if Teams.ALL[id].has("different") else Teams.kinds(id)).map(func(kind: StringName) -> Callable: return ZombieTypes.picture.bind(kind)), ROW_SIZE))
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
		var is_known: bool = army.grown.get(kind, 0) > 0
		var face := HudStyle.picture((ZombieTypes.portrait if is_known else ZombieTypes.picture).bind(kind), FACE_SIZE)
		var has_kind := army.zombies.any(func(zombie: Zombie) -> bool: return zombie.type == kind)
		if not has_kind:
			face.modulate = MISSING if is_known else Secret.SHAPE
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
