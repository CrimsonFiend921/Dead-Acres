class_name LevelPanel
extends Dialog
## Celebrates a new level and shows what it unlocked, and what comes next.

const PICTURE_SIZE := Vector2(130, 130)
const COLUMNS := 3
const RIBBON := Vector2(560, 130)
const MOST_SHOWN := 9
const BRAIN := preload("res://assets/sprites/ui/brain_icon.png")

var _rank := HudStyle.label("", 44)
var _news := HudStyle.label("", 38)
var _ribbon := Control.new()
var _ribbon_text := HudStyle.label("New in your game:", 38)
var _grid := GridContainer.new()
var _brains := HBoxContainer.new()
var _brain_text := HudStyle.label("", 38)
var _coin := HudStyle.picture(HudStyle.COIN, Vector2(56, 56))
var _gold_text := HudStyle.label("", 38)
var _where := HudStyle.paragraph("Your shop has the new seeds, buildings and decorations.", 32, 700.0)
var _next := HudStyle.paragraph("", 32, 700.0)


func _init() -> void:
	super("", "Hooray!", &"level")
	rows.add_child(_rank)
	_brains.alignment = BoxContainer.ALIGNMENT_CENTER
	_brains.add_child(HudStyle.picture(BRAIN, Vector2(56, 56)))
	_brains.add_child(_brain_text)
	_brains.add_child(_coin)
	_brains.add_child(_gold_text)
	rows.add_child(_brains)
	# The words of a new thing are on a ribbon.
	_ribbon.custom_minimum_size = RIBBON
	_ribbon.size_flags_horizontal = SIZE_SHRINK_CENTER
	_ribbon.draw.connect(func() -> void: _ribbon.draw_texture_rect(Stall.ART[&"ribbon"], Rect2(Vector2.ZERO, RIBBON), false))
	_ribbon_text.size.x = RIBBON.x
	_ribbon_text.position.y = RIBBON.y * 0.12
	HudStyle.outline(_ribbon_text, 12)
	_ribbon.add_child(_ribbon_text)
	rows.add_child(_ribbon)
	rows.add_child(_news)
	_grid.columns = COLUMNS
	_grid.size_flags_horizontal = SIZE_SHRINK_CENTER
	_grid.add_theme_constant_override("h_separation", 30)
	_grid.add_theme_constant_override("v_separation", 20)
	rows.add_child(_grid)
	rows.add_child(_where)
	rows.add_child(_next)


static func name_of(id: StringName) -> String:
	if Farm.CROPS.has(id):
		return Farm.CROPS[id]
	if ZombieTypes.ALL.has(id):
		return ZombieTypes.title(id)
	if id in ZombieTypes.MORE_FARMHANDS:
		return "One more Farmhand"
	if DecorSets.ALL.has(id):
		return DecorSets.title(id)
	if Land.is_land(id):
		return "More land"
	if id in Soil.IDS:
		return Soil.TITLES[Soil.IDS.find(id)]
	if Knacks.ALL.has(id):
		return Knacks.ALL[id]["title"]
	match id:
		ToolPicker.HARVEST_ALL:
			return ToolPicker.HARVEST_TITLE
		ToolPicker.PLANT_ALL:
			return ToolPicker.PLANT_TITLE
		CropCare.WATER_ALL:
			return CropCare.WATER_ALL_TITLE
		CropCare.ZOMB_GRO:
			return CropCare.ZOMB_GRO_TITLE
		Zombie.TRAINING:
			return Zombie.TRAINING_TITLE
		Errands.ID:
			return Errands.TITLE
		Prestige.ID:
			return "Prestige"
		&"brack":
			return Rival.ALL[id]["short"]
		&"barn_3":
			return Barn.LEVELS[3]["title"]
	return Upgrades.title(id) if Upgrades.is_one(id) else Structure.title(id)


static func picture_of(id: StringName) -> Texture2D:
	if Farm.CROPS.has(id):
		return SeedPicker.packet(id)
	if ZombieTypes.ALL.has(id):
		return ZombieTypes.picture(id)
	if id in ZombieTypes.MORE_FARMHANDS:
		return ZombieTypes.picture(ZombieTypes.FARMHAND)
	if DecorSets.ALL.has(id):
		return DecorSets.picture(id)
	if Land.is_land(id):
		return UpgradePicker.LAND_PICTURE
	if id in Soil.IDS:
		return Soil.PLOWED[Soil.IDS.find(id)]
	if Knacks.ALL.has(id):
		return Knacks.PICTURES[id]
	match id:
		ToolPicker.HARVEST_ALL:
			return ToolPicker.HARVEST_PICTURE
		ToolPicker.PLANT_ALL:
			return ToolPicker.PLANT_PICTURE
		CropCare.WATER_ALL:
			return CropCare.CAN
		CropCare.ZOMB_GRO:
			return CropCare.BAG
		Zombie.TRAINING:
			return preload("res://assets/sprites/hud/reward_training.png")
		Errands.ID:
			return Errands.PICTURE
		Prestige.ID:
			return Prestige.PICTURE
		&"brack":
			return Fighter.SHIELD_PICTURE
		&"barn_3":
			return Barn.texture(3)
	return Upgrades.picture(id) if Upgrades.is_one(id) else Structure.texture(id)


func open(level: int, unlocked: Array[StringName]) -> void:
	set_title("Level %d!" % level)
	_rank.visible = Experience.RANKS.has(level)
	_rank.text = Experience.rank(level)
	var brains := Experience.brains(level)
	_brains.visible = brains > 0
	_brain_text.text = "+%d" % brains
	_gold_text.text = "+%s" % HudStyle.number(Perks.gold(level))
	_coin.visible = Perks.gold(level) > 0
	_gold_text.visible = _coin.visible
	var perk := Perks.at_level(level)
	_news.text = "New in your game:" if not unlocked.is_empty() else "Your farm is the talk of the valley."
	if not perk.is_empty():
		_news.text = Perks.TEXTS[perk]
	_ribbon.visible = _news.text == _ribbon_text.text
	_news.visible = not _ribbon.visible
	for old in _grid.get_children():
		_grid.remove_child(old)
		old.queue_free()
	# Many levels at once bring more than fits.
	if unlocked.size() > MOST_SHOWN:
		_news.text = "New in your game: %d things, such as" % unlocked.size()
	for id in unlocked.slice(-MOST_SHOWN):
		var thing := VBoxContainer.new()
		thing.add_child(HudStyle.picture(picture_of(id), PICTURE_SIZE))
		thing.add_child(HudStyle.label(name_of(id), 32))
		_grid.add_child(thing)
	if not perk.is_empty() and unlocked.is_empty():
		_grid.add_child(HudStyle.picture(Perks.PICTURES[perk], PICTURE_SIZE))
	var next_level := Experience.next_reward(level)
	# The hand can't point into this window, so it says where everything new is.
	_where.visible = unlocked.any(func(id: StringName) -> bool: return Prices.STRUCTURES.has(id) or DecorSets.ALL.has(id) or Farm.CROPS.has(id) and id != &"brain_berry")
	# What it is stays a secret, see Secret.
	_next.visible = next_level > 0
	_next.text = "Something new waits for you at level %d." % next_level
	popup()
