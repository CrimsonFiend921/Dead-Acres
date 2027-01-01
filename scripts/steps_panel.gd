class_name StepsPanel
extends Dialog
## One topic of How to play, step by step, with a number before every step.

const WIDTH := 820.0
const NUMBER_SIZE := Vector2(74, 74)

var _steps := VBoxContainer.new()


func _init() -> void:
	super()
	_steps.add_theme_constant_override("separation", 14)
	rows.add_child(_steps)


## `topic` is a title in HowToPanel.PARTS.
func open(topic: String) -> void:
	set_title(topic)
	for step in _steps.get_children():
		_steps.remove_child(step)
		step.queue_free()
	var texts := HowToSteps.of(topic, Rewards.level)
	for index in texts.size():
		_steps.add_child(_make_step(index + 1, texts[index]))
	popup()


func _make_step(number: int, text: String) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size.x = WIDTH
	card.mouse_filter = MOUSE_FILTER_PASS
	var style := HudStyle.box(HudStyle.PANEL, HudStyle.BORDER, 5)
	style.set_content_margin_all(16)
	card.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	card.add_child(row)
	var badge := HudStyle.label(str(number), 40)
	badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.custom_minimum_size = NUMBER_SIZE
	badge.size_flags_vertical = SIZE_SHRINK_CENTER
	var circle := StyleBoxFlat.new()
	circle.bg_color = HudStyle.SELECTED
	circle.border_color = HudStyle.BORDER
	circle.set_border_width_all(4)
	circle.set_corner_radius_all(roundi(NUMBER_SIZE.x / 2.0))
	badge.add_theme_stylebox_override("normal", circle)
	row.add_child(badge)
	var words := HudStyle.paragraph(text, 34, WIDTH - NUMBER_SIZE.x - 60.0)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	words.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(words)
	return card
