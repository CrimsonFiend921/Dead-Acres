class_name DailyPanel
extends Dialog
## Shows the week of presents and gives today's.

signal claim_pressed

const CARD := Vector2(196, 200)

var _grid := GridContainer.new()
var _claim := HudStyle.button("Open today's present", Vector2(0, 112), 42)


func _init() -> void:
	super("Daily present", "Later")
	rows.add_child(HudStyle.picture(preload("res://assets/sprites/ui/gift_box.png"), Vector2(170, 170)))
	_grid.columns = 4
	_grid.size_flags_horizontal = SIZE_SHRINK_CENTER
	_grid.add_theme_constant_override("h_separation", 14)
	_grid.add_theme_constant_override("v_separation", 14)
	rows.add_child(_grid)
	rows.add_child(_claim)
	_claim.pressed.connect(func() -> void:
		dismiss()
		claim_pressed.emit())


func open(daily: DailyReward) -> void:
	for old in _grid.get_children():
		_grid.remove_child(old)
		old.queue_free()
	for index in DailyReward.WEEK.size():
		_grid.add_child(_make_day(index, daily.index()))
	popup()


func _make_day(index: int, today: int) -> Control:
	var present := DailyReward.present_at(index)
	var card := PanelContainer.new()
	card.custom_minimum_size = CARD
	card.add_theme_stylebox_override("panel",
		HudStyle.box(HudStyle.SELECTED if index == today else HudStyle.PANEL, HudStyle.BORDER, 5))
	var parts := VBoxContainer.new()
	parts.alignment = BoxContainer.ALIGNMENT_CENTER
	parts.add_child(HudStyle.label("Day %d" % (index + 1), 30))
	parts.add_child(HudStyle.picture(DailyReward.picture(present), Vector2(92, 92)))
	parts.add_child(HudStyle.label("x%s" % HudStyle.number(present["amount"]), 32))
	card.add_child(parts)
	card.modulate.a = 0.4 if index < today else 1.0
	return card
