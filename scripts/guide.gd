class_name Guide
extends PanelContainer
## Shows new players the next thing to do, from the first barn to the first
## invasion. Steps the player has already taken are skipped.

signal skipped

const TEXT_WIDTH := 540.0

var is_done := false

var _text := HudStyle.paragraph("", 34, TEXT_WIDTH)
var _steps: Array[Dictionary] = []


func _init() -> void:
	var style := HudStyle.box(HudStyle.CARD, HudStyle.BORDER, 6)
	style.set_content_margin_all(18)
	add_theme_stylebox_override("panel", style)
	mouse_filter = MOUSE_FILTER_STOP
	var parts := VBoxContainer.new()
	parts.add_theme_constant_override("separation", 10)
	parts.add_child(_text)
	var skip := HudStyle.button("Skip the guide", Vector2(260, 66), 26, HudStyle.PANEL)
	skip.size_flags_horizontal = SIZE_SHRINK_CENTER
	skip.pressed.connect(func() -> void:
		is_done = true
		hide()
		skipped.emit())
	parts.add_child(skip)
	add_child(parts)


## `is_taken` says whether the player has done it.
func add_step(text: String, is_taken: Callable) -> void:
	_steps.append({"text": text, "is_taken": is_taken})


func refresh() -> void:
	if is_done:
		hide()
		return
	for step in _steps:
		if not step["is_taken"].call():
			_text.text = step["text"]
			show()
			reset_size()
			return
	is_done = true
	hide()
