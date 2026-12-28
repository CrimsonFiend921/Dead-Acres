class_name ZombiePanel
extends Dialog
## Everything about one zombie: what it can do, its job on the farm, and what it
## eats before the next invasion.

signal feed_pressed(zombie: Zombie, crop_id: StringName)
signal job_pressed(zombie: Zombie)
signal wake_pressed(zombie: Zombie)
signal release_pressed(zombie: Zombie)

const TEXT_WIDTH := 820.0
const MEAL_SIZE := Vector2(262, 116)

var _zombie: Zombie
var _barn: Barn
var _portrait := HudStyle.picture(null, Vector2(190, 190))
var _stats := HudStyle.label("", 36)
var _about := HudStyle.paragraph("", 34, TEXT_WIDTH)
var _job := HudStyle.button("", Vector2(TEXT_WIDTH, 96), 34)
var _wake := HudStyle.button("", Vector2(TEXT_WIDTH, 96), 36, HudStyle.SELECTED)
var _feed_title := HudStyle.paragraph("", 32, TEXT_WIDTH)
var _meals := GridContainer.new()
var _meal_cards: Dictionary[StringName, PictureCard] = {}
var _release := HudStyle.button("", Vector2(TEXT_WIDTH, 80), 32, HudStyle.STOP)
var _is_sure := false


func _init() -> void:
	super()
	rows.add_child(_portrait)
	rows.add_child(_stats)
	rows.add_child(_about)
	rows.add_child(_wake)
	rows.add_child(_job)
	rows.add_child(_feed_title)
	_meals.columns = 3
	_meals.add_theme_constant_override("h_separation", 16)
	_meals.add_theme_constant_override("v_separation", 14)
	_meals.size_flags_horizontal = SIZE_SHRINK_CENTER
	rows.add_child(_meals)
	rows.add_child(_release)
	_job.pressed.connect(func() -> void: job_pressed.emit(_zombie))
	_wake.pressed.connect(func() -> void: wake_pressed.emit(_zombie))
	_release.pressed.connect(_ask_release)


## `crops` maps a crop id to its display name.
func setup(crops: Dictionary[StringName, String]) -> void:
	for id in crops:
		var card := PictureCard.new(crops[id], Sprites.crop_stages(id)[Plot.Stage.HARVESTED])
		card.pressed.connect(func() -> void: feed_pressed.emit(_zombie, id))
		_meal_cards[id] = card
		_meals.add_child(card)


func open(zombie: Zombie, barn: Barn, brains: int) -> void:
	_zombie = zombie
	_is_sure = false
	refresh(barn, brains)
	popup()


func refresh(barn: Barn, brains: int) -> void:
	_barn = barn
	set_title(_zombie.title())
	_portrait.texture = ZombieTypes.portrait(_zombie.type)
	_stats.text = "Health %d     Damage %d     Speed %d" % [
		roundi(_zombie.stat("health")), roundi(_zombie.stat("damage")), roundi(_zombie.stat("speed") * 10)]
	var about := ZombieTypes.ALL[_zombie.type]
	_about.text = about["ability"]
	if not _zombie.mutation.is_empty():
		var mutation := ZombieTypes.MUTATIONS[_zombie.mutation]
		_about.text += "\n%s: %s." % [mutation["title"], mutation["text"]]
	var is_out := _zombie.is_out()
	_wake.visible = is_out
	_wake.text = "Knocked out for %s. Wake now for 1 brain" % PlotSign.brief_time(_zombie.seconds_out())
	_wake.disabled = brains < 1
	_job.visible = not is_out
	_job.text = ("Helping: %s" if _zombie.is_helping else "Off duty. %s") % about["job"]
	HudStyle.style_button(_job, HudStyle.GO if _zombie.is_helping else HudStyle.PANEL)
	if _zombie.meal.is_empty():
		_feed_title.text = "Feed it a crop from the barn, for the next invasion:"
	else:
		_feed_title.text = "Fed for the next invasion: %s." % ZombieTypes.MEALS[_zombie.meal]["text"]
	_meals.visible = _zombie.meal.is_empty()
	for id in _meal_cards:
		var held: int = barn.crops.get(id, 0) if barn else 0
		_meal_cards[id].set_note(ZombieTypes.MEALS[id]["text"])
		_meal_cards[id].set_badge(held)
		_meal_cards[id].set_enabled(held > 0)
	_release.text = "Really? It won't come back" if _is_sure else "Let it go"


## Letting go can't be undone, so it takes two taps.
func _ask_release() -> void:
	if not _is_sure:
		_is_sure = true
		_release.text = "Really? It won't come back"
		return
	release_pressed.emit(_zombie)
	dismiss()


func _process(_delta: float) -> void:
	if visible and _wake.visible:
		if _zombie.is_out():
			_wake.text = "Knocked out for %s. Wake now for 1 brain" % PlotSign.brief_time(_zombie.seconds_out())
		else:
			refresh(_barn, 0)
