class_name ZombiePanel
extends Dialog
## Everything about one zombie: what it can do, its job on the farm, and what it
## eats before the next invasion.

signal feed_pressed(zombie: Zombie, crop_id: StringName)
signal job_pressed(zombie: Zombie)
signal wake_pressed(zombie: Zombie)
signal hat_pressed(zombie: Zombie)
signal train_pressed(zombie: Zombie)
signal nature_pressed(zombie: Zombie)
signal favorite_pressed(zombie: Zombie)
signal release_pressed(zombie: Zombie)
signal name_given

const TEXT_WIDTH := 820.0
const PORTRAIT := 210.0
## The name, the stars and the numbers stand beside the portrait.
const BESIDE := TEXT_WIDTH - PORTRAIT - 14.0
const MEAL_SIZE := Vector2(262, 116)

## Training shows once the player has reached its level.
var can_train := false
var gold := 0
var _zombie: Zombie
var _barn: Barn
var _portrait := HudStyle.picture(null, Vector2(PORTRAIT, PORTRAIT))
var _name := LineEdit.new()
var _stars := StarRow.new(46)
var _stats := HudStyle.label("", 36)
var _about := HudStyle.paragraph("", 34, TEXT_WIDTH)
var _job := HudStyle.button("", Vector2(TEXT_WIDTH, 96), 34)
var _hat := HudStyle.button("", Vector2(TEXT_WIDTH / 2.0 - 8.0, 104), 34, HudStyle.PANEL)
var _nature := HudStyle.button("", Vector2(TEXT_WIDTH / 2.0 - 8.0, 104), 34, HudStyle.PANEL)
var _is_sure_of_nature := false
var _train := HudStyle.button("", Vector2(TEXT_WIDTH, 124), 34, HudStyle.SELECTED)
var _wake := HudStyle.button("", Vector2(TEXT_WIDTH, 96), 36, HudStyle.SELECTED)
var _feed_title := HudStyle.paragraph("", 32, TEXT_WIDTH)
var _meals := GridContainer.new()
## More than two rows of meals scroll, or one if there is a lot to read.
var _meal_list := ScrollContainer.new()
var _meal_cards: Dictionary[StringName, PictureCard] = {}
var _favorite := SettingsPanel.make_switch("", Vector2(TEXT_WIDTH / 2.0 - 8.0, 88))
var _release := HudStyle.button("", Vector2(TEXT_WIDTH / 2.0 - 8.0, 88), 32, HudStyle.STOP)


func _init() -> void:
	super()
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	var beside := VBoxContainer.new()
	beside.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_child(_portrait)
	top.add_child(beside)
	rows.add_child(top)
	_name.max_length = Zombie.NAME_LENGTH
	_name.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.custom_minimum_size = Vector2(BESIDE, 84)
	_name.add_theme_font_size_override("font_size", HudStyle.text_size(38))
	_name.add_theme_color_override("font_color", HudStyle.TEXT)
	_name.add_theme_color_override("caret_color", HudStyle.TEXT)
	_name.add_theme_color_override("font_placeholder_color", HudStyle.FADED_TEXT)
	for style_name: String in ["normal", "focus"]:
		_name.add_theme_stylebox_override(style_name, HudStyle.box(HudStyle.PANEL, HudStyle.BORDER, 4))
	_name.placeholder_text = "Tap to give it a name"
	_name.text_submitted.connect(func(_text: String) -> void: _name.release_focus())
	_name.focus_exited.connect(_rename)
	beside.add_child(_name)
	_stars.most = Zombie.RANKS.size()
	beside.add_child(_stars)
	beside.add_child(_stats)
	rows.add_child(_about)
	rows.add_child(_wake)
	rows.add_child(_train)
	rows.add_child(_job)
	var pair := HBoxContainer.new()
	pair.add_theme_constant_override("separation", 16)
	for half: Button in [_hat, _nature]:
		half.size_flags_horizontal = SIZE_EXPAND_FILL
	pair.add_child(_hat)
	pair.add_child(_nature)
	rows.add_child(pair)
	_nature.name = "Personality"
	_nature.pressed.connect(_ask_nature)
	rows.add_child(_feed_title)
	_meals.columns = 3
	_meals.add_theme_constant_override("h_separation", 6)
	_meals.add_theme_constant_override("v_separation", 14)
	_meals.size_flags_horizontal = SIZE_SHRINK_CENTER | SIZE_EXPAND
	_meal_list.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_meal_list.scroll_deadzone = 20
	_meal_list.add_child(_meals)
	rows.add_child(_meal_list)
	var last := HBoxContainer.new()
	last.add_theme_constant_override("separation", 16)
	for half: Button in [_favorite, _release]:
		half.size_flags_horizontal = SIZE_EXPAND_FILL
		last.add_child(half)
	_favorite.name = "Favorite"
	rows.add_child(last)
	_job.pressed.connect(func() -> void: job_pressed.emit(_zombie))
	_train.pressed.connect(func() -> void: train_pressed.emit(_zombie))
	_hat.pressed.connect(func() -> void: hat_pressed.emit(_zombie))
	_wake.pressed.connect(func() -> void: wake_pressed.emit(_zombie))
	_favorite.pressed.connect(func() -> void: favorite_pressed.emit(_zombie))
	_release.pressed.connect(func() -> void: release_pressed.emit(_zombie))


## `crops` maps a crop id to its display name.
func setup(crops: Dictionary[StringName, String]) -> void:
	for id in crops:
		var card := PictureCard.new(crops[id], Sprites.crop.bind(id))
		card.mouse_filter = MOUSE_FILTER_PASS
		card.pressed.connect(func() -> void: feed_pressed.emit(_zombie, id))
		_meal_cards[id] = card
		_meals.add_child(card)


func open(zombie: Zombie, barn: Barn, brains: int) -> void:
	_zombie = zombie
	_is_sure_of_nature = false
	_name.text = zombie.name
	refresh(barn, brains)
	popup()


func refresh(barn: Barn, brains: int) -> void:
	_barn = barn
	set_title(_zombie.title())
	_portrait.texture = ZombieTypes.portrait(_zombie.type)
	_stats.text = "Health %d     Damage %d     Speed %d" % [
		roundi(_zombie.stat("health")), roundi(_zombie.stat("damage")), roundi(_zombie.stat("speed") * 10)]
	_stats.add_theme_font_size_override("font_size", HudStyle.fitting_size(_stats.text, 34, BESIDE))
	var about := ZombieTypes.ALL[_zombie.type]
	_about.text = about["ability"] if _zombie.name.is_empty() else "%s\n%s" % [_zombie.kind(), about["ability"]]
	if not _zombie.mutation.is_empty():
		var mutation := ZombieTypes.MUTATIONS[_zombie.mutation]
		_about.text += "\n%s: %s." % [mutation["title"], mutation["text"]]
	if not _zombie.nature.is_empty():
		_about.text += "\n" + Natures.text(_zombie.nature)
	_about.text += "\nTap in battle for %s: %s." % [about["move"], about["move_text"]]
	_stars.stars = _zombie.rank()
	if _zombie.rank() < Zombie.RANKS.size():
		var missing := Zombie.RANKS[_zombie.rank()] - _zombie.wins
		_about.text += "\n%d more %s for the next star." % [missing, "win" if missing == 1 else "wins"]
	var price := _zombie.training_price()
	_train.visible = can_train
	_train.disabled = price == 0 or gold < price
	if price == 0:
		_train.text = "Fully trained"
	else:
		_train.text = "Buy training for %s gold\n+%d%% health and damage (%d of %d)" % [HudStyle.number(price),
			roundi(Zombie.TRAINING_BONUS * 100.0), _zombie.training, Zombie.training_limit]
	var is_out := _zombie.is_out()
	_wake.visible = is_out
	_wake.text = "Knocked out for %s. Wake now for 1 brain" % PlotSign.brief_time(_zombie.seconds_out())
	_wake.disabled = brains < 1
	if not _zombie.errand.is_empty():
		_show_errand()
	_job.visible = not is_out
	_job.text = ("Helping: %s" if _zombie.is_helping else "Off duty. %s") % ZombieTypes.jobs(_zombie.type, _zombie.mutation)
	_job.add_theme_font_size_override("font_size", HudStyle.fitting_size(_job.text, 34, TEXT_WIDTH - 60.0))
	HudStyle.style_button(_job, HudStyle.GO if _zombie.is_helping else HudStyle.PANEL)
	_hat.text = "Hat: %s\nTap to change" % (Outfit.CLOTHES[_zombie.hat]["title"].to_lower() if not _zombie.hat.is_empty() else "none")
	_hat.add_theme_font_size_override("font_size", 30)
	_nature.add_theme_font_size_override("font_size", 30)
	_nature.text = "Tap again to pay\n%d brains" % Natures.PRICE if _is_sure_of_nature else "New personality\n%d brains" % Natures.PRICE
	_nature.disabled = brains < Natures.PRICE
	if _zombie.meal.is_empty():
		_feed_title.text = "Feed it a crop from the barn, for the next invasion:"
	else:
		_feed_title.text = "Fed for the next invasion: %s." % ZombieTypes.MEALS[_zombie.meal]["text"]
	var shown := 0
	for id in _meal_cards:
		var held: int = barn.crops.get(id, 0) if barn else 0
		_meal_cards[id].set_note(ZombieTypes.MEALS[id]["text"])
		_meal_cards[id].set_badge(held)
		_meal_cards[id].visible = held > 0
		shown += int(held > 0)
	if shown == 0 and _zombie.meal.is_empty():
		_feed_title.text = "Harvest something and you can feed it here before an invasion."
	_meal_list.visible = shown > 0 and _zombie.meal.is_empty()
	_meal_list.custom_minimum_size.y = minf(ceilf(shown / 3.0), 1.0 if is_out or not _zombie.mutation.is_empty() else 1.4) * (PictureCard.CARD_SIZE.y + 14)
	SettingsPanel.show_switch(_favorite, "Favorite", _zombie.is_favorite)
	_release.text = "Favorites stay" if _zombie.is_favorite else "Let it go" if _zombie.errand.is_empty() else "On an errand"
	_release.disabled = not _zombie.can_leave()


func _show_errand() -> void:
	_wake.text = "%s: back in %s" % [Errands.ALL[_zombie.errand]["title"], PlotSign.brief_time(_zombie.seconds_out())]
	_wake.disabled = true


func say_about_hats(text: String) -> void:
	_hat.text = text


func _rename() -> void:
	var given := _name.text.strip_edges()
	if _zombie == null or given == _zombie.name:
		return
	_zombie.name = given
	_name.text = given
	name_given.emit()


## A name still being typed counts when the panel closes.
func dismiss() -> void:
	_rename()
	super()


## The old one is gone for good, so it takes two taps.
func _ask_nature() -> void:
	_is_sure_of_nature = not _is_sure_of_nature
	if _is_sure_of_nature:
		_nature.text = "Tap again to pay\n%d brains" % Natures.PRICE
	else:
		nature_pressed.emit(_zombie)


func _process(_delta: float) -> void:
	if visible and _wake.visible:
		if _zombie.is_out():
			if not _zombie.errand.is_empty():
				_show_errand()
			else:
				_wake.text = "Knocked out for %s. Wake now for 1 brain" % PlotSign.brief_time(_zombie.seconds_out())
		else:
			refresh(_barn, 0)
