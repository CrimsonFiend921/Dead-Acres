extends Node2D
## The farm: open grass where the player places plots, buildings and
## decorations, works the plots by tapping or swiping, and stores what they
## harvest. Everything standing on the farm was put there by the player.
## Dragging looks around, unless it starts on a plot with work to do.
## The farm saves itself after every change.

enum Mode { WORK, PLACE, MOVE, DIG, REMOVE }

const CROPS: Dictionary[StringName, String] = {
	&"carrot": "Carrot",
	&"pumpkin": "Pumpkin",
	&"corn": "Corn",
	&"tomato": "Tomato",
	&"potato": "Potato",
	&"sunflower": "Sunflower",
	&"strawberry": "Strawberry",
	&"melon": "Melon",
	&"grapes": "Grapes",
	&"frost_cabbage": "Cabbage",
}
## Quick crops for playing now, slow ones for coming back later.
const GROW_SECONDS: Dictionary[StringName, float] = {
	&"carrot": 30.0,
	&"sunflower": 2 * 60.0,
	&"corn": 5 * 60.0,
	&"tomato": 15 * 60.0,
	&"potato": 45 * 60.0,
	&"pumpkin": 2 * 60 * 60.0,
	&"strawberry": 20 * 60.0,
	&"melon": 20 * 60.0,
	&"grapes": 20 * 60.0,
	&"frost_cabbage": 20 * 60.0,
}
## No crop took longer than this in saves that don't say how long theirs take.
const OLD_GROW_SECONDS := 75.0

## From this level the game tells about seasons and holidays.
const SEASON_LEVEL := 3

const START_SIZE := 5
## Every expansion the player buys adds one column and one row.
static var max_size := START_SIZE + Prices.LAND.size()

## Changes made within this many seconds are saved together.
const SAVE_DELAY := 0.5

## How far a finger may slide, in pixels, and still count as a tap.
const TAP_SLOP := 24.0
## A swipe is checked for plots this often along its way, in pixels, so a quick
## finger skips none.
const SWIPE_STEP := 16.0
## The plot states a swipe can work on.
const SWIPEABLE: Array[Plot.State] = [Plot.State.EMPTY, Plot.State.PLOWED, Plot.State.READY]
const MAX_ZOOM := 1.5
## The farm with this much room beside it fills the width of the screen, so the
## view zooms out as the farm grows.
const VIEW_MARGIN := 1.04
## Screens taller than this shape show the farm up to this much larger.
const USUAL_SHAPE := 16.0 / 9.0
const CLOSEST := 1.16
## How much further out than that the player can zoom.
const ZOOM_OUT := 0.8
const ZOOM_SECONDS := 1.2
## How much one notch of a mouse wheel zooms, for playing on a computer.
const WHEEL_ZOOM := 1.1
## How much of its time a crop skips when Tommy waters it.
const WATER_BOOST := 0.15
## Bonuses from Punkin and Shroomy as helpers.
const GUARD_BONUS := 0.1
const TENDED_TIME := 0.9
const HINT_BOTTOM := 268.0
const GUIDE_TOP := 268.0
## What the dog finds: mostly coins, sometimes seeds, rarely a brain.
const FIND_BRAIN := 0.06
const FIND_SEEDS := 0.3
const FIND_COINS := Vector2i(10, 40)
## Beaten zombies regrow in this part of the time a new one takes.
const REGROW_TIME := 0.25
## Between two crops when the player harvests everything at once.
const HARVEST_WAVE := 0.07
## Someone this close in front of a crop hides it.
const IN_FRONT := Vector2(100, 160)
const SEE_THROUGH := 0.4
const LIGHT_CHECK_SECONDS := 20.0
const INTRO_SCENE := "res://scenes/intro.tscn"
## Shifts the view so the farm is centered between the top and bottom icons.
const VIEW_OFFSET := Vector2(0, 40)
const CORNER_BUTTON_SIZE := 88.0
## Where "+2 XP" starts, above the middle of a plot.
const FLOAT_HEIGHT := 130.0
## Where the farmer stands to work a cell, from its center.
const WORK_SPOT := Vector2(-112, 14)
## Where the farmer stands at a building of 2 x 2 cells, from its center.
const BUILDING_SPOT := Vector2(-40, 170)

var farm_size := START_SIZE
## Only counted, for the player's records.
var crops_planted := 0
var inventory := Inventory.new()
var experience := Experience.new()
var energy := Energy.new()
var orders := Orders.new()
var records := Records.new()
var goals := Goals.new(records)
var army := Army.new()
var outfit := Outfit.new()
var daily := DailyReward.new()
var dog: Dog
var plots: Dictionary[Vector2i, Plot] = {}
var barn: Barn
var barn_cells := Rect2i()
## Kept when the barn is removed, so upgrades are never lost.
var barn_level := 0
## Everything else the player placed, under each cell it covers.
var structures: Dictionary[Vector2i, Structure] = {}
var mode := Mode.WORK:
	set(value):
		mode = value
		_ground.shows_grid = mode in [Mode.PLACE, Mode.MOVE]
## What is being placed: BuildPicker.PLOT, BuildPicker.BARN or a structure's id.
var placing: StringName = &""

var _is_flipped := false
## Structures placed since the player picked one from the Building menu.
var _placed_in_a_row := 0

var _press_position := Vector2.ZERO
var _press_cell := Vector2i.ZERO
## A ripe crop that goes into the barn as soon as there is one.
var _waiting_harvest := Ground.NO_CELL
var _is_pressing := false
var _is_dragging := false
## While the player drags a preview: the pressed cell within it.
var _grab := Ground.NO_CELL
## While the player swipes over plots: the job, which is the state of the first
## plot, the chosen seed, how many plots are done, and the player's level before.
var _is_swiping := false
var _swipe_state := Plot.State.EMPTY
var _swipe_seed: StringName = &""
var _swipe_count := 0
var _swipe_xp := 0
var _swipe_level := 1
## The plot, barn or structure being moved. It follows the marker, and its old
## cells and direction are kept in case the player cancels.
var _moving: Node2D
var _moving_from := Rect2i()
var _moving_was_flipped := false
var _camera_tween: Tween
## Where each finger is, while two of them zoom and move the view.
var _fingers: Dictionary[int, Vector2] = {}
var _is_save_due := false
## The player started over, so this farm must not be saved again.
var _is_erased := false
## The grave the player tapped to bury something in.
var _open_grave: Grave
var _walkers: Dictionary[Zombie, FarmZombie] = {}
var _zombie_panel := ZombiePanel.new()
var _ask_panel := AskPanel.new()
var _results_panel := ResultsPanel.new()
var _settings_panel := SettingsPanel.new()
var _goals_panel := GoalsPanel.new()
## Reached goals the player has already been told about.
var _told_goals: Array[StringName] = []
var _daily_panel := DailyPanel.new()
var _guide := Guide.new()
var _hint := Message.new()
## The player saw a tip that isn't saved yet.
var _is_tip_new := false
## Dialogs that explain themselves the first time, and their tips.
var _dialog_tips: Dictionary[Dialog, StringName] = {}
## The battle that covers the farm, or null.
var _invasion: Invasion
## Parts of a coin from harvest bonuses, until they make a whole one.
var _bonus_change := 0.0
## The last level the player has seen the news about.
var _celebrated_level := 1
var _level_panel := LevelPanel.new()
var _order_panel := OrderPanel.new()
var _sky := FarmSky.new()
## Tells about the weather, unless it is clear.
var _weather_button := HudStyle.icon_button(null, CORNER_BUTTON_SIZE)
var _kitchen_panel := KitchenPanel.new()
## The kitchen the player tapped to cook something in.
var _open_kitchen: Kitchen

@onready var _ground: Ground = $Ground
@onready var _plots: Node2D = $World/Plots
@onready var _farmer: Farmer = $World/Farmer
@onready var _marker: Marker = $Marker
@onready var _camera: Camera2D = $Camera
@onready var _actions: ActionBar = $HUD/Actions
@onready var _icons: MenuIcons = $HUD/Icons
@onready var _menu: BottomMenu = $HUD/Menu
@onready var _seeds: SeedPicker = _menu.seeds
@onready var _building: BuildPicker = _menu.building
@onready var _tools: ToolPicker = _menu.tools
@onready var _store: StorePicker = _menu.store
@onready var _zombies: ZombiePicker = _menu.zombies
@onready var _closet: ClosetPicker = _menu.closet
@onready var _raid: InvasionPicker = _menu.invasion
@onready var _zompedia: Zompedia = _menu.zompedia
@onready var _light: CanvasModulate = $Light
@onready var _gold: GoldCounter = $HUD/TopBar/Gold
@onready var _brains: GoldCounter = $HUD/Brains
@onready var _level: StatBar = $HUD/TopBar/Level
@onready var _energy: StatBar = $HUD/TopBar/Energy
@onready var _hud: CanvasLayer = $HUD
@onready var _barn_panel: BarnPanel = $HUD/BarnPanel
@onready var _corner: HBoxContainer = $HUD/Corner


func _ready() -> void:
	get_tree().quit_on_go_back = false
	_hud.add_child(_hint)
	_hud.move_child(_hint, _actions.get_index())
	_hint.sit_above(HINT_BOTTOM)
	_hint.text = "Tap the grass to place a plot."
	_seeds.setup(CROPS)
	_seeds.seed_selected.connect(func(id: StringName) -> void:
		_menu.close()
		_icons.show_seed(id)
		_hint.text = "%s seeds ready. Tap a plowed plot!" % CROPS[id])
	_icons.show_seed(_seeds.selected)
	_seeds.store_wanted.connect(_open_store)
	_store.setup(CROPS)
	_store.buy_pressed.connect(_buy)
	_store.land_pressed.connect(_expand)
	_store.packs_changed.connect(_show_inventory)
	_barn_panel.setup(CROPS)
	_barn_panel.sold.connect(_sell)
	_barn_panel.sold_everything.connect(_sell_everything)
	_barn_panel.upgrade_pressed.connect(_upgrade_barn)
	_order_panel.fill_pressed.connect(_fill_order)
	_order_panel.swap_pressed.connect(func(index: int) -> void:
		orders.swap(index, experience.level)
		_order_panel.refresh(barn)
		_save_soon())
	_kitchen_panel.cook_pressed.connect(_cook)
	_zombie_panel.setup(CROPS)
	_zombie_panel.feed_pressed.connect(_feed)
	_zombie_panel.job_pressed.connect(_switch_job)
	_zombie_panel.wake_pressed.connect(_wake)
	_zombie_panel.release_pressed.connect(_release)
	_zombie_panel.hat_pressed.connect(_change_hat)
	_zombie_panel.name_given.connect(func() -> void:
		army.changed.emit()
		_save_soon())
	_zombies.zombie_pressed.connect(func(zombie: Zombie) -> void:
		_zombie_panel.open(zombie, barn, inventory.brains))
	_zombies.bury_pressed.connect(_bury)
	_zompedia.zombie_pressed.connect(_describe_zombie)
	_zompedia.mutation_pressed.connect(_describe_mutation)
	army.changed.connect(_show_army)
	_raid.invade_pressed.connect(_invade)
	_closet.pressed.connect(_dress)
	outfit.changed.connect(_show_outfit)
	_settings_panel.started_over.connect(_start_over)
	_daily_panel.claim_pressed.connect(_open_present)
	_goals_panel.collect_pressed.connect(_collect_goal)
	_dialog_tips = {_barn_panel: &"barn", _order_panel: &"orders", _kitchen_panel: &"kitchen", _zombie_panel: &"zombie", _goals_panel: &"goals"}
	for dialog: Dialog in _dialog_tips:
		dialog.visibility_changed.connect(func() -> void:
			if dialog.visible:
				dialog.set_tip(_guide.first_time(_dialog_tips[dialog])))
	_settings_panel.closed.connect(_apply_tutorials)
	for dialog: Dialog in [_zombie_panel, _order_panel, _kitchen_panel, _level_panel, _ask_panel, _results_panel, _daily_panel, _settings_panel, _goals_panel]:
		_hud.add_child(dialog)
	_add_guide()
	inventory.changed.connect(_show_inventory)
	_follow_daylight()
	experience.changed.connect(_show_level)
	energy.changed.connect(_show_energy)
	_icons.icon_pressed.connect(_toggle_menu)
	_building.build_pressed.connect(_start_placing)
	_building.store_wanted.connect(_open_store)
	_tools.move_pressed.connect(_start_moving)
	_tools.dig_pressed.connect(_start_digging)
	_tools.remove_pressed.connect(_start_removing)
	_tools.harvest_pressed.connect(_harvest_all)
	_actions.confirmed.connect(_confirm)
	_actions.cancelled.connect(_cancel)
	_actions.flipped.connect(_flip)
	_add_corner_button(preload("res://assets/sprites/menus/icon_home.png"), _go_home)
	_add_corner_button(preload("res://assets/sprites/menus/icon_settings.png"), _settings_panel.open)
	_weather_button.pressed.connect(func() -> void:
		_hint.text = "%s\nThe weather can change in %s." % [
			Weather.TEXTS[_sky.weather], PlotSign.brief_time(Weather.seconds_left())])
	_corner.add_child(_weather_button)
	_hud.layer = 2
	add_child(_sky)
	_load_save()
	_farmer.position = _farmer_home()
	_follow_weather(true)
	_celebrated_level = experience.level
	orders.fill_board(experience.level)
	_show_army()
	_show_outfit()
	_show_level()
	_show_energy()
	_told_goals = goals.reached()
	_show_goals()
	Reminders.cancel()
	_apply_tutorials()
	GameSettings.apply_screen()
	_guide.refresh()
	Sound.play_music("farm")
	_show_farm()
	_fit_view()
	get_viewport().size_changed.connect(_fit_view)
	_stop()
	if not BottomMenu.opening.is_empty():
		_toggle_menu(BottomMenu.opening)
		BottomMenu.opening = &""
	if experience.level >= SEASON_LEVEL:
		_guide.suggest(&"season")
		if not GameSettings.has_reminders():
			_guide.suggest(&"reminders")
		var holiday := Holidays.now()
		if not holiday.is_empty():
			var about := Holidays.ALL[holiday]
			_hint.text = "It's %s!\nThe Store has a %s, and the Closet has a new hat." % [
				about["title"], Structure.title(about["decoration"]).to_lower()]
	# New players build their barn first.
	if barn and daily.is_waiting():
		_daily_panel.open(daily)


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_go_back()
		# Android can end a paused app without warning.
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_EXIT_TREE:
			_fingers.clear()
			_save_now()
			if what == NOTIFICATION_APPLICATION_PAUSED and GameSettings.has_reminders():
				Reminders.schedule(_plan_reminders())
		NOTIFICATION_APPLICATION_RESUMED:
			Reminders.cancel()


## The phone's back button backs out of what is open before it quits.
func _go_back() -> void:
	var dialogs := _hud.get_children().filter(func(child: Node) -> bool: return child is Dialog and child.visible)
	if _invasion:
		_invasion.retreat_now()
	elif not dialogs.is_empty():
		dialogs[-1].dismiss()
	elif not _menu.current.is_empty():
		_menu.close()
	elif mode != Mode.WORK:
		_cancel()
	else:
		get_tree().quit()


func _add_corner_button(picture: Texture2D, action: Callable) -> void:
	var button := HudStyle.icon_button(picture, CORNER_BUTTON_SIZE)
	button.pressed.connect(action)
	_corner.add_child(button)


## Back to the intro screen. Leaving the farm saves it.
func _go_home() -> void:
	get_tree().change_scene_to_file(INTRO_SCENE)


## Opens the menu behind an icon, or closes it if it is already open.
func _toggle_menu(menu: StringName) -> void:
	if menu == &"goals":
		_menu.close()
		_goals_panel.open(goals)
		return
	if _menu.current == menu:
		_menu.close()
		return
	_open_grave = null
	_show_inventory()
	_tools.refresh(barn != null or not plots.is_empty() or not structures.is_empty(),
		plots.values().any(func(plot: Plot) -> bool: return plot.is_growing()), _ripe_cells().size(), experience.level)
	_menu.open(menu)


## Opens the Store where it sells `id`.
func _open_store(id: StringName) -> void:
	_store.show_item(id)
	_menu.open(&"store")


## Updates every place that shows gold or what the player owns.
func _show_inventory() -> void:
	_gold.show_amount(inventory.gold)
	_brains.show_amount(inventory.brains)
	_zombies.refresh(army, inventory.gold, experience.level)
	_raid.refresh(army, energy, records)
	_seeds.refresh(inventory, experience.level)
	_building.refresh(inventory, experience.level, _find_spot(Vector2i.ONE) != Ground.NO_CELL, barn != null)
	_store.refresh(inventory, experience.level, _land_price())


## Updates the menus and who strolls around the farm.
func _show_army() -> void:
	army.capacity = Barn.LEVELS[barn_level]["army"]
	_show_inventory()
	_zompedia.refresh(army)
	for zombie: Zombie in _walkers.keys():
		if zombie not in army.zombies:
			_walkers[zombie].queue_free()
			_walkers.erase(zombie)
	for zombie in army.zombies:
		if not _walkers.has(zombie):
			var walker := FarmZombie.new(zombie, _random_spot)
			walker.position = _random_spot()
			walker.wants_work.connect(_find_work)
			_plots.add_child(walker)
			_walkers[zombie] = walker


## A spot on the farm without a building or a plot. On a full farm, one on the
## grass along its front.
func _random_spot() -> Vector2:
	var spot := Vector2.ZERO
	for attempt in 8:
		spot = Vector2(randf(), randf()) * (farm_size - 1)
		var cell := Vector2i(spot.round())
		if not structures.has(cell) and not plots.has(cell) and not barn_cells.has_point(cell):
			return FarmMap.to_world(spot)
	spot = Vector2(farm_size + 0.2, randf() * farm_size)
	return FarmMap.to_world(spot if randf() < 0.5 else Vector2(spot.y, spot.x))


## Where the farmer waits when the game opens: on free grass beside the barn.
func _farmer_home() -> Vector2:
	if barn == null:
		return FarmMap.to_world(Vector2(1, 1))
	var around := barn_cells.grow(1)
	var home := Vector2(barn_cells.end.x + 0.2, barn_cells.position.y)
	var nearest := INF
	for col in range(around.position.x, around.end.x):
		for row in range(around.position.y, around.end.y):
			var cell := Vector2i(col, row)
			if barn_cells.has_point(cell) or structures.has(cell) or plots.has(cell):
				continue
			# In front of the barn, where nothing hides the farmer.
			var away := FarmMap.to_world(cell).distance_to(barn.position + Vector2(-320, 110))
			if away < nearest:
				nearest = away
				home = cell
	return FarmMap.to_world(home)


func _follow_daylight() -> void:
	_light.color = Daylight.color()
	energy.refill()
	if is_node_ready():
		_follow_weather()
	get_tree().create_timer(LIGHT_CHECK_SECONDS).timeout.connect(_follow_daylight)


func _follow_weather(at_once := false) -> void:
	var weather := Weather.now()
	if weather != _sky.weather:
		_sky.show_weather(weather, at_once)
		_weather_button.visible = weather != Weather.CLEAR
		if _weather_button.visible:
			_weather_button.texture_normal = Weather.picture(weather)
			_guide.suggest(&"weather")
			if not at_once and _invasion == null:
				_hint.text = Weather.TEXTS[weather]
		Sound.play_ambience("rain" if weather == Weather.RAIN and _invasion == null else "")
	elif weather == Weather.CLEAR:
		_weather_button.hide()
	_sky.dress(_ground, at_once)
	if not Weather.is_wet():
		return
	for plot: Plot in plots.values():
		if plot.is_growing() and not plot.is_watered:
			plot.water(Weather.RAIN_BOOST)
			_save_soon()


## What the phone tells about while the game is closed: when all crops are ripe,
## the first zombie can rise, the first dish is done, and the energy is full.
func _plan_reminders() -> Array[Dictionary]:
	var crops := 0
	for plot: Plot in plots.values():
		if plot.is_growing():
			crops = maxi(crops, plot.seconds_left())
	var zombies := 0
	var dishes := 0
	for structure: Structure in structures.values():
		if structure is Grave and not structure.is_empty() and not structure.is_ready():
			zombies = structure.seconds_left() if zombies == 0 else mini(zombies, structure.seconds_left())
		elif structure is Kitchen and not structure.is_empty() and not structure.is_ready():
			dishes = structure.seconds_left() if dishes == 0 else mini(dishes, structure.seconds_left())
	var full := energy.seconds_until(Energy.FULL) if energy.amount < Energy.FULL and not army.zombies.is_empty() else 0
	var now := Time.get_time_dict_from_system()
	return Reminders.plan(crops, zombies, dishes, full, now["hour"] * 3600 + now["minute"] * 60 + now["second"])


func _show_level() -> void:
	_level.show_value(experience.title(), experience.progress())


func _show_energy() -> void:
	_energy.show_value("Energy %d" % energy.amount, float(energy.amount) / Energy.FULL)
	_raid.refresh(army, energy, records)


func _buy(id: StringName) -> void:
	if not inventory.buy(id, _store.packs_of(id)):
		return
	Sound.play("coin")
	if id == Prices.DOG:
		_bring_dog()
		_menu.say("Good boy! Watch where it barks.")
	elif CROPS.has(id):
		_menu.say("You have %d %s seeds!" % [inventory.amount(id), CROPS[id].to_lower()])
	else:
		_menu.say("Bought! Place it from Building.")
	_save_soon()


func _sell(crop_id: StringName, amount: int) -> void:
	_earn_gold(barn.take(crop_id, amount) * Prices.CROPS[crop_id])
	_barn_panel.refresh(barn, inventory.gold, _kept_crops())
	_save_soon()


func _sell_everything() -> void:
	var kept := _kept_crops()
	var worth := barn.worth(kept)
	for id: StringName in barn.crops:
		barn.crops[id] = mini(barn.crops[id], kept.get(id, 0))
	_earn_gold(worth)
	_barn_panel.refresh(barn, inventory.gold, kept)
	_hint.text = "Sold for %d gold!" % worth
	_float("+%d" % worth, barn.position, true)
	_save_soon()


## What the open orders ask for, once there is a board to fill them at.
func _kept_crops() -> Dictionary[StringName, int]:
	for structure: Structure in structures.values():
		if structure.id == &"order_board":
			return orders.wanted()
	return {}


## Shows a few words rising from a spot on the farm.
func _float(text: String, at: Vector2, has_coin := false, line := 0) -> void:
	add_child(FloatingText.new(text, at - Vector2(0, FLOAT_HEIGHT), has_coin, line))


## Coins fly to the counter from this spot on the screen, or from its middle.
func _earn_gold(amount: int, from := Vector2.INF) -> void:
	if amount <= 0:
		return
	if not from.is_finite():
		from = get_viewport_rect().size / 2.0
	_hud.add_child(FlyingCoins.new(amount, from, _gold.get_global_rect().get_center()))
	Sound.play("coin")
	inventory.earn(amount)
	records.add(&"gold_earned", amount)


func _upgrade_barn() -> void:
	if not barn.can_upgrade() or not inventory.spend(Barn.LEVELS[barn.level + 1]["price"]):
		return
	barn.level += 1
	barn_level = barn.level
	_show_army()
	Sound.play("level_up")
	_barn_panel.refresh(barn, inventory.gold, _kept_crops())
	_hint.text = "Your %s is ready!" % barn.title().to_lower()
	_save_soon()


func _fill_order(index: int) -> void:
	var order := orders.list[index]
	if not Orders.can_fill(order, barn):
		return
	for id: StringName in order["wants"]:
		barn.take(id, order["wants"][id])
	_earn_gold(order["gold"])
	records.add(&"orders_filled")
	_hint.text = "%s says thanks! +%d gold, +%d XP" % [order["from"], order["gold"], order["xp"]]
	orders.finish(index, experience.level)
	_order_panel.refresh(barn)
	_gain_xp(order["xp"])
	_save_soon()


## Returns true if the player reached a new level.
func _gain_xp(amount: int) -> bool:
	var before := experience.level
	if not experience.earn(amount):
		return false
	# A brain for every level. It also updates what is unlocked.
	inventory.add_brains(experience.level - before)
	_celebrate_level.call_deferred()
	return true


## Shows what is new, once the player's finger is off the farm.
func _celebrate_level() -> void:
	if _is_pressing or _invasion or _celebrated_level == experience.level:
		return
	var unlocked: Dictionary[String, Texture2D] = {}
	for level in range(_celebrated_level + 1, experience.level + 1):
		for id in Unlocks.at_level(level):
			if CROPS.has(id):
				unlocked[CROPS[id]] = SeedPicker.packet(id)
			elif id == Prices.DOG:
				unlocked["Farm dog"] = preload("res://assets/sprites/farmer/dog_bark.png")
			elif id == ToolPicker.HARVEST_ALL:
				unlocked[ToolPicker.HARVEST_TITLE] = ToolPicker.HARVEST_PICTURE
			elif ZombieTypes.ALL.has(id):
				unlocked[ZombieTypes.title(id)] = ZombieTypes.picture(id)
			else:
				unlocked[Structure.title(id)] = Structure.texture(id)
	_celebrated_level = experience.level
	Sound.play("level_up", 0.0)
	_order_panel.hide()
	_level_panel.open(experience.level, unlocked)
	_hud.add_child(Confetti.new())


func _dress(id: StringName) -> void:
	var about := Outfit.CLOTHES[id]
	if not outfit.owns(id):
		if about.has("gold") and not inventory.spend(about["gold"]):
			_menu.say("You need %d gold for that." % about["gold"])
			_show_outfit()
			return
		if about.has("brains") and not inventory.spend_brains(about["brains"]):
			_menu.say("You need %d brains for that." % about["brains"])
			_show_outfit()
			return
		outfit.add(id)
		Sound.play("coin")
	_menu.say("Looking good!")
	outfit.wear(id)
	_save_soon()


## Puts the next hat from the Closet on a zombie, and after the last one none.
func _change_hat(zombie: Zombie) -> void:
	var hats: Array[StringName] = [&""]
	hats.append_array(outfit.hats())
	if hats.size() == 1:
		_zombie_panel.say_about_hats("Buy a hat in the Closet first")
		return
	zombie.hat = hats[(hats.find(zombie.hat) + 1) % hats.size()]
	Sound.play("plant")
	_zombie_panel.refresh(barn, inventory.brains)
	_save_soon()


func _show_outfit() -> void:
	_closet.refresh(outfit)
	_farmer.wear(outfit)


func _open_present() -> void:
	var present := daily.claim(inventory)
	Sound.play("gift")
	records.add(&"presents_opened")
	match present["id"]:
		DailyReward.COIN:
			_hint.text = "You got %d gold!" % present["amount"]
		DailyReward.BRAIN:
			_hint.text = "You got %d brains!" % present["amount"] if present["amount"] > 1 else "You got a brain!"
		_:
			_hint.text = "You got %d %s seeds!" % [present["amount"], CROPS[present["id"]].to_lower()]
	_save_soon()


## Marks the Goals icon, and says so once when a goal is reached.
func _show_goals() -> void:
	var reached := goals.reached()
	_icons.show_reached_goals(reached.size())
	for id in reached:
		if id not in _told_goals and _invasion == null:
			_hint.text = "Goal reached! Tap Goals to collect.\n%s" % goals.title(id)
	_told_goals = reached


func _collect_goal(id: StringName) -> void:
	var paid := goals.collect(id)
	if paid.is_empty():
		return
	Sound.play("gift")
	if paid[2] > 0:
		inventory.add_brains(paid[2])
	_earn_gold(paid[1])
	_hud.add_child(Confetti.new())
	_save_soon()
	_goals_panel.refresh()


## The save is gone already. Leaving must not write it again.
func _start_over() -> void:
	_is_erased = true
	get_tree().reload_current_scene()


func _apply_tutorials() -> void:
	if GameSettings.take_explain_again():
		_guide.start_over()
		_save_soon()


func _add_guide() -> void:
	_guide.next_step = _next_step
	_guide.tip_seen.connect(func() -> void: _is_tip_new = true)
	_guide.turned_off.connect(func() -> void:
		_hint.text = "Settings can turn the tutorials on again.")
	_hud.add_child(_guide)
	# Under the dialogs.
	_hud.move_child(_guide, _menu.get_index() + 1)
	_guide.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_guide.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_guide.position.y = GUIDE_TOP
	_guide.pointer.keep_clear = _busy_places
	_hud.add_child(_guide.pointer)
	_hud.move_child(_guide.pointer, _guide.get_index() + 1)
	for dialog: Dialog in _dialog_tips:
		dialog.closed.connect(func() -> void: _guide.mark_seen(_dialog_tips[dialog]))


## What the hand of the tutorial stays off.
func _busy_places() -> Array[Rect2]:
	var places: Array[Rect2] = [_guide.get_global_rect()]
	for part: Control in [_level, _energy, _gold, _brains]:
		places.append(part.get_global_rect())
	if not _menu.current.is_empty():
		places.append_array(_menu.head_rects())
	return places


## Keeps the tutorial up to date with what is on the screen.
func _process(delta: float) -> void:
	var is_covered := _hud.get_children().any(func(child: Node) -> bool: return child is Dialog and child.visible)
	_guide.watch(_menu.current, is_covered or _invasion != null)
	if _is_tip_new:
		_is_tip_new = false
		_save_soon()
	# One instruction at a time.
	_hint.waits = _guide.is_leading() or is_covered or not _menu.current.is_empty()
	_hint.stays = mode != Mode.WORK
	_show_ripe_crops(delta)


## Whoever stands in front of a ripe crop turns see-through.
func _show_ripe_crops(delta: float) -> void:
	var ripe := plots.values().filter(func(plot: Plot) -> bool: return plot.state == Plot.State.READY)
	var figures: Array[Node2D] = [_farmer]
	figures.append_array(_walkers.values())
	if dog:
		figures.append(dog)
	for figure in figures:
		var is_in_front := ripe.any(func(plot: Plot) -> bool:
			var away := figure.position - plot.position
			return away.y > 0.0 and away.y < IN_FRONT.y and absf(away.x) < IN_FRONT.x)
		figure.modulate.a = move_toward(figure.modulate.a, SEE_THROUGH if is_in_front else 1.0, delta * 4.0)


## The next thing a new player has to do, for the tutorial. See Guide.next_step.
func _next_step() -> Dictionary:
	if barn == null:
		return _lead_to_building(BuildPicker.BARN, "This is your barn. Drag it where you want it, then tap Place.",
			"Your first barn is free. Tap Barn.",
			"First you need a barn. It keeps everything you harvest. Tap Building." if crops_planted > 0
			else "Welcome to Dead Acres! First you need a barn, which keeps everything you harvest. Tap Building.")
	if mode != Mode.WORK and not (mode == Mode.PLACE and placing == BuildPicker.PLOT):
		return _lead_to_placing()
	var has_sold := records.count(&"gold_earned") > 0
	if records.count(&"crops_harvested") == 0 or not has_sold and barn.stored() == 0:
		return _teach_harvest()
	if not has_sold:
		return {"text": "Your harvest is in the barn. Tap the barn to see your crops and sell them.",
			"at": _screen_spot(barn.position + Vector2(0, -90))}
	if records.count(&"zombies_grown") == 0:
		return _teach_graves()
	if records.count(&"invasions_won") == 0:
		return _teach_invasion()
	_guide.is_done = true
	return {}


func _screen_spot(point: Vector2) -> Vector2:
	return get_canvas_transform() * point


## Points at the button that places what the player is holding.
func _lead_to_placing() -> Dictionary:
	if mode != Mode.PLACE or records.count(&"zombies_grown") > 0:
		return {}
	return {"text": "Drag the %s where you want it, then tap Place." % BuildPicker.title(placing).to_lower(),
		"at": _actions.confirm_spot()}


## Points at the Building icon, then at the card, then at Place.
func _lead_to_building(id: StringName, place_text: String, card_text: String, icon_text: String) -> Dictionary:
	if mode == Mode.PLACE and placing == id:
		return {"text": place_text, "at": _actions.confirm_spot()}
	if mode != Mode.WORK:
		return {}
	if _menu.current == &"building":
		return {"text": card_text, "at": _building.spot(id), "in_menu": true}
	if not _menu.current.is_empty():
		return {"text": "%s Close this menu first." % icon_text, "at": _menu.close_spot(), "in_menu": true}
	return {"text": icon_text, "at": _icons.spot(&"building")}


func _teach_harvest() -> Dictionary:
	if mode == Mode.PLACE:
		return {"text": "Crops grow on plots. Tap Place to put one here.", "at": _actions.confirm_spot()}
	if plots.is_empty():
		var spot := _find_spot(Vector2i.ONE)
		return {"text": "Now make a plot to grow crops on. Tap the grass.",
			"at": _screen_spot(FarmMap.to_world(spot)) if spot != Ground.NO_CELL else Vector2.INF}
	# The plot that has come furthest.
	var plot: Plot = plots.values().reduce(func(best: Plot, other: Plot) -> Plot:
		return other if other.state > best.state else best)
	var at := _screen_spot(plot.position + Vector2(0, -20))
	match plot.state:
		Plot.State.EMPTY:
			return {"text": "Tap the plot to plow it.", "at": at}
		Plot.State.PLOWED:
			return {"text": "The soil is ready. Tap it again to plant a %s." % CROPS[_seeds.selected].to_lower(), "at": at}
		Plot.State.READY:
			return {"text": "Your %s is ripe! Tap it to harvest it." % CROPS[plot.crop_id].to_lower(),
				"at": at + Vector2(0, -130) * _camera.zoom.x}
	return {"text": "Your %s is growing. Tap it to see how long it still needs." % CROPS[plot.crop_id].to_lower(),
		"at": at + Vector2(0, -40) * _camera.zoom.x}


func _teach_graves() -> Dictionary:
	var level := Unlocks.level_of(Grave.ID)
	if experience.level < level:
		_guide.suggest(&"swiping")
		return {"text": "Well done! Keep planting and harvesting to reach level %d. Then you can grow zombies." % level}
	var graves := structures.values().filter(func(structure: Structure) -> bool: return structure is Grave)
	if graves.is_empty():
		if inventory.amount(Grave.ID) > 0:
			return _lead_to_building(Grave.ID, "", "Tap Grave to place it.", "You have a grave. Tap Building to place it.")
		if _menu.current == &"store":
			return {"text": "Zombies grow in graves. Tap Grave to buy one.", "at": _store.spot(Grave.ID), "in_menu": true}
		if inventory.gold < Prices.in_store(Grave.ID):
			return {"text": "Time to grow zombies! A grave costs %d gold. Harvest and sell a few more crops." % Prices.in_store(Grave.ID)}
		return {"text": "Time to grow zombies! They need a grave. Tap Store.", "at": _icons.spot(&"store")}
	var grave: Grave = graves[0]
	var at := _screen_spot(grave.position + Vector2(0, -60))
	if grave.is_empty():
		if _menu.current == &"zombies":
			return {"text": "Choose who to bury. Shambo is a good first zombie.", "at": _zombies.spot(&"shambo"), "in_menu": true}
		return {"text": "Tap the grave to bury someone in it.", "at": at}
	if grave.is_ready():
		return {"text": "%s wants to get out! Tap the grave." % ZombieTypes.title(grave.type), "at": at}
	return {"text": "%s rises in %s. Keep farming until then." % [
		ZombieTypes.title(grave.type), PlotSign.brief_time(grave.seconds_left())]}


func _teach_invasion() -> Dictionary:
	var ready := army.zombies.filter(func(zombie: Zombie) -> bool: return not zombie.is_out()).size()
	if army.zombies.size() < InvasionPicker.FEWEST:
		return {"text": "You have %d of the %d zombies you need to invade a neighbor. Grow some more!" % [
			army.zombies.size(), InvasionPicker.FEWEST]}
	if ready < InvasionPicker.FEWEST:
		return {}
	if _menu.current == &"invasion":
		return {"text": "Your zombies fight by themselves, first in line first. Tap Invade when you're ready.",
			"at": _raid.go_spot(), "in_menu": true}
	return {"text": "Your army is ready! Tap Invasion to raid Old Pete's farm.", "at": _icons.spot(&"invasion")}


func _bring_dog() -> void:
	dog = Dog.new(_random_spot, _find_buried_cell)
	dog.position = _random_spot()
	_plots.add_child(dog)
	Sound.play("bark")


## Open grass, so the find is never under a plot or a building.
func _find_buried_cell() -> Vector2i:
	var cells: Array[Vector2i] = []
	for col in farm_size:
		for row in farm_size:
			if _is_free(Rect2i(col, row, 1, 1)):
				cells.append(Vector2i(col, row))
	return Ground.NO_CELL if cells.is_empty() else cells.pick_random()


func _dig_up_find(cell: Vector2i) -> void:
	dog.leave_spot(true)
	_send_farmer(cell, &"plant")
	Sound.play("gift")
	var luck := randf()
	if luck < FIND_BRAIN:
		inventory.add_brains(1)
		_hint.text = "The dog found a brain! Good boy!"
	elif luck < FIND_BRAIN + FIND_SEEDS:
		var kinds := Prices.SEED_PACKS.keys().filter(
			func(id: StringName) -> bool: return Unlocks.level_of(id) <= experience.level)
		var id: StringName = kinds.pick_random()
		inventory.add(id, 2)
		_hint.text = "The dog found 2 %s seeds!" % CROPS[id].to_lower()
	else:
		var coins := randi_range(FIND_COINS.x, FIND_COINS.y)
		_earn_gold(coins, _screen_spot(FarmMap.to_world(cell)))
		_hint.text = "The dog found %d gold!" % coins
	_save_soon()


## Saves shortly, so a burst of taps writes the file once. Every change to the
## farm comes through here.
func _save_soon() -> void:
	_show_goals()
	if inventory.brains > 0:
		_guide.suggest(&"brains")
	if plots.size() >= 6:
		_guide.suggest(&"looking")
	if farm_size < max_size and _find_spot(Vector2i.ONE) == Ground.NO_CELL:
		_guide.suggest(&"land")
	_guide.refresh()
	if dog and dog.spot != Ground.NO_CELL and not _is_free(Rect2i(dog.spot, Vector2i.ONE)):
		dog.leave_spot(false)
	if _is_save_due:
		return
	_is_save_due = true
	get_tree().create_timer(SAVE_DELAY).timeout.connect(_save_now)


func _save_now() -> void:
	if not _is_save_due or _is_erased:
		return
	_is_save_due = false
	var saved_plots: Array[Dictionary] = []
	for cell in plots:
		var plot := plots[cell]
		saved_plots.append({
			"col": cell.x, "row": cell.y,
			"state": Plot.State.find_key(plot.state),
			"crop": plot.crop_id, "planted_at": plot.planted_at,
			"grow_seconds": plot.grow_seconds, "matched": plot.is_matched,
			"watered": plot.is_watered,
		})
	var saved_structures: Array[Dictionary] = []
	for cell in structures:
		var structure := structures[cell]
		if cell == structure.cells.position:
			var saved := {
				"id": structure.id, "col": cell.x, "row": cell.y, "flipped": structure.flipped,
			}
			if structure is Grave or structure is Kitchen:
				saved.merge(structure.to_save())
			saved_structures.append(saved)
	var data := {
		"farm_size": farm_size, "crops_planted": crops_planted,
		"plots": saved_plots, "structures": saved_structures,
		"guide_done": _guide.is_done, "tips_seen": _guide.seen, "barn_level": barn_level, "bonus_change": _bonus_change,
	}
	data.merge(inventory.to_save())
	data.merge(experience.to_save())
	data.merge(energy.to_save())
	data.merge(orders.to_save())
	data.merge(records.to_save())
	data.merge(goals.to_save())
	data.merge(army.to_save())
	data.merge(outfit.to_save())
	data.merge(daily.to_save())
	if dog:
		data.merge(dog.to_save())
	if barn:
		data["barn"] = {
			"col": barn_cells.position.x, "row": barn_cells.position.y,
			"crops": barn.crops,
		}
	SaveFile.write(data)


## Puts the saved farm back. Crops kept growing while the game was closed.
## Anything in the save that doesn't fit the farm is left out.
func _load_save() -> void:
	var data := SaveFile.read()
	if data.is_empty():
		return
	farm_size = clampi(int(data.get("farm_size", 0)), START_SIZE, max_size)
	crops_planted = int(data.get("crops_planted", 0))
	inventory.restore(data)
	experience.restore(data)
	energy.restore(data)
	orders.restore(data)
	records.restore(data)
	goals.restore(data)
	_bonus_change = data.get("bonus_change", 0.0)
	barn_level = clampi(int(data.get("barn_level", 0)), 0, Barn.LEVELS.size() - 1)
	if data.has("barn"):
		var saved: Dictionary = data["barn"]
		var cells := Rect2i(Vector2i(int(saved["col"]), int(saved["row"])), Barn.SPAN)
		if _is_free(cells):
			_add_barn(cells)
			for id: String in saved["crops"]:
				if CROPS.has(id):
					barn.crops[StringName(id)] = int(saved["crops"][id])
	for saved: Dictionary in data.get("plots", []):
		var cell := Vector2i(int(saved["col"]), int(saved["row"]))
		if _is_free(Rect2i(cell, Vector2i.ONE)):
			_restore_plot(_add_plot(cell), saved)
	for saved: Dictionary in data.get("structures", []):
		var id := StringName(saved["id"])
		if not Structure.CATALOG.has(id):
			continue
		var cells := Rect2i(Vector2i(int(saved["col"]), int(saved["row"])), Structure.span(id))
		if _is_free(cells):
			_add_structure(id, cells, saved["flipped"])
			if id == Grave.ID:
				(structures[cells.position] as Grave).restore(saved)
			elif id == Kitchen.ID:
				(structures[cells.position] as Kitchen).restore(saved)
	# Last, because it looks at the barn and at what stands where.
	army.restore(data)
	outfit.restore(data)
	daily.restore(data)
	# Older versions also counted a skipped guide as done.
	_guide.is_done = data.get("guide_done", false) and records.count(&"crops_harvested") > 0
	for id: String in data.get("tips_seen", []):
		_guide.mark_seen(StringName(id))
	if inventory.amount(Prices.DOG) > 0:
		_bring_dog()
		dog.restore(data)
	_hint.text = "Welcome back to your farm!"


func _restore_plot(plot: Plot, saved: Dictionary) -> void:
	var state: Plot.State = Plot.State.get(saved["state"], Plot.State.EMPTY)
	var crop_id := StringName(saved["crop"])
	if state >= Plot.State.PLANTED:
		if not CROPS.has(crop_id):
			state = Plot.State.EMPTY
		else:
			plot.grow_seconds = saved.get("grow_seconds", minf(GROW_SECONDS[crop_id], OLD_GROW_SECONDS))
			# A clock that was set back must not leave a crop waiting for days.
			plot.planted_at = minf(saved["planted_at"], Time.get_unix_time_from_system())
			plot.is_matched = saved.get("matched", false)
			plot.is_watered = saved.get("watered", false)
	plot.set_state(state, crop_id)


func _show_farm() -> void:
	_ground.farm_size = farm_size


## Shows the whole farm in the middle of the screen, on a backdrop that fits it.
func _fit_view() -> void:
	_ground.backdrop_size = farm_size
	_camera.zoom = Vector2.ONE * _fitting_zoom()
	_camera.position = _farm_center()


func _fitting_zoom() -> float:
	var screen := get_viewport_rect().size
	# Tall screens come closer, which leaves less empty grass above and below.
	var closer := clampf(screen.y / screen.x / USUAL_SHAPE, 1.0, CLOSEST)
	return screen.x / (FarmMap.TILE.x * farm_size * VIEW_MARGIN) * closer


## What the next farm size costs, or 0 once the farm is as big as it gets.
func _land_price() -> int:
	return Prices.LAND[farm_size - START_SIZE] if farm_size < max_size else 0


## Touches arrive here as mouse events (Godot emulates them by default).
func _unhandled_input(event: InputEvent) -> void:
	if _invasion:
		return
	if event is InputEventScreenTouch:
		_touch(event)
		return
	if event is InputEventScreenDrag:
		_pinch(event)
		return
	if event is InputEventMouseMotion and _is_pressing:
		if _fingers.size() < 2:
			_drag(event)
		return
	var click := event as InputEventMouseButton
	if click == null:
		return
	if click.pressed and click.button_index == MOUSE_BUTTON_WHEEL_UP:
		_zoom_at(click.position, WHEEL_ZOOM)
	elif click.pressed and click.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		_zoom_at(click.position, 1.0 / WHEEL_ZOOM)
	if click.button_index != MOUSE_BUTTON_LEFT:
		return
	if click.pressed:
		_is_pressing = true
		_is_dragging = false
		_press_position = click.position
		var cell := _target_at(click.position)
		_press_cell = cell
		_grab = Ground.NO_CELL
		if mode in [Mode.PLACE, Mode.MOVE] and _marker.cells.has_point(cell):
			_grab = cell - _marker.cells.position
		_is_swiping = false
		var is_working := mode == Mode.WORK and _menu.current.is_empty()
		_ground.highlighted = cell if is_working and _is_on_farm(cell) else Ground.NO_CELL
		if is_working and plots.has(cell):
			plots[cell].pressed = true
			if plots[cell].state in SWIPEABLE:
				_is_swiping = true
				_swipe_state = plots[cell].state
				_swipe_seed = _seeds.selected
				_swipe_count = 0
				_swipe_xp = 0
				_swipe_level = experience.level
	elif _is_pressing:
		_is_pressing = false
		_release_highlight()
		_celebrate_level()
		if _is_dragging:
			return
		if not _menu.current.is_empty():
			_menu.close()
		else:
			_tap(_press_cell)


func _touch(touch: InputEventScreenTouch) -> void:
	if not touch.pressed:
		_fingers.erase(touch.index)
		return
	# The first finger starts over, in case an earlier one left unnoticed.
	if touch.index == 0:
		_fingers.clear()
	_fingers[touch.index] = touch.position
	if _fingers.size() < 2:
		return
	# A second finger always looks around, even on a field full of work.
	_is_swiping = false
	_grab = Ground.NO_CELL
	# So lifting the first finger isn't taken for a tap.
	_is_dragging = true
	_release_highlight()
	if _camera_tween:
		_camera_tween.kill()


## Two fingers zoom by spreading or closing, and move the view along.
func _pinch(drag: InputEventScreenDrag) -> void:
	if not _fingers.has(drag.index):
		return
	var before := _fingers.values()
	_fingers[drag.index] = drag.position
	if before.size() != 2:
		return
	var after := _fingers.values()
	var middle: Vector2 = (after[0] + after[1]) / 2.0
	var moved: Vector2 = middle - (before[0] + before[1]) / 2.0
	_camera.position -= moved / _camera.zoom
	var spread: float = before[0].distance_to(before[1])
	if spread > 1.0:
		_zoom_at(middle, after[0].distance_to(after[1]) / spread)
	_keep_in_view()


## Zooms while the spot at `screen_point` stays where it is.
func _zoom_at(screen_point: Vector2, factor: float) -> void:
	var from_center := screen_point - get_viewport_rect().size / 2.0
	var before := _camera.zoom.x
	var after := clampf(before * factor, _fitting_zoom() * ZOOM_OUT, MAX_ZOOM)
	_camera.zoom = Vector2.ONE * after
	_camera.position += from_center / before - from_center / after
	_keep_in_view()


func _keep_in_view() -> void:
	var center := _farm_center()
	var reach := FarmMap.TILE * farm_size / 2.0
	_camera.position = _camera.position.clamp(center - reach, center + reach)
	# Never past the edge of the backdrop, however tall the screen is.
	var land := _ground.backdrop_rect()
	var seen := (get_viewport_rect().size / _camera.zoom / 2.0).min(land.size / 2.0)
	_camera.position = _camera.position.clamp(land.position + seen, land.end - seen)


func _drag(motion: InputEventMouseMotion) -> void:
	if not _is_dragging:
		if motion.position.distance_to(_press_position) < TAP_SLOP:
			return
		_is_dragging = true
		_release_highlight()
		if _camera_tween:
			_camera_tween.kill()
		if _is_swiping:
			_swipe(_press_position, motion.position)
			return
		var pressed_cell := _cell_at(_press_position)
		if mode == Mode.MOVE and _moving == null and _cells_at(pressed_cell).has_area():
			_pick_up(pressed_cell)
			_grab = pressed_cell - _marker.cells.position
	if _is_swiping:
		_swipe(motion.position - motion.relative, motion.position)
		return
	if _grab != Ground.NO_CELL:
		_move_preview(_cell_at(motion.position) - _grab)
		return
	_camera.position -= motion.relative / _camera.zoom
	_keep_in_view()


## Does the swipe's job on every plot between two points on the screen. Plots
## in another state are left alone, so one swipe never plows and plants at once.
func _swipe(from: Vector2, to: Vector2) -> void:
	var steps := maxi(1, ceili(from.distance_to(to) / SWIPE_STEP))
	for step in steps + 1:
		var point := from.lerp(to, float(step) / steps)
		var cell := _target_at(point) if _swipe_state == Plot.State.READY else _cell_at(point)
		if not plots.has(cell) or plots[cell].state != _swipe_state:
			continue
		# The chosen seed ran out. Planting another kind is up to the player.
		if _swipe_state == Plot.State.PLOWED and _seeds.selected != _swipe_seed:
			return
		var crop_id := plots[cell].crop_id
		if not _work(cell):
			_is_swiping = false
			# Nothing left to do, but the view shouldn't jump either.
			_is_pressing = false
			return
		_swipe_count += 1
		if _swipe_state == Plot.State.READY:
			_swipe_xp += Experience.CROPS[crop_id]
		if _swipe_count > 1:
			_show_swipe()


func _show_swipe() -> void:
	match _swipe_state:
		Plot.State.EMPTY:
			_hint.text = "%d plots plowed! Swipe again to plant." % _swipe_count
		Plot.State.PLOWED when _seeds.selected == _swipe_seed:
			_hint.text = "%s planted in %d plots!" % [CROPS[_swipe_seed], _swipe_count]
		# Reaching a level is the bigger news, so that message stays.
		Plot.State.READY when experience.level == _swipe_level:
			_hint.text = "%d crops stored! +%d XP. Barn: %d / %d" % [
				_swipe_count, _swipe_xp, barn.stored(), barn.capacity()]
		Plot.State.READY:
			_hint.text = "You reached level %d!" % experience.level


func _release_highlight() -> void:
	_ground.highlighted = Ground.NO_CELL
	for plot: Plot in plots.values():
		if plot.pressed:
			plot.pressed = false


func _cell_at(screen_point: Vector2) -> Vector2i:
	return FarmMap.to_cell(get_canvas_transform().affine_inverse() * screen_point)


## The cell the player means: the crop under the finger, even where it stands
## in front of another cell, or else the cell itself.
func _target_at(screen_point: Vector2) -> Vector2i:
	var cell := _cell_at(screen_point)
	if mode != Mode.WORK and not (mode == Mode.PLACE and placing == BuildPicker.PLOT):
		return cell
	if mode == Mode.PLACE and _marker.cells.has_point(cell):
		return cell
	if plots.has(cell) and plots[cell].state == Plot.State.READY:
		return cell
	# Graves, order boards and kitchens have something to tap for themselves.
	if structures.has(cell) and structures[cell].id in Structure.TAPPABLE:
		return cell
	var point := get_canvas_transform().affine_inverse() * screen_point
	var best := Ground.NO_CELL
	for near: Vector2i in plots:
		var plot := plots[near]
		# Only a ripe crop counts before what stands right under the finger.
		if _cells_at(cell).has_area() and plot.state != Plot.State.READY:
			continue
		if plot.is_crop_at(point - plot.position) and (best == Ground.NO_CELL
				or plot.position.y > plots[best].position.y):
			best = near
	return cell if best == Ground.NO_CELL else best


func _is_on_farm(cell: Vector2i) -> bool:
	return Rect2i(0, 0, farm_size, farm_size).has_point(cell)


func _farm_center() -> Vector2:
	return FarmMap.middle(farm_size) + VIEW_OFFSET


func _tap(cell: Vector2i) -> void:
	match mode:
		Mode.PLACE when placing == BuildPicker.PLOT and (plots.has(cell) or barn_cells.has_point(cell)):
			_stop()
			_tap(cell)
		Mode.PLACE:
			if _marker.cells.has_point(cell):
				_confirm()
			elif _is_on_farm(cell):
				_move_preview(cell)
		Mode.MOVE:
			_tap_moving(cell)
		Mode.DIG:
			_choose_digging(cell)
		Mode.REMOVE:
			_choose_removal(cell)
		Mode.WORK when plots.has(cell):
			_work(cell)
		Mode.WORK when barn_cells.has_point(cell):
			_barn_panel.open(barn, inventory.gold, _kept_crops())
		Mode.WORK when structures.has(cell):
			_visit(structures[cell])
		Mode.WORK when dog and dog.spot == cell:
			_dig_up_find(cell)
		Mode.WORK when _is_on_farm(cell):
			mode = Mode.PLACE
			placing = BuildPicker.PLOT
			_move_preview(cell)
		Mode.WORK when farm_size < max_size:
			_hint.text = "Buy more land in the Store to use this spot."


## A tap on something the player built.
func _visit(structure: Structure) -> void:
	if structure.id == &"order_board":
		_order_panel.open(orders, barn)
		return
	if structure is Grave:
		_visit_grave(structure)
		return
	if structure is Kitchen:
		_visit_kitchen(structure)
		return
	_hint.text = "%s. %s" % [Structure.title(structure.id),
		Structure.JOBS.get(structure.id, "Move or remove it with Tools.")]


func _visit_kitchen(kitchen: Kitchen) -> void:
	if kitchen.is_empty():
		_open_kitchen = kitchen
		_kitchen_panel.open(barn, experience.level)
	elif kitchen.is_ready():
		_serve(kitchen)
	else:
		_ask_panel.ask(Recipes.title(kitchen.dish), Recipes.picture(kitchen.dish),
			"Ready in %s.\nA brain finishes it right away. You have %d." % [
				PlotSign.brief_time(kitchen.seconds_left()), inventory.brains],
			"Use 1 brain", func() -> void:
				if is_instance_valid(kitchen) and not kitchen.is_ready() and inventory.spend_brains(1):
					kitchen.finish_now()
					_save_soon(),
			inventory.brains > 0)


func _cook(recipe: StringName) -> void:
	if not is_instance_valid(_open_kitchen) or not _open_kitchen.is_empty() or not Recipes.can_cook(recipe, barn):
		return
	var wants: Dictionary = Recipes.ALL[recipe]["wants"]
	for crop: StringName in wants:
		barn.take(crop, wants[crop])
	_open_kitchen.cook(recipe)
	_kitchen_panel.dismiss()
	Sound.play("place")
	_send_farmer(_open_kitchen.cells.position, &"plant")
	_hint.text = "%s is ready in %s." % [Recipes.title(recipe), PlotSign.brief_time(_open_kitchen.seconds_left())]
	_save_soon()


## Sells the finished dish.
func _serve(kitchen: Kitchen) -> void:
	var dish := kitchen.take_out()
	var gold: int = Recipes.ALL[dish]["gold"]
	var xp: int = Recipes.ALL[dish]["xp"]
	records.add(&"dishes_cooked")
	_earn_gold(gold, _screen_spot(kitchen.position))
	Sound.buzz()
	_float("+%d XP" % xp, kitchen.position)
	_float("+%d" % gold, kitchen.position, true, 1)
	_hint.text = "%s sold! +%d gold, +%d XP" % [Recipes.title(dish), gold, xp]
	_gain_xp(xp)
	_save_soon()


func _visit_grave(grave: Grave) -> void:
	if grave.is_empty():
		_toggle_menu(&"zombies")
		_zombies.show_tab(ZombiePicker.GRAVES)
		_open_grave = grave
		_menu.say("Who goes in this grave?")
	elif grave.is_ready():
		_raise(grave)
	else:
		_ask_panel.ask(ZombieTypes.title(grave.type), ZombieTypes.portrait(grave.type),
			"Rises in %s.\nA brain wakes it right away. You have %d." % [
				PlotSign.brief_time(grave.seconds_left()), inventory.brains],
			"Use 1 brain", func() -> void:
				if not grave.is_ready() and inventory.spend_brains(1):
					grave.finish_now()
					_save_soon(),
			inventory.brains > 0)


## Buries a corpse in the grave the player tapped, or the first empty one.
func _bury(type: StringName) -> void:
	var grave := _open_grave
	if not is_instance_valid(grave) or not grave.is_empty():
		grave = null
		for structure: Structure in structures.values():
			if structure is Grave and structure.is_empty():
				grave = structure
				break
	if grave == null:
		_menu.say("Place an empty grave first.")
		return
	if not inventory.spend(ZombieTypes.ALL[type]["price"]):
		return
	var seconds: float = ZombieTypes.ALL[type]["seconds"]
	if army.has_helper(&"shroomy"):
		seconds *= TENDED_TIME
	if Weather.now() == Weather.FOG:
		seconds *= Weather.FOG_TIME
	Sound.play("plow")
	grave.bury(type, _find_mutation(grave.cells.position), seconds)
	_open_grave = null
	_menu.close()
	_send_farmer(grave.cells.position, &"plant")
	_hint.text = "%s rises in %s." % [ZombieTypes.title(type), PlotSign.brief_time(grave.seconds_left())]
	if Daylight.is_night():
		_hint.text += " Graves work faster at night!"
	_save_soon()


## A crop growing beside a grave may change the zombie in it.
func _find_mutation(cell: Vector2i) -> StringName:
	var crops: Array[StringName] = []
	for near in Neighbors.beside(cell):
		if plots.has(near) and not plots[near].crop_id.is_empty():
			crops.append(plots[near].crop_id)
	if crops.is_empty() or randf() >= ZombieTypes.MUTATION_CHANCE:
		return &""
	return crops.pick_random()


func _raise(grave: Grave) -> void:
	if army.is_full():
		_hint.text = "Your farm is full: %d zombies. A bigger barn makes room." % army.zombies.size()
		grave.wobble()
		return
	var zombie := grave.raise()
	Sound.play("rise")
	var is_first := army.add(zombie)
	_walkers[zombie].position = grave.position + Vector2(0, 40)
	records.add(&"zombies_grown")
	if not zombie.mutation.is_empty():
		records.add(&"mutants_grown")
	var xp: int = ZombieTypes.ALL[zombie.type]["xp"]
	_hint.text = "%s joined your army! +%d XP" % [zombie.title(), xp]
	if is_first:
		_ask_panel.tell("New zombie: %s!" % ZombieTypes.title(zombie.type),
			ZombieTypes.picture(zombie.type), "%s\nFind it in Zombies and in the Zompedia." % ZombieTypes.ALL[zombie.type]["ability"])
	_gain_xp(xp)
	_save_soon()


func _feed(zombie: Zombie, crop_id: StringName) -> void:
	if not zombie.meal.is_empty() or barn == null or barn.take(crop_id, 1) == 0:
		return
	zombie.meal = crop_id
	Sound.groan()
	_zombie_panel.refresh(barn, inventory.brains)
	army.changed.emit()
	_save_soon()


func _switch_job(zombie: Zombie) -> void:
	zombie.is_helping = not zombie.is_helping
	_zombie_panel.refresh(barn, inventory.brains)
	army.changed.emit()
	_save_soon()


func _wake(zombie: Zombie) -> void:
	if not zombie.is_out() or not inventory.spend_brains(1):
		return
	zombie.back_at = 0.0
	Sound.play("wake")
	_zombie_panel.refresh(barn, inventory.brains)
	army.changed.emit()
	_save_soon()


func _release(zombie: Zombie) -> void:
	army.remove(zombie)
	_hint.text = "%s wandered off. Good luck out there!" % zombie.title()
	_save_soon()


func _describe_zombie(type: StringName) -> void:
	var about := ZombieTypes.ALL[type]
	if army.grown.get(type, 0) == 0:
		_ask_panel.tell("???", ZombieTypes.picture(type),
			"Nobody has seen this one yet. Its corpse is sold from level %d." % Unlocks.level_of(type))
		_ask_panel.hide_picture()
		return
	_ask_panel.tell(about["title"], ZombieTypes.picture(type),
		"Health %d, damage %d, speed %d\n\n%s\n\nOn the farm: %s" % [
			about["health"], about["damage"], roundi(about["speed"] * 10), about["ability"], about["job"]])


func _describe_mutation(crop_id: StringName) -> void:
	var mutation := ZombieTypes.MUTATIONS[crop_id]
	var picture := Sprites.crop_stages(crop_id)[Plot.Stage.HARVESTED]
	if army.mutated.get(crop_id, 0) == 0:
		_ask_panel.tell("???", picture, "What if something grew right beside a grave?")
		_ask_panel.hide_picture()
		return
	_ask_panel.tell(mutation["title"], picture, "Zombies buried beside a %s can turn out like this: %s." % [
		CROPS[crop_id].to_lower(), mutation["text"]])


func _invade(line: Array[Zombie], rival := Rival.FIRST) -> void:
	if _invasion or not Rival.is_open(rival, records) or line.size() < InvasionPicker.FEWEST or not energy.spend(line.size() * Energy.PER_ZOMBIE):
		return
	_menu.close()
	for zombie in line:
		zombie.is_away = true
	_invasion = Invasion.new(line, rival, records.wins_at(rival))
	if GameSettings.tutorials():
		for lesson: StringName in Invasion.LESSONS:
			if lesson not in _guide.seen:
				_invasion.lessons.append(lesson)
	_invasion.finished.connect(_come_home)
	_sky.hide()
	Sound.play_ambience("")
	add_child(_invasion)
	_hud.hide()
	_save_soon()


## Beaten zombies go back into the ground for a while, without needing a grave.
func _come_home(is_won: bool, down: Array[Zombie], beaten: int) -> void:
	var line := _invasion.line
	var fighters := _invasion.zombies
	records.add(&"moves_used", _invasion.moves_used)
	var rival := _invasion.rival
	for lesson in _invasion.learned:
		_guide.mark_seen(lesson)
	_invasion.queue_free()
	_invasion = null
	Sound.play_music("farm")
	_sky.show()
	if _sky.weather == Weather.RAIN:
		Sound.play_ambience("rain")
	_hud.show()
	var now := Time.get_unix_time_from_system()
	for zombie in line:
		zombie.is_away = false
		zombie.meal = &""
	for zombie in down:
		zombie.back_at = now + ZombieTypes.ALL[zombie.type]["seconds"] * REGROW_TIME
	var wins := records.wins_at(rival)
	var closed := Rival.ALL.keys().filter(func(id: StringName) -> bool: return not Rival.is_open(id, records))
	var gold := Rival.gold(rival, wins) if is_won else beaten * Rival.CONSOLATION
	var news := ""
	var promoted: Array[Zombie] = []
	if is_won:
		for zombie in line:
			var rank := zombie.rank()
			zombie.wins += 1
			if zombie.rank() > rank:
				promoted.append(zombie)
		news = "You brought home %d gold and %s!" % [gold, Rival.brains_text(rival, wins)]
		inventory.add_brains(Rival.brains(rival, wins))
		records.add_win(rival)
		if Rival.ALL[rival].has("boss"):
			records.add(&"bosses_beaten")
		if down.is_empty():
			records.add(&"unhurt_wins")
		if line.all(func(zombie: Zombie) -> bool: return zombie.type == &"shambo"):
			records.add(&"shambo_wins")
		for id: StringName in closed:
			if Rival.is_open(id, records):
				news += "\nYou can now invade %s!" % Rival.title(id)
		records.beat(&"best_loot", gold)
	elif gold > 0:
		news = "The farmhands held out, but you grabbed %d gold on the way." % gold
	else:
		news = "The farmhands held out this time."
	_earn_gold(gold)
	if not down.is_empty():
		news += "\nThe ones who were knocked out will be back soon."
	army.changed.emit()
	_results_panel.open("Victory!" if is_won else "Not this time", news, line, fighters, promoted)
	if is_won:
		_hud.add_child(Confetti.new())
		_gain_xp(Rival.xp(rival, wins))
	_save_soon()


## Finds something for a helper to do. Helpers wait while the player is busy.
func _find_work(walker: FarmZombie) -> void:
	if mode != Mode.WORK or _is_pressing:
		return
	var type := walker.zombie.type
	var cells := plots.keys().filter(func(cell: Vector2i) -> bool: return _has_work(type, plots[cell]))
	if cells.is_empty():
		return
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return walker.position.distance_to(plots[a].position) < walker.position.distance_to(plots[b].position))
	var plot := plots[cells[0]]
	walker.send_to_work(plot.position + WORK_SPOT * 0.6, func() -> void:
		var cell: Variant = plots.find_key(plot)
		# The player may have been faster, or taken the plot away.
		if cell != null and mode == Mode.WORK and _has_work(type, plot):
			_help(type, cell))


func _has_work(type: StringName, plot: Plot) -> bool:
	match type:
		&"brutus":
			return plot.state == Plot.State.EMPTY
		&"corny":
			return plot.state == Plot.State.PLOWED
		&"shambo":
			return plot.state == Plot.State.READY and barn != null and barn.stored() < barn.capacity()
		&"tommy":
			return plot.is_growing() and not plot.is_watered
	return false


func _help(type: StringName, cell: Vector2i) -> void:
	if type == &"tommy":
		plots[cell].water(WATER_BOOST)
		Sound.play("water")
		_save_soon()
	else:
		_work(cell, false)


## Goes back to working the farm, dropping any preview or removal.
func _stop() -> void:
	_waiting_harvest = Ground.NO_CELL
	mode = Mode.WORK
	_placed_in_a_row = 0
	_marker.clear()
	_actions.hide()
	_icons.show()


## Swaps the icons for Cancel and a confirm button, so the farm stays clear.
func _ask(confirm_text: String, color := HudStyle.GO, enabled := true, can_flip := false,
		is_done := false) -> void:
	_menu.close()
	_icons.hide()
	_actions.show_choice(confirm_text, color, enabled, can_flip,
		"Done" if is_done or mode == Mode.PLACE and _placed_in_a_row > 0 else "Cancel")


func _cancel() -> void:
	if _moving:
		_put_back()
		_hint.text = "Moving cancelled."
	elif mode == Mode.MOVE or mode == Mode.DIG:
		_hint.text = "Your farm looks great!"
	elif mode == Mode.REMOVE:
		_hint.text = "Nothing was removed."
	elif _placed_in_a_row > 0:
		_hint.text = "Your farm looks great!"
	else:
		_hint.text = "Placement cancelled."
	_stop()


func _confirm() -> void:
	match mode:
		Mode.PLACE when _is_free(_marker.cells):
			match placing:
				BuildPicker.PLOT:
					_place_plot(_marker.cells.position)
				BuildPicker.BARN:
					_place_barn(_marker.cells)
				_:
					_place_structure(_marker.cells)
		Mode.MOVE when _moving and _is_free(_marker.cells):
			_put_down()
		Mode.DIG when _marker.cells.has_area():
			_dig_up(_marker.cells.position)
		Mode.REMOVE when _marker.cells.has_area():
			_remove(_marker.cells.position)


## Something being moved doesn't stand in its own way.
func _is_free(cells: Rect2i) -> bool:
	if not Rect2i(0, 0, farm_size, farm_size).encloses(cells):
		return false
	if cells.intersects(barn_cells) and _moving != barn:
		return false
	for col in range(cells.position.x, cells.end.x):
		for row in range(cells.position.y, cells.end.y):
			var cell := Vector2i(col, row)
			var standing: Node2D = plots.get(cell, structures.get(cell))
			if standing and standing != _moving:
				return false
	return true


## The cells of whatever stands on `cell`, or an empty area.
func _cells_at(cell: Vector2i) -> Rect2i:
	if plots.has(cell):
		return Rect2i(cell, Vector2i.ONE)
	if structures.has(cell):
		return structures[cell].cells
	return barn_cells if barn_cells.has_point(cell) else Rect2i()


## Moves the preview, or the thing being moved, to `cell`, kept on the farm.
func _move_preview(cell: Vector2i) -> void:
	if mode == Mode.MOVE:
		_carry_to(cell)
		return
	var span := _span_of(placing)
	var cells := Rect2i(cell.clamp(Vector2i.ZERO, Vector2i.ONE * farm_size - span), span)
	var free := _is_free(cells)
	var color := Marker.FREE if free else Marker.BLOCKED
	var is_structure := false
	match placing:
		BuildPicker.PLOT:
			_marker.mark(cells, color, Plot.SOIL, Plot.soil_rect())
		BuildPicker.BARN:
			_marker.mark(cells, color, Barn.texture(barn_level), Barn.sprite_rect())
		_:
			is_structure = true
			_marker.mark(cells, color, Structure.texture(placing), Structure.sprite_rect(placing, _is_flipped))
	_marker.glowing = _helpful_cells(placing, cells.position)
	_ask("Place", HudStyle.GO, free, is_structure)
	if not free:
		_hint.text = "Something is in the way. Try another spot."
	elif placing == BuildPicker.PLOT:
		_hint.text = "Tap again to place a plot here." + _describe_help(cells.position)
	elif _placed_in_a_row > 0:
		_hint.text = "Placed! You have %d more, or tap Done." % inventory.amount(placing)
	else:
		_hint.text = "Drag the %s where you want it." % BuildPicker.title(placing).to_lower()


## The cells to light up while something is on its way to `cell`: whatever helps
## a plot there, or everything a well or scarecrow there would reach.
func _helpful_cells(id: StringName, cell: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if id in Neighbors.HELPERS:
		cells = Neighbors.in_reach(cell).filter(_is_on_farm)
	elif id == BuildPicker.PLOT:
		cells = Neighbors.beside(cell).filter(func(near: Vector2i) -> bool:
			return plots.has(near) and plots[near] != _moving)
		for helper in Neighbors.HELPERS:
			var near := Neighbors.find_helper(structures, cell, helper)
			if near != Ground.NO_CELL:
				cells.append(near)
	return cells


func _describe_help(cell: Vector2i) -> String:
	var help: Array[String] = []
	if Neighbors.find_helper(structures, cell, &"well") != Ground.NO_CELL:
		help.append("faster crops")
	if Neighbors.find_helper(structures, cell, &"scarecrow") != Ground.NO_CELL:
		help.append("extra gold")
	if help.is_empty() and Neighbors.beside(cell).any(func(near: Vector2i) -> bool: return plots.has(near)):
		return "\nMatching crops side by side pay 10% more."
	return "" if help.is_empty() else "\nBonus here: %s." % " and ".join(help)


func _span_of(id: StringName) -> Vector2i:
	match id:
		BuildPicker.PLOT:
			return Vector2i.ONE
		BuildPicker.BARN:
			return Barn.SPAN
	return Structure.span(id)


func _start_placing(id: StringName) -> void:
	mode = Mode.PLACE
	placing = id
	_is_flipped = false
	_center_view()
	# With no room anywhere, the preview shows what is in the way.
	_move_preview(_find_spot(_span_of(id)).max(Vector2i.ZERO))


func _flip() -> void:
	if _moving is Structure:
		_moving.flipped = not _moving.flipped
	_is_flipped = not _is_flipped
	_move_preview(_marker.cells.position)


## The free spot of this size nearest to the back of the farm, where it hides
## the least. Returns Ground.NO_CELL if there is none.
func _find_spot(span: Vector2i) -> Vector2i:
	var best := Ground.NO_CELL
	var best_depth := INF
	for col in farm_size:
		for row in farm_size:
			var cell := Vector2i(col, row)
			if col + row < best_depth and _is_free(Rect2i(cell, span)):
				best = cell
				best_depth = col + row
	return best


func _place_barn(cells: Rect2i) -> void:
	_add_barn(cells)
	Sound.play("place")
	_farmer.work_at(barn.position + BUILDING_SPOT, &"celebrate")
	var cell := _waiting_harvest
	_stop()
	_hint.text = "Barn built! Tap it to sell what you harvest."
	_save_soon()
	if plots.has(cell) and plots[cell].state == Plot.State.READY:
		_work(cell)


func _add_barn(cells: Rect2i) -> void:
	barn = Barn.new()
	barn.name = "Barn"
	barn.position = FarmMap.center_of(cells)
	barn.level = barn_level
	barn_cells = cells
	_plots.add_child(barn)
	_count_silos()


func _count_silos() -> void:
	if barn:
		barn.silos = structures.values().filter(
			func(structure: Structure) -> bool: return structure.id == &"silo").size()


## Small things often come in rows, so the next one is offered right away,
## running the way a fence does.
func _place_structure(cells: Rect2i) -> void:
	_add_structure(placing, cells, _is_flipped)
	inventory.use(placing)
	Sound.play("place")
	var spot := WORK_SPOT if cells.size == Vector2i.ONE else BUILDING_SPOT
	_farmer.work_at(FarmMap.center_of(cells) + spot, &"celebrate")
	_save_soon()
	var next := cells.position + (Vector2i.RIGHT if _is_flipped else Vector2i.DOWN)
	if not _is_free(Rect2i(next, Vector2i.ONE)):
		next = _find_spot(Vector2i.ONE)
	var left := inventory.amount(placing)
	if left == 0 or next == Ground.NO_CELL or cells.size != Vector2i.ONE:
		_stop()
		_hint.text = "%s placed!" % Structure.title(placing)
		if left == 0:
			_hint.text += " Buy more in the Store."
		return
	_placed_in_a_row += 1
	_move_preview(next)


func _add_structure(id: StringName, cells: Rect2i, is_flipped: bool) -> void:
	var structure: Structure
	match id:
		Grave.ID:
			structure = Grave.new(cells, is_flipped)
		Kitchen.ID:
			structure = Kitchen.new(cells, is_flipped)
		_:
			structure = Structure.new(id, cells, is_flipped)
	_plots.add_child(structure)
	_cover(structure)


func _cover(structure: Structure) -> void:
	var cells := structure.cells
	for col in range(cells.position.x, cells.end.x):
		for row in range(cells.position.y, cells.end.y):
			structures[Vector2i(col, row)] = structure
	_count_silos()


func _lift_structure(structure: Structure) -> void:
	for covered: Vector2i in structures.keys():
		if structures[covered] == structure:
			structures.erase(covered)
	_count_silos()


func _place_plot(cell: Vector2i) -> void:
	Sound.play("place")
	_add_plot(cell).wobble()
	_send_farmer(cell, &"idle")
	_stop()
	_hint.text = "New plot! Tap it to plow."
	_save_soon()


func _add_plot(cell: Vector2i) -> Plot:
	var plot := Plot.new()
	plot.name = "Plot_%d_%d" % [cell.x, cell.y]
	plot.position = FarmMap.to_world(cell)
	_plots.add_child(plot)
	plots[cell] = plot
	return plot


func _start_moving() -> void:
	mode = Mode.MOVE
	_moving = null
	_marker.clear()
	_ask("")
	_hint.text = "Drag something to a new spot."


func _tap_moving(cell: Vector2i) -> void:
	var there := _cells_at(cell)
	if _marker.cells.has_point(cell):
		_confirm()
	elif there.has_area() and (_moving == null or _marker.cells == _moving_from):
		if _moving:
			_put_back()
		_pick_up(cell)
	elif _moving and _is_on_farm(cell):
		_carry_to(cell)


func _pick_up(cell: Vector2i) -> void:
	_moving_from = _cells_at(cell)
	_moving = plots.get(cell, structures.get(cell, barn))
	_moving_was_flipped = _moving is Structure and _moving.flipped
	_carry_to(_moving_from.position)


func _carry_to(cell: Vector2i) -> void:
	var span := _moving_from.size
	var cells := Rect2i(cell.clamp(Vector2i.ZERO, Vector2i.ONE * farm_size - span), span)
	var free := _is_free(cells)
	_moving.position = FarmMap.center_of(cells)
	# Faint, because it lies over the thing itself.
	_marker.mark(cells, Color(Marker.FREE if free else Marker.BLOCKED, 0.3))
	var id: StringName = _moving.id if _moving is Structure else BuildPicker.PLOT if _moving is Plot else BuildPicker.BARN
	_marker.glowing = _helpful_cells(id, cells.position)
	_ask("Move here", HudStyle.GO, free, _moving is Structure)
	if not free:
		_hint.text = "Something is in the way. Try another spot."
	else:
		_hint.text = "Drag the %s where you want it." % _moving_title().to_lower()


func _moving_title() -> String:
	if _moving is Structure:
		return Structure.title(_moving.id)
	return BuildPicker.title(BuildPicker.PLOT if _moving is Plot else BuildPicker.BARN)


## Leaves the thing on its new cells, and lets the player move another.
func _put_down() -> void:
	var cells := _marker.cells
	if _moving is Plot:
		plots.erase(_moving_from.position)
		plots[cells.position] = _moving
	elif _moving is Structure:
		_lift_structure(_moving)
		_moving.cells = cells
		_cover(_moving)
	else:
		barn_cells = cells
	Sound.play("place")
	var moved := _moving_title()
	_start_moving()
	_ask("", HudStyle.GO, true, false, true)
	_hint.text = "%s moved! Drag another, or tap Done." % moved
	_save_soon()


func _put_back() -> void:
	_moving.position = FarmMap.center_of(_moving_from)
	if _moving is Structure:
		_moving.flipped = _moving_was_flipped
	_moving = null


func _start_digging() -> void:
	mode = Mode.DIG
	_marker.clear()
	_ask("")
	_hint.text = "Tap a growing crop to dig it up."


func _choose_digging(cell: Vector2i) -> void:
	if not plots.has(cell) or not plots[cell].is_growing():
		_start_digging()
		if plots.has(cell) and plots[cell].state == Plot.State.READY:
			_hint.text = "This one is ripe. Harvest it instead!"
		return
	_marker.mark(Rect2i(cell, Vector2i.ONE), Marker.BLOCKED)
	_ask("Dig up", HudStyle.STOP)
	_hint.text = "Dig up this %s? You get the seed back." % CROPS[plots[cell].crop_id].to_lower()


## Gives the seed back, so a mistake costs only time.
func _dig_up(cell: Vector2i) -> void:
	var plot := plots[cell]
	# It may have ripened while the player was deciding.
	if not plot.is_growing():
		_choose_digging(cell)
		return
	var crop_id := plot.crop_id
	plot.dig_up()
	Sound.play("remove")
	if crop_id != Prices.FREE_SEED:
		inventory.add(crop_id)
	crops_planted = maxi(0, crops_planted - 1)
	_send_farmer(cell, &"plant")
	_marker.clear()
	_ask("", HudStyle.GO, true, false, true)
	_hint.text = "%s seed saved! Ready to plant again." % CROPS[crop_id]
	_save_soon()


func _start_removing() -> void:
	mode = Mode.REMOVE
	_ask("")
	_hint.text = "Tap what you want to remove."


func _choose_removal(cell: Vector2i) -> void:
	if plots.has(cell):
		var crop: String = CROPS.get(plots[cell].crop_id, "")
		_marker.mark(Rect2i(cell, Vector2i.ONE), Marker.BLOCKED)
		_hint.text = "Remove this plot?" if crop.is_empty() else "Remove this plot and its %s?" % crop.to_lower()
	elif barn_cells.has_point(cell):
		_marker.mark(barn_cells, Marker.BLOCKED)
		var stored := barn.stored()
		_hint.text = "Remove the barn?" if stored == 0 else "Remove the barn and the %d crops in it?" % stored
	elif structures.has(cell):
		_marker.mark(structures[cell].cells, Marker.BLOCKED)
		_hint.text = "Remove the %s?" % Structure.title(structures[cell].id).to_lower()
		if structures[cell] is Grave and not structures[cell].is_empty():
			_hint.text = "Remove the grave? You lose the %s in it." % ZombieTypes.title(structures[cell].type)
		elif structures[cell] is Kitchen and not structures[cell].is_empty():
			_hint.text = "Remove the kitchen? You lose the %s in it." % Recipes.title(structures[cell].dish).to_lower()
	else:
		_marker.clear()
		_start_removing()
		return
	_ask("Remove", HudStyle.STOP)


func _remove(cell: Vector2i) -> void:
	Sound.play("remove")
	if plots.has(cell):
		plots[cell].queue_free()
		plots.erase(cell)
		_hint.text = "Plot removed."
	elif structures.has(cell):
		var structure := structures[cell]
		_lift_structure(structure)
		structure.queue_free()
		inventory.add(structure.id)
		_hint.text = "%s removed. It's back in Building." % Structure.title(structure.id)
	else:
		barn.queue_free()
		barn = null
		barn_cells = Rect2i()
		_hint.text = "Barn removed."
	_stop()
	_save_soon()


## Does the next job on a plot. Returns false if a ripe crop couldn't be stored.
## Work by a helper leaves the farmer and the player's hint alone.
func _work(cell: Vector2i, by_player := true) -> bool:
	var plot := plots[cell]
	var hint := _hint.text
	var before := plot.state
	var crop_id := plot.crop_id
	var crop_name: String = CROPS.get(crop_id, "")
	if before == Plot.State.READY and not _store_crop(plot.crop_id):
		plot.wobble()
		if by_player:
			Sound.play("no")
		if by_player and barn == null:
			_waiting_harvest = cell
			_start_placing(BuildPicker.BARN)
			if _is_free(_marker.cells):
				_hint.text = "Your harvest needs a barn. It's free!\nDrag it where you want it, then tap Place."
		return false
	if before == Plot.State.PLOWED:
		plot.grow_seconds = GROW_SECONDS[_seeds.selected]
		if Neighbors.find_helper(structures, cell, &"well") != Ground.NO_CELL:
			plot.grow_seconds *= Neighbors.WELL_TIME
	var bonus := _harvest_bonus(cell)
	plot.tap(_seeds.selected)
	if by_player and before not in [Plot.State.PLANTED, Plot.State.GROWING]:
		_send_farmer(cell, &"celebrate" if before == Plot.State.READY else &"plant")
	Sound.play({Plot.State.EMPTY: "plow", Plot.State.PLOWED: "plant", Plot.State.READY: "harvest"}.get(before, "no"))
	match before:
		Plot.State.EMPTY:
			_hint.text = "Plowed! Tap to plant, or swipe over several."
		Plot.State.PLOWED:
			_hint.text = "%s planted!" % CROPS[plot.crop_id]
			_match_neighbors(cell)
			_use_seed(plot.crop_id)
			crops_planted += 1
		Plot.State.PLANTED, Plot.State.GROWING:
			_hint.text = "%s ripe in %s. Dig it up with Tools." % [
				crop_name, PlotSign.brief_time(plot.seconds_left())]
		Plot.State.READY:
			records.add(&"crops_harvested")
			if crop_id == &"pumpkin":
				records.add(&"pumpkins_harvested")
			var coins := _pay_bonus(crop_id, bonus, plot.position)
			var earned := Experience.CROPS[crop_id]
			_float("+%d XP" % earned, plot.position)
			if coins > 0:
				_float("+%d" % coins, plot.position, true, 1)
			if by_player:
				Sound.buzz()
			if _gain_xp(earned):
				_hint.text = "You reached level %d!" % experience.level
			else:
				_hint.text = "%s stored! +%d XP. Barn: %d / %d" % [crop_name, earned, barn.stored(), barn.capacity()]
				if coins > 0:
					_hint.text += "\n+%d bonus gold" % coins
	if not by_player:
		_hint.text = hint
	_save_soon()
	return true


## From the back of the farm to the front.
func _ripe_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	cells.assign(plots.keys().filter(func(cell: Vector2i) -> bool: return plots[cell].state == Plot.State.READY))
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x + a.y < b.x + b.y)
	return cells


## One crop after the other, until the field is done or the barn is full.
func _harvest_all() -> void:
	_menu.close()
	var count := 0
	for cell in _ripe_cells():
		# The player can start something else meanwhile.
		if mode != Mode.WORK or _invasion:
			return
		if not plots.has(cell) or plots[cell].state != Plot.State.READY:
			continue
		if not _work(cell):
			return
		count += 1
		await get_tree().create_timer(HARVEST_WAVE).timeout
	if count > 1:
		_hint.text = "%d crops harvested! Barn: %d / %d" % [count, barn.stored() if barn else 0, barn.capacity() if barn else 0]


## Remembers the bonus on every plot in a pair, so the order of harvesting
## doesn't matter.
func _match_neighbors(cell: Vector2i) -> void:
	for near in Neighbors.beside(cell):
		if plots.has(near) and plots[near].crop_id == plots[cell].crop_id:
			plots[near].is_matched = true
			plots[cell].is_matched = true


## The part of a crop's price the player gets on top when harvesting here.
func _harvest_bonus(cell: Vector2i) -> float:
	var bonus := Neighbors.MATCH_BONUS if plots[cell].is_matched else 0.0
	if Neighbors.find_helper(structures, cell, &"scarecrow") != Ground.NO_CELL:
		bonus += Neighbors.SCARECROW_BONUS
	if army.has_helper(&"punkin"):
		bonus += GUARD_BONUS
	return bonus


## Pays whole coins and keeps the change for the next harvest.
func _pay_bonus(crop_id: StringName, bonus: float, at: Vector2) -> int:
	_bonus_change += Prices.CROPS[crop_id] * bonus
	# Tenths add up a hair short of a whole coin.
	var coins := floori(_bonus_change + 0.001)
	if coins > 0:
		_bonus_change = maxf(0.0, _bonus_change - coins)
		_earn_gold(coins, _screen_spot(at))
	return coins


## Goes back to the free seed after the last one of another kind.
func _use_seed(crop_id: StringName) -> void:
	inventory.use_seed(crop_id)
	if not inventory.has_seed(crop_id):
		_seeds.select(Prices.FREE_SEED)
		_icons.show_seed(Prices.FREE_SEED)
		_hint.text = "Last %s seed planted. %s seeds are next." % [
			CROPS[crop_id].to_lower(), CROPS[Prices.FREE_SEED]]


## Puts a ripe crop in the barn, or tells the player why it has to wait.
func _store_crop(crop_id: StringName) -> bool:
	if barn == null:
		_hint.text = "Build a barn to store your harvest."
		return false
	if not barn.store(crop_id):
		_hint.text = "Your barn is full. Tap it to sell."
		return false
	return true


func _send_farmer(cell: Vector2i, pose: StringName) -> void:
	_farmer.work_at(FarmMap.to_world(cell) + WORK_SPOT, pose)


func _expand() -> void:
	if farm_size == max_size or not inventory.spend(_land_price()):
		return
	farm_size += 1
	_show_farm()
	Sound.play("level_up")
	_show_inventory()
	_menu.close()
	_save_soon()
	_hint.text = "Your farm grew to %d x %d!" % [farm_size, farm_size]
	_center_view()


## Moves back to the whole farm. After buying land that zooms out, and the
## backdrop stretches along with it.
func _center_view() -> void:
	if _camera_tween:
		_camera_tween.kill()
	_camera_tween = create_tween().set_parallel() \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_camera_tween.tween_property(_camera, "position", _farm_center(), ZOOM_SECONDS)
	_camera_tween.tween_property(_camera, "zoom", Vector2.ONE * _fitting_zoom(), ZOOM_SECONDS)
	# On its own, so a touch that stops the view doesn't stop the backdrop.
	create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT) \
		.tween_property(_ground, "backdrop_size", float(farm_size), ZOOM_SECONDS)
