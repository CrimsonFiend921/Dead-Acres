class_name HomecomingPanel
extends Dialog
## Welcomes the player back, with what grew and what the zombies did meanwhile.

const ROW := Vector2(820, 112)
const PICTURE := Vector2(92, 92)
const MOST_ROWS := 8

var _away := HudStyle.paragraph("", 36, ROW.x)
var _list := VBoxContainer.new()


func _init() -> void:
	super("Welcome back!", "To the farm")
	rows.add_child(_away)
	_list.add_theme_constant_override("separation", 12)
	rows.add_child(_list)


func open(seconds: float, lines: Array[Dictionary]) -> void:
	_away.text = "You were away for %s." % PlotSign.brief_time(int(seconds))
	for old in _list.get_children():
		_list.remove_child(old)
		old.queue_free()
	for line in lines.slice(0, MOST_ROWS):
		_list.add_child(_make_row(line["picture"], line["text"]))
	popup()


func _make_row(picture: Texture2D, text: String) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = ROW
	var style := HudStyle.box(HudStyle.PANEL, HudStyle.BORDER, 5)
	style.set_content_margin_all(10)
	card.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	card.add_child(row)
	row.add_child(HudStyle.picture(picture, PICTURE))
	var words := HudStyle.paragraph(text, 34, ROW.x - PICTURE.x - 40)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	words.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(words)
	return card
