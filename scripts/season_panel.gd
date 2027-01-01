class_name SeasonPanel
extends Dialog
## The season clock up close: the season now, when the next one begins, and what each of them
## does on the farm. A tap on a quarter of the clock shows that season.

const WIDTH := 820.0
const DIAL := 440.0
const PICTURE_SIZE := Vector2(110, 110)
const CROP_SIZE := Vector2(84, 84)
## The crop that is only sold then comes first, then the weather, then how the farm looks.
const EFFECTS: Dictionary[StringName, Array] = {
	&"spring": ["The shop sells strawberry seeds only in spring.",
		"Rain falls now and then. Growing crops ripen 10% sooner.", "Petals float over your farm when it is clear."],
	&"summer": ["The shop sells melon seeds only in summer.",
		"Rain falls now and then. Growing crops ripen 10% sooner.", "Fireflies come out on clear nights."],
	&"autumn": ["The shop sells grape seeds only in autumn.",
		"Rain falls now and then. Growing crops ripen 10% sooner.", "Colorful leaves drift over your farm when it is clear."],
	&"winter": ["The shop sells frost cabbage seeds only in winter.",
		"Snow falls instead of rain. Growing crops ripen 10% sooner.", "Snow lies on your grass, buildings and decorations all week."],
}
## For a crop that is still locked.
const SECRET := "This season has a crop of its own."
## The title when a season has just begun.
const NEWS: Dictionary[StringName, String] = {
	&"spring": "Spring is here!", &"summer": "Summer is here!", &"autumn": "Autumn is here!", &"winter": "Winter is here!",
}
const LOOKS: Dictionary[StringName, String] = {
	&"spring": "drift/petal_pink.png", &"summer": "drift/firefly.png", &"autumn": "drift/leaf_oak.png", &"winter": "weather/snow.png",
}

var dial := SeasonDial.new(DIAL)
var season: StringName = &""

var _layout := BoxContainer.new()
var _words := VBoxContainer.new()
var _name := HudStyle.label("", 54)
var _when := HudStyle.label("", 36)
var _effects := VBoxContainer.new()
var _level := 1


func _init() -> void:
	super("Seasons")
	_layout.vertical = true
	_layout.add_theme_constant_override("separation", 20)
	rows.add_child(_layout)
	_layout.add_child(dial)
	_words.add_theme_constant_override("separation", 8)
	_words.size_flags_horizontal = SIZE_EXPAND_FILL
	_layout.add_child(_words)
	_words.add_child(_name)
	_words.add_child(_when)
	_effects.add_theme_constant_override("separation", 12)
	_words.add_child(_effects)
	_words.add_child(HudStyle.paragraph("Tap the clock to see the other seasons.", 30, WIDTH))
	dial.season_tapped.connect(show_season)


## Tells that a new season has begun.
func announce(level: int) -> void:
	open(level)
	set_title(NEWS[season])


func open(level: int) -> void:
	set_title("Seasons")
	_level = level
	show_season(Seasons.now())
	popup()


func show_season(which: StringName) -> void:
	season = which
	dial.chosen = which
	_name.text = Seasons.TITLES[which]
	var days := Seasons.days_until(which, Time.get_unix_time_from_system())
	if which == Seasons.now():
		_when.text = "It is now, and today is its last day." if days <= 1 else "It is now, for %d more days." % days
	else:
		_when.text = "It begins tomorrow." if days <= 1 else "It begins in %d days." % days
	for old in _effects.get_children():
		_effects.remove_child(old)
		old.queue_free()
	var crop := Seasons.CROPS[which]
	var texts: Array = EFFECTS[which]
	var is_hidden := Secret.is_hidden(crop, _level)
	_effects.add_child(_make_row(Secret.box(Sprites.crop(crop), PICTURE_SIZE) if is_hidden else HudStyle.picture(Sprites.crop(crop), PICTURE_SIZE), SECRET if is_hidden else texts[0]))
	_effects.add_child(_make_crops("Quick", HudStyle.picture(PictureCard.QUICK, PICTURE_SIZE), "These crops grow 25% faster:", which))
	_effects.add_child(_make_crops("Scarce", _make_tag(), "These crops sell for 20% more:", Seasons.peak(which)))
	_effects.add_child(_make_row(HudStyle.picture(Weather.picture(Weather.SNOW if which == &"winter" else Weather.RAIN), PICTURE_SIZE), texts[1]))
	_effects.add_child(_make_row(HudStyle.picture(Sprites.texture(LOOKS[which]), PICTURE_SIZE), texts[2]))


## On a phone on its side the clock stands to the left of the words.
func _fit_screen() -> void:
	_layout.vertical = not Shape.is_wide(self)
	super()


func _make_row(picture: Control, text: String) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size.x = WIDTH
	var style := HudStyle.box(HudStyle.PANEL, HudStyle.BORDER, 5)
	style.set_content_margin_all(14)
	card.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	card.add_child(row)
	row.add_child(picture)
	var lines := VBoxContainer.new()
	lines.size_flags_horizontal = SIZE_EXPAND_FILL
	lines.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(lines)
	var words := HudStyle.paragraph(text, 34, WIDTH - PICTURE_SIZE.x - 60.0)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	lines.add_child(words)
	return card


func _make_tag() -> Control:
	var place := CenterContainer.new()
	place.custom_minimum_size = PICTURE_SIZE
	place.add_child(HudStyle.tag(Seasons.SCARCE_SIGN, 40))
	return place


## The crops that belong to `of`, below what happens to them. Those the player can't plant yet are dark.
func _make_crops(title: String, picture: Control, text: String, of: StringName) -> Control:
	var card := _make_row(picture, text)
	var crops := HBoxContainer.new()
	crops.name = title
	crops.add_theme_constant_override("separation", 10)
	for id in Seasons.OF_CROP:
		if Seasons.OF_CROP[id] == of:
			crops.add_child(Secret.box(Sprites.crop(id), CROP_SIZE) if Secret.is_hidden(id, _level) else HudStyle.picture(Sprites.crop(id), CROP_SIZE))
	card.get_child(0).get_child(1).add_child(crops)
	return card
