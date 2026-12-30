class_name ErrandsPanel
extends Dialog
## Where zombies can go for the player, who is on the way, and who would go next.

signal send_pressed(id: StringName)
signal send_all_pressed

const ROW_SIZE := Vector2(900, 190)
const PICTURE_SIZE := Vector2(130, 140)
const SEND_SIZE := Vector2(210, 104)

var _army: Army
var _next: Zombie
var _who := HudStyle.paragraph("", 32, ROW_SIZE.x)
var _all := HudStyle.button("Send to every place", Vector2(ROW_SIZE.x, 104), 38)
var _status: Dictionary[StringName, Label] = {}
var _faces: Dictionary[StringName, TextureRect] = {}
var _sends: Dictionary[StringName, Button] = {}
var _pictures: Dictionary[StringName, TextureRect] = {}
var _refresh_in := 0.0


func _init() -> void:
	super(Errands.TITLE)
	rows.add_child(_who)
	for id in Errands.ALL:
		rows.add_child(_make_row(id))
	_all.pressed.connect(send_all_pressed.emit)
	rows.add_child(_all)


func open(army: Army, next: Zombie) -> void:
	refresh(army, next)
	popup()


## `next` is who would go now, or null if nobody is free.
func refresh(army: Army, next: Zombie) -> void:
	_army = army
	_next = next
	_who.text = "They are gone for 8 hours. Zombies with a job and those in the line for the invasion stay here."
	_who.text += "\nNext to go: %s" % next.title() if next else "\nNobody is free right now."
	for id in _sends:
		_pictures[id].texture = Errands.picture(id)
	_show()


func _show() -> void:
	_refresh_in = 1.0
	var is_place_free := false
	for id in _sends:
		var runner := Errands.runner(id, _army)
		is_place_free = is_place_free or runner == null
		_sends[id].visible = runner == null
		_sends[id].disabled = _next == null
		_faces[id].visible = runner != null
		_status[id].text = Errands.ALL[id]["text"]
		if runner:
			_faces[id].texture = ZombieTypes.portrait(runner.type)
			_status[id].text = "%s is back in %s." % [runner.title(), PlotSign.brief_time(runner.seconds_out())]
	_all.disabled = _next == null or not is_place_free


func _process(delta: float) -> void:
	_refresh_in -= delta
	if visible and _refresh_in <= 0.0:
		_show()


func _make_row(id: StringName) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = ROW_SIZE
	var style := HudStyle.box(HudStyle.PANEL, HudStyle.BORDER, 5)
	style.set_content_margin_all(16)
	card.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	card.add_child(row)
	_pictures[id] = HudStyle.picture(null, PICTURE_SIZE)
	row.add_child(_pictures[id])
	var words := VBoxContainer.new()
	words.size_flags_horizontal = SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(words)
	words.add_child(HudStyle.label(Errands.ALL[id]["title"], 38))
	_status[id] = HudStyle.label("", 29)
	_status[id].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(_status[id])
	_faces[id] = HudStyle.picture(null, Vector2(SEND_SIZE.x, 140))
	row.add_child(_faces[id])
	_sends[id] = HudStyle.button("Send", SEND_SIZE, 38)
	_sends[id].name = "Send_%s" % id
	_sends[id].size_flags_vertical = SIZE_SHRINK_CENTER
	_sends[id].pressed.connect(func() -> void: send_pressed.emit(id))
	row.add_child(_sends[id])
	return card
