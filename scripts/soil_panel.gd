class_name SoilPanel
extends Dialog
## Better soil for the plot the player tapped, or for as many plots as the gold is
## enough for. It is opened from a growing crop, or from Tools for the whole farm.

## Improve so many plots to this soil. With one from a tapped plot, it is that plot.
signal bought(soil: int, count: int)

const WIDTH := 820.0

var _soil := Soil.RICH
var _plot_soil := -1
## How many plots there are of each soil.
var _counts: Array[int] = [0, 0, 0]
var _gold := 0
var _level := 1
var _cards: Dictionary[int, PictureCard] = {}
var _picture := HudStyle.picture(null, Vector2(WIDTH, 190))
var _text := HudStyle.paragraph("", 34, WIDTH)
var _one := HudStyle.button("", Vector2(WIDTH, 104), 36)
var _many := HudStyle.button("", Vector2(WIDTH, 104), 36)


func _init() -> void:
	super("Better soil")
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	var group := ButtonGroup.new()
	for soil: int in [Soil.RICH, Soil.GOLDEN]:
		var card := PictureCard.new(Soil.TITLES[soil], Soil.PLOWED[soil])
		card.toggle_mode = true
		card.button_group = group
		card.pressed.connect(_show_soil.bind(soil))
		_cards[soil] = card
		row.add_child(card)
	rows.add_child(row)
	rows.add_child(_picture)
	_text.custom_minimum_size.y = 96.0
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rows.add_child(_text)
	rows.add_child(_one)
	rows.add_child(_many)
	_one.pressed.connect(func() -> void:
		dismiss()
		bought.emit(_soil, 1))
	_many.pressed.connect(func() -> void:
		dismiss()
		bought.emit(_soil, _affordable()))


## `plot_soil` is the soil of the tapped plot, or -1 without one.
func open(counts: Array[int], gold: int, level: int, plot_soil := -1) -> void:
	_counts = counts
	_gold = gold
	_level = level
	_plot_soil = plot_soil
	for soil in _cards:
		if Soil.level_of(soil) > level:
			_cards[soil].set_locked(Soil.level_of(soil))
			_cards[soil].set_enabled(true)
		else:
			_cards[soil].set_note("1 plot" if counts[soil] == 1 else "%d plots" % counts[soil])
	var soil := plot_soil + 1
	if plot_soil < 0:
		soil = Soil.RICH if counts[Soil.PLAIN] > 0 else Soil.GOLDEN
	_show_soil(mini(soil, Soil.TOP))
	popup()


func _show_soil(soil: int) -> void:
	_soil = soil
	for other in _cards:
		_cards[other].set_pressed_no_signal(other == soil)
	_picture.texture = Soil.PLOWED[soil]
	_text.text = Soil.TEXTS[soil]
	var is_open := Soil.level_of(soil) <= _level
	var price := Soil.PRICES[soil]
	_one.visible = is_open and _plot_soil == soil - 1
	_one.text = "This plot for %s gold" % HudStyle.number(price)
	_one.disabled = _gold < price
	var count := _affordable()
	var ready := _counts[soil - 1]
	_many.visible = not _one.visible or ready > 1
	_many.disabled = not is_open or count == 0
	if not is_open:
		_many.text = "From level %d" % Soil.level_of(soil)
	elif ready == 0:
		_many.text = "First, a plot needs rich soil" if soil == Soil.GOLDEN and _counts[Soil.PLAIN] > 0 else "All your plots have it"
	elif count == 0:
		_many.text = "%s gold for each plot" % HudStyle.number(price)
	elif count == ready:
		_many.text = "All %d plots for %s gold" % [count, HudStyle.number(count * price)] if count > 1 else "1 plot for %s gold" % HudStyle.number(price)
	else:
		_many.text = "%d of %d plots for %s gold" % [count, ready, HudStyle.number(count * price)]
	for button: Button in [_one, _many]:
		button.add_theme_font_size_override("font_size", HudStyle.fitting_size(button.text, 36, WIDTH - 60.0))


## How many plots the gold is enough for, of those that are ready for this soil.
func _affordable() -> int:
	@warning_ignore("integer_division")
	return mini(_counts[_soil - 1], _gold / Soil.PRICES[_soil])
