class_name PictureCard
extends Button
## A card in a menu: a picture with a name under it, and a plaque at the bottom with
## a price or a short note. Orange is for sale, green belongs to the player, gray
## can't be had right now, and gold is chosen.

const CARD_SIZE := Vector2(296, 322)
## The plaque looks out from under the card this far.
const PLAQUE_BELOW := 22.0
const PICTURE_RECT := Rect2(40, 38, 216, 150)
const NAME_RECT := Rect2(30, 190, 236, 50)
const NAME_SIZE := 34
## With a detail under the name both move up, and the picture gets lower.
const LOW_PICTURE := 126.0
const HIGH_NAME_TOP := 164.0
## A name in two lines, between the lower picture and the hooks of the plaque.
const TWO_LINES := Rect2(26, 160, 244, 78)
const TWO_LINES_SIZE := 28
const DETAIL_RECT := Rect2(28, 208, 240, 36)
const PLAQUE := Vector2(208, 74)
const NOTE_SIZE := 34
const SEASON_SIZE := Vector2(66, 66)
const BONUS_SIZE := Vector2(52, 52)
const TAG_TEXT := 30
const QUICK := preload("res://assets/sprites/hud/timer.png")
const BRAINS := " brains"
## Notes about what the player has. "You have 3" and "2 grown" are such notes too.
const OWNED: Array[String] = ["Yours", "Wearing", "Wear it", "Chosen", "Choose it", "Free", "Built", "Complete", "Your farm"]
const UNKNOWN := "Not found"
const STYLES: Array[StringName] = [&"normal", &"hover", &"disabled", &"pressed", &"hover_pressed"]
## Where the shape of something locked is.
const SHAPE_RECT := Rect2(46, 62, 204, 176)
const DIMMED := Color(0.5, 0.47, 0.47, 0.9)

var _picture: LazyPicture
var _name := HudStyle.label("", NAME_SIZE)
var _plaque := PanelContainer.new()
var _note := HBoxContainer.new()
var _note_text := HudStyle.label("", NOTE_SIZE)
var _coin := HudStyle.coin(42)
var _brain := HudStyle.picture(preload("res://assets/sprites/ui/brain_icon.png"), Vector2(46, 42))
var _price := HudStyle.label("", NOTE_SIZE)
var _detail: Label
var _badge := HudStyle.label("", 38)
## The season of a crop, and under it what that means now: faster, or more gold.
var _season: TextureRect
var _bonus: TextureRect
var _tag: Control
var _lock := HudStyle.picture(preload("res://assets/sprites/ui/lock.png"), Vector2(64, 80))
## What the note says about the card.
var _look := &"card"
var _is_pale := false
## Another picture for the shape of something locked, where the usual one has a name on it.
var silhouette: Variant = null
## Locked: only a shape in a chained box, see Secret.
var _is_secret := false
var _title := ""
var _art: Variant
var _usual_place := Rect2()
## What it wears right now, to change only when it has to.
var _worn := ""


## `texture` is a picture, or a Callable that gives one, see LazyPicture.
func _init(title: String, texture: Variant) -> void:
	custom_minimum_size = CARD_SIZE
	focus_mode = FOCUS_NONE
	HudStyle.squash(self)
	# The name has its own label. This one only tells the button's name.
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_disabled_color"]:
		add_theme_color_override(color_name, Color.TRANSPARENT)
	add_theme_font_size_override("font_size", 8)
	clip_text = true
	_art = texture
	_picture = LazyPicture.new(texture)
	_picture.position = PICTURE_RECT.position
	_picture.size = PICTURE_RECT.size
	add_child(_picture)
	_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Stall.whiten(_name, 12)
	add_child(_name)
	rename(title)
	_note.mouse_filter = MOUSE_FILTER_IGNORE
	_note.alignment = BoxContainer.ALIGNMENT_CENTER
	_note.add_theme_constant_override("separation", 6)
	for part: Control in [_note_text, _price, _coin, _brain]:
		_note.add_child(part)
		if part is Label:
			Stall.whiten(part)
	_plaque.mouse_filter = MOUSE_FILTER_IGNORE
	_plaque.position = Vector2((CARD_SIZE.x - PLAQUE.x) / 2.0, CARD_SIZE.y - PLAQUE.y)
	_plaque.size = PLAQUE
	_plaque.custom_minimum_size = PLAQUE
	_plaque.add_child(_note)
	_plaque.hide()
	add_child(_plaque)
	HudStyle.outline(_badge, 14)
	_badge.position = Vector2(26, 24)
	_badge.hide()
	add_child(_badge)
	_lock.position = Vector2(CARD_SIZE.x - 92, 24)
	_lock.hide()
	add_child(_lock)
	_dress()


func rename(title: String) -> void:
	_title = title
	text = "" if _is_secret else title
	_name.text = title
	_name.add_theme_font_size_override("font_size", HudStyle.fitting_size(title, NAME_SIZE, NAME_RECT.size.x - 12.0))
	_name.position = Vector2(NAME_RECT.position.x, NAME_RECT.position.y if _detail == null else HIGH_NAME_TOP)
	_name.size = NAME_RECT.size


## For a long name: in two lines, under a lower picture. It gets smaller until it fits.
func use_two_lines() -> void:
	_picture.size.y = LOW_PICTURE
	_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_name.add_theme_constant_override("line_spacing", -4)
	var words := String(TranslationServer.translate(_title))
	var letters := HudStyle.text_size(TWO_LINES_SIZE)
	while letters > 16 and ThemeDB.fallback_font.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_CENTER, TWO_LINES.size.x - 12.0, letters).y > TWO_LINES.size.y:
		letters -= 1
	_name.add_theme_font_size_override("font_size", letters)
	_name.position = TWO_LINES.position
	_name.size = TWO_LINES.size


func set_enabled(enabled: bool) -> void:
	_reveal()
	disabled = not enabled
	_is_pale = false
	_lock.hide()
	_picture.modulate = Color.WHITE if enabled else DIMMED
	_name.modulate.a = 1.0 if enabled else 0.75
	if _detail:
		_detail.modulate.a = _name.modulate.a
	_dress()


## Costs more than the player has, but it still can be tapped.
func set_pale(pale: bool) -> void:
	set_enabled(true)
	_is_pale = pale
	_dress()


## Another picture on the same card, given like the first one.
func show_picture(texture: Variant) -> void:
	_art = texture
	_picture.show_picture(texture)


func tint_picture(color: Color) -> void:
	_picture.self_modulate = color


func paint_picture(painted: Material) -> void:
	_picture.material = painted


## Writes a few words on the plaque. An amount of brains gets their picture.
func set_note(note: String) -> void:
	_reveal()
	_look = &"card_owned" if note in OWNED or note.begins_with("You have ") or note.ends_with(" grown") \
			else &"card_locked" if note == UNKNOWN else &"card"
	_brain.visible = note.ends_with(BRAINS)
	note = note.trim_suffix(BRAINS)
	_note_text.text = note
	_note_text.visible = not note.is_empty()
	_note_text.add_theme_font_size_override("font_size", HudStyle.fitting_size(note, NOTE_SIZE, PLAQUE.x - 44.0))
	_coin.hide()
	_price.hide()
	_plaque.show()
	_dress()


## A smaller line under the name.
func set_detail(detail: String) -> void:
	if _detail == null:
		_detail = HudStyle.label("", 25)
		_detail.position = DETAIL_RECT.position
		_detail.size = DETAIL_RECT.size
		Stall.whiten(_detail, 9)
		add_child(_detail)
		_picture.size.y = LOW_PICTURE
		_name.position.y = HIGH_NAME_TOP
	_detail.text = detail
	_detail.add_theme_font_size_override("font_size", HudStyle.fitting_size(detail, 27, DETAIL_RECT.size.x - 10.0))


## Shows a price on the plaque, after an optional word or two.
func set_price(price: int, before := "") -> void:
	set_note(before)
	_price.text = HudStyle.number(price)
	var room := PLAQUE.x - 84.0
	if not before.is_empty():
		var needed := HudStyle.text_width(before, NOTE_SIZE) + HudStyle.text_width(_price.text, NOTE_SIZE) + 6.0
		var smaller := mini(NOTE_SIZE, floori(NOTE_SIZE * room / needed))
		_note_text.add_theme_font_size_override("font_size", smaller)
		_price.add_theme_font_size_override("font_size", smaller)
	else:
		_price.add_theme_font_size_override("font_size", HudStyle.fitting_size(_price.text, NOTE_SIZE, room))
	_coin.show()
	_price.show()


## For something the player's level hasn't opened yet: a dark shape in a chained box, and nothing
## else. It stays like that until the card gets a note, a price or is enabled.
func set_locked() -> void:
	set_enabled(false)
	_is_secret = true
	text = ""
	for part: Control in [_name, _plaque, _badge, _detail, _season]:
		if part:
			part.hide()
	_usual_place = Rect2(_picture.position, _picture.size)
	_picture.position = SHAPE_RECT.position
	_picture.size = SHAPE_RECT.size
	_picture.modulate = Secret.SHAPE
	if silhouette != null:
		_picture.show_picture(silhouette)
	_lock.show()


func is_locked() -> bool:
	return _is_secret


func _reveal() -> void:
	if not _is_secret:
		return
	_is_secret = false
	text = _title
	_name.show()
	if _detail:
		_detail.show()
	_lock.hide()
	_picture.position = _usual_place.position
	_picture.size = _usual_place.size
	_picture.modulate = Color.WHITE
	if silhouette != null:
		_picture.show_picture(_art)


## Shows how many the player owns on the picture, or nothing for zero.
func set_badge(count: int) -> void:
	_badge.text = "x%d" % count
	_badge.visible = count > 0 and not _is_secret


## The sign of a crop's season at the upper right. Below it is a stopwatch while the crop
## ripens sooner, or a green tag while it sells for more.
func set_season(season: StringName, is_quick: bool, is_scarce: bool) -> void:
	if _season == null:
		_season = HudStyle.picture(Seasons.picture(season), SEASON_SIZE)
		_season.position = Vector2(CARD_SIZE.x - SEASON_SIZE.x - 20.0, 22)
		_season.size = SEASON_SIZE
		add_child(_season)
		_bonus = HudStyle.picture(QUICK, BONUS_SIZE)
		_bonus.position = Vector2(SEASON_SIZE.x - BONUS_SIZE.x + 10.0, SEASON_SIZE.y - 18.0)
		_bonus.size = BONUS_SIZE
		_season.add_child(_bonus)
		_tag = HudStyle.tag(Seasons.SCARCE_SIGN, TAG_TEXT)
		_season.add_child(_tag)
		_tag.position = Vector2(SEASON_SIZE.x + 10.0 - _tag.get_combined_minimum_size().x, SEASON_SIZE.y - 10.0)
	_season.show()
	_season.texture = Seasons.picture(season)
	_bonus.visible = is_quick
	_tag.visible = is_scarce


func _dress() -> void:
	var look := &"card_locked" if disabled else _look
	var plaque := &"plate_locked" if disabled or _is_pale or _look == &"card_locked" else &"plate_owned" if _look == &"card_owned" else &"plate"
	if _worn == look + plaque:
		return
	_worn = look + plaque
	for style_name in STYLES:
		var style := Stall.box(&"card_chosen" if style_name in [&"pressed", &"hover_pressed"] else look, 0, 0)
		style.expand_margin_bottom = -PLAQUE_BELOW
		add_theme_stylebox_override(style_name, style)
	var plate := Stall.box(plaque, 4, 0)
	# The hooks are at the top.
	plate.content_margin_top = 12.0
	_plaque.add_theme_stylebox_override("panel", plate)
