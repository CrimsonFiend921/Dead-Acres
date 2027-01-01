class_name RecordsPanel
extends Dialog
## The High Score screen: the player's own records.

const WIDTH := 760.0
const ALWAYS: Array[StringName] = [&"gold_earned", &"crops_harvested"]


func _init() -> void:
	super("High Score")


func open(records: Records, level: int) -> void:
	for old in rows.get_children():
		rows.remove_child(old)
		old.queue_free()
	rows.add_child(_make_row("Level", level))
	for id in Records.TITLES:
		# What the player hasn't done yet may still be a secret.
		if id in ALWAYS or records.count(id) > 0:
			rows.add_child(_make_row(Records.TITLES[id], records.count(id)))
	popup()


func _make_row(title: String, count: int) -> Control:
	var row := HBoxContainer.new()
	row.custom_minimum_size.x = WIDTH
	var name_label := HudStyle.label(title, 40)
	name_label.size_flags_horizontal = SIZE_EXPAND_FILL
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	row.add_child(name_label)
	row.add_child(HudStyle.label(HudStyle.number(count), 46))
	return row
