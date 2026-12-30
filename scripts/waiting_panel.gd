class_name WaitingPanel
extends Dialog
## The list of what waits for the player. A tap on a line leads there.

const ROW := Vector2(820, 120)
const PICTURE := Vector2(92, 92)

var _mixed := HudStyle.paragraph("", 34, ROW.x)
var _list := VBoxContainer.new()


func _init() -> void:
	super("What's waiting")
	_list.add_theme_constant_override("separation", 12)
	rows.add_child(_list)
	rows.add_child(_mixed)


func open(lines: Array[Dictionary], mixed: String) -> void:
	for old in _list.get_children():
		_list.remove_child(old)
		old.queue_free()
	for line in lines:
		_list.add_child(_make_row(line))
	_mixed.text = mixed
	_mixed.visible = not mixed.is_empty()
	popup()


func _make_row(line: Dictionary) -> Button:
	var button := HudStyle.button("", ROW, 34, HudStyle.PANEL)
	button.name = line["text"]
	button.pressed.connect(func() -> void:
		dismiss()
		line["go"].call())
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 14)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 20)
	button.add_child(row)
	row.add_child(HudStyle.picture(line["picture"], PICTURE))
	var words := HudStyle.paragraph(line["text"], 34, ROW.x - PICTURE.x - 60)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	words.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(words)
	return button
