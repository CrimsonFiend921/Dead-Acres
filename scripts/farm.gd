class_name Farm
extends Node2D
## The farm: open grass where the player places plots, buildings and
## decorations, works the plots by tapping or swiping, and stores what they
## harvest. Everything standing on the farm was put there by the player.
## Dragging looks around, unless it starts on a plot with work to do.
## The farm saves itself after every change. Larger jobs have scripts of their
## own: FarmBuilder, FarmLessons, FarmSaver, FarmView and ZombieKeeper.

enum Mode { WORK, PLACE, EDIT, DIG, PHOTO }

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
	&"chili": "Chili",
	&"eggplant": "Eggplant",
	&"garlic": "Garlic",
	&"artichoke": "Artichoke",
	&"beet": "Beet",
	&"pineapple": "Pineapple",
	&"ghost_pepper": "Ghost pepper",
	&"dragon_fruit": "Dragon fruit",
	&"brain_berry": "Brain berry",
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
	&"chili": 3 * 60 * 60.0,
	&"eggplant": 5 * 60 * 60.0,
	&"garlic": 8 * 60 * 60.0,
	&"artichoke": 10 * 60 * 60.0,
	&"beet": 12 * 60 * 60.0,
	&"pineapple": 16 * 60 * 60.0,
	&"ghost_pepper": 20 * 60 * 60.0,
	&"dragon_fruit": 24 * 60 * 60.0,
	&"brain_berry": 6 * 60 * 60.0,
}
## From this level the game tells about seasons and holidays.
const SEASON_LEVEL := 4

## How far a finger may slide, in pixels, and still count as a tap.
const TAP_SLOP := 24.0
## A swipe is checked for plots this often along its way, in pixels, so a quick
## finger skips none.
const SWIPE_STEP := 16.0
## In cells, with the one in front of it.
const TALLEST_CROP := 5
## The plot states a swipe can work on.
const SWIPEABLE: Array[Plot.State] = [Plot.State.EMPTY, Plot.State.PLOWED, Plot.State.READY]
## How much one notch of a mouse wheel zooms, for playing on a computer.
const WHEEL_ZOOM := 1.1
## Bonuses from helpers: glowing, sunny and crunchy zombies.
const GUARD_BONUS := 0.1
const SUNNY_XP := 1.1
const CRUNCHY_EVERY := 10
## A harvest this rarely hides a brain berry seed.
const RARE_CHANCE := 0.015
const HINT_BOTTOM := 268.0
const DEAF_SECONDS := 0.35
const GUIDE_TOP := 268.0
## The same on a phone on its side.
const SIDE_HINT_BOTTOM := 190.0
const SIDE_GUIDE_TOP := 172.0
## Where the bars and buttons at the top are, from the sides of the screen.
const TOP_EDGE := Vector2(24, 28)
const ACTIONS_BOTTOM := Vector2(112, 32)
## What the dog finds: mostly coins, sometimes seeds, rarely a brain.
const FIND_BRAIN := 0.06
const FIND_SEEDS := 0.3
const FIND_COINS := Vector2i(10, 40)
## Between two crops, when all of them are watered.
const HARVEST_WAVE := 0.07
## The chance for a golden crop, and what it pays on top, compared with a plain one.
const GOLDEN_CHANCE := 0.02
const GOLDEN_PRICE := 10
## With a ghostly helper on the field they come up more often.
const GHOSTLY_LUCK := 1.5
## With a wheelbarrow, one crop in so many brings another.
const WHEELBARROW_EVERY := 5
## Someone this close in front of a crop hides it.
const IN_FRONT := Vector2(100, 160)
const SEE_THROUGH := 0.4
## How often it is looked up who stands in front of a ripe crop.
const SEE_THROUGH_CHECK := 0.1
## Every plot grows at least this often, in frames. A few plots do it all the time.
const GROW_ROUND := 15
const GROW_AT_ONCE := 60
const LIGHT_CHECK_SECONDS := 20.0
## Every legend star brings so many brains.
const LEGEND_BRAINS := 5
## How often the farm counts what waits for the player.
const WAITING_SECONDS := 1.0
const INTRO_SCENE := "res://scenes/intro.tscn"
const CORNER_BUTTON_SIZE := 100.0
const SEASON_DIAL_SIZE := 200.0
const BADGE_SIZE := 116.0
## Where "+2 XP" starts, above the middle of a plot.
const FLOAT_HEIGHT := 130.0
## Where the farmer stands to work a cell, from its center.
var farm_size := Land.START
## Only counted, for the player's records.
var crops_planted := 0
var inventory := Inventory.new()
var experience := Experience.new()
var promo_codes := PromoCodes.new()
var energy := Energy.new()
var knacks := Knacks.new()
var orders := Orders.new()
var records := Records.new()
var goals := Goals.new(records)
var challenges := Challenges.new(records)
var event := WeeklyEvents.new(records)
var raids := Raids.new()
## When the farm was last saved, or 0 for a new one.
var left_at := 0.0
var golden_chance := GOLDEN_CHANCE
var rare_chance := RARE_CHANCE
## For tests: how much likelier than usual extra crops are.
var extra_luck := 1.0
var trophies := Trophies.new()
var boosters := Boosters.new()
var shortcuts := Shortcuts.new()
var paid_items := PaidItems.new()
var mixed_harvest := MixedHarvest.new()
var endless_week := EndlessWeek.new()
var army := Army.new()
var outfit := Outfit.new()
var daily := DailyReward.new()
var brain_days := BrainDays.new()
var crop_of_day := CropOfDay.new()
var dog: Dog
var cat: FarmPet
var pets := Pets.new()
## The building that the last level opened, until the player looks into the shop.
var _new_in_shop: StringName = &""
var plots: Dictionary[Vector2i, Plot] = {}
var barn: Barn
var barn_cells := Rect2i()
## Kept when the barn is removed, so upgrades are never lost.
var barn_level := 0
## Everything else the player placed, under each cell it covers.
var structures: Dictionary[Vector2i, Structure] = {}
## Counts every change to what stands where.
var layout := 0
## Many jobs get done at once, before the player looks. Nothing shows until the end.
var is_in_bulk := false
var mode := Mode.WORK:
	set(value):
		mode = value
		_ground.shows_grid = mode in [Mode.PLACE, Mode.EDIT]
## Whether the player holds the chosen seed. Only then do taps and swipes plant.
var holds_seed := false
## The plot that gets the seed the player is picking right now.
var _wants_seed := Ground.NO_CELL
## A second tap on Done must not reach what was under the button, for this many seconds.
var _deaf_for := 0.0
## What is being placed: BuildPicker.PLOT, BuildPicker.BARN or a structure's id.
var placing: StringName = &""

## Structures placed since the player picked one from the Building menu.
var _placed_in_a_row := 0

var _press_position := Vector2.ZERO
var _press_cell := Vector2i.ZERO
## A ripe crop that goes into the barn as soon as there is one.
var _waiting_harvest := Ground.NO_CELL
var _is_pressing := false
var _pressed_plot: Plot
## The plot whose turn it is to grow.
var _next_plot := 0
var _gates: Array[Structure] = []
var _is_dragging := false
## While the player drags a preview: the pressed cell within it.
var _grab := Ground.NO_CELL
## While the player swipes over plots: the job, which is the state of the first plot.
var _is_swiping := false
var _swipe_state := Plot.State.EMPTY
## The plot, barn or structure being moved. It follows the marker.
var _moving: Node2D
var _camera_tween: Tween
## Where each finger is, while two of them zoom and move the view.
var _fingers: Dictionary[int, Vector2] = {}
## The player started over, so this farm must not be saved again.
var _is_erased := false
## The grave the player tapped to bury something in.
var _open_grave: Grave
var _walkers: Dictionary[Zombie, FarmZombie] = {}
var _paths := Paths.new(self)
## The wild land behind the farm, and in front of it.
var _forests: Array[Forest] = [Forest.new(false), Forest.new(true)]
var _luck := RandomNumberGenerator.new()
## Who still has to look for a way after the last change to the farm.
var _in_the_way: Array[Node2D] = []
## Who stands in front of a ripe crop.
var _in_front: Array[Node2D] = []
var _look_in_front_in := 0.0
var _zombie_panel := ZombiePanel.new()
var _ask_panel := AskPanel.new()
var _results_panel := ResultsPanel.new()
var _teams_panel := TeamsPanel.new()
var _errands_panel := ErrandsPanel.new()
var _pets_panel := PetsPanel.new()
var _moon_panel := MoonPanel.new()
var _rule_panel := RulePanel.new()
var _collection_panel := CollectionPanel.new()
var _plant_panel := PlantPanel.new()
## The player just began again, and hasn't been congratulated yet.
var has_prestiged := false
## The rule the player wants on the new farm.
var _next_rule: StringName = &""
var _soil_panel := SoilPanel.new()
var _settings_panel := SettingsPanel.new()
var _records_panel := RecordsPanel.new()
var _goals_panel := GoalsPanel.new()
var _levels_panel := LevelsPanel.new()
var _trophies_panel := TrophiesPanel.new()
var _roadmap_panel := RoadmapPanel.new()
## Trophies the player hasn't been told about yet.
var _new_trophies: Array[StringName] = []
## Reached goals the player has already been told about.
var _told_goals: Array[StringName] = []
var _told_challenges := 0
var _told_steps := 0
var _daily_panel := DailyPanel.new()
## What went on without the player has been told.
var _is_welcomed := false
var _homecoming := Homecoming.new(self)
## Nothing else pops up while the farm looks what went on.
var _is_looking_around := false
var _homecoming_panel := HomecomingPanel.new()
var _guide := Guide.new()
var _hint := Message.new()
## The player saw a tip that isn't saved yet.
var _is_tip_new := false
## Dialogs that explain themselves the first time, and their tips.
var _dialog_tips: Dictionary[Dialog, StringName] = {}
## The battle that covers the farm, or null.
var _invasion: Invasion
var _photo_mode: PhotoMode
## For tests: whether the farmer wanders off with nothing to do.
var strolls := true
## Parts of a coin from harvest bonuses, until they make a whole one.
var _bonus_change := 0.0
## The last level the player has seen the news about.
var _celebrated_level := 1
var _level_panel := LevelPanel.new()
var _farmer_panel := FarmerPanel.new()
var _order_panel := OrderPanel.new()
var _sky := FarmSky.new()
## The clock at the top, and the window it opens.
var _season_dial := SeasonDial.new(SEASON_DIAL_SIZE)
var _badge := PrestigeBadge.new(BADGE_SIZE)
var _season_panel := SeasonPanel.new()
var _pencil: BaseButton
## The season the player last saw, or empty on a new farm.
var season: StringName = &""
## The week whose season the player was told about, or -1 before there is one.
var season_week := -1
## Tells about the weather, unless it is clear.
var _weather_button := HudStyle.icon_button(null, CORNER_BUTTON_SIZE)
var _waiting_panel := WaitingPanel.new()
## Shows how many things wait for the player, and lists them.
var _waiting_button := HudStyle.button("", Vector2(CORNER_BUTTON_SIZE, CORNER_BUTTON_SIZE), 42)
var _look_around_in := 0.0
var _kitchen_panel := KitchenPanel.new()
## The kitchen the player tapped to cook something in.
var _open_kitchen: Kitchen
var _greenhouse_panel := GreenhousePanel.new()
var _open_greenhouse: Greenhouse

## The parts of the farm that have a script of their own.
var _lessons := FarmLessons.new(self)
var _saver := FarmSaver.new(self)
var _view := FarmView.new(self)
var _builder := FarmBuilder.new(self)
var _keeper := ZombieKeeper.new(self)
var _chores := Chores.new(self)
var _challenge_keeper := ChallengeKeeper.new(self)
var _event_keeper := EventKeeper.new(self)
var _rounds := FieldRounds.new(self)
var _waiting := Waiting.new(self)
var _care := CropCare.new(self)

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
@onready var _shop: ShopPicker = _menu.shop
@onready var _store: StorePicker = _menu.store
@onready var _zombies: ZombiePicker = _menu.zombies
@onready var _closet: ClosetPicker = _menu.closet
@onready var _raid: InvasionPicker = _menu.invasion
@onready var _zompedia: Zompedia = _menu.zompedia
@onready var _upgrades: UpgradePicker = _menu.upgrade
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
	Shape.follow(get_window())
	_hud.add_child(_hint)
	_hud.move_child(_hint, _actions.get_index())
	_hint.sit_above(HINT_BOTTOM)
	_hud.add_child(_care)
	_hud.move_child(_care, _icons.get_index() + 1)
	_seeds.setup(CROPS, GROW_SECONDS)
	_seeds.seed_selected.connect(_take_seed)
	_icons.done_pressed.connect(func() -> void:
		_deaf_for = DEAF_SECONDS
		_put_seed_away())
	_show_seed()
	_seeds.shop_wanted.connect(_open_shop)
	_shop.setup(CROPS)
	_shop.buy_pressed.connect(_buy)
	_upgrades.bought.connect(_improve)
	_shop.packs_changed.connect(_show_inventory)
	_store.setup()
	_store.booster_bought.connect(_boost)
	_store.shortcut_bought.connect(_buy_shortcut)
	_icons.field.pressed.connect(_rounds.start)
	shortcuts.changed.connect(func() -> void: _icons.field.show_owned(shortcuts))
	_icons.clock.boosters = boosters
	boosters.changed.connect(_follow_boosters)
	_barn_panel.setup(CROPS)
	_barn_panel.sold.connect(_sell)
	_barn_panel.sold_everything.connect(_sell_everything)
	_barn_panel.upgrade_pressed.connect(_upgrade_barn)
	_order_panel.fill_pressed.connect(_fill_order)
	_order_panel.daily_pressed.connect(_fill_daily_order)
	_order_panel.swap_pressed.connect(func(index: int) -> void:
		orders.swap(index, experience.level)
		_order_panel.refresh(barn)
		_saver.save_soon())
	_kitchen_panel.cook_pressed.connect(_cook)
	_greenhouse_panel.grow_pressed.connect(_grow_inside)
	_kitchen_panel.upgrade_pressed.connect(func() -> void:
		_kitchen_panel.dismiss()
		_offer_upgrade(_open_kitchen))
	_greenhouse_panel.upgrade_pressed.connect(func() -> void:
		_greenhouse_panel.dismiss()
		_offer_upgrade(_open_greenhouse))
	_zombie_panel.setup(CROPS)
	_zombie_panel.feed_pressed.connect(_keeper.feed)
	_zombie_panel.job_pressed.connect(_keeper.switch_job)
	_zombie_panel.wake_pressed.connect(_keeper.wake)
	_zombie_panel.release_pressed.connect(_keeper.ask_release)
	_zombie_panel.favorite_pressed.connect(_keeper.switch_favorite)
	_zombie_panel.hat_pressed.connect(_change_hat)
	_zombie_panel.nature_pressed.connect(_keeper.change_nature)
	_zombie_panel.train_pressed.connect(_keeper.train)
	_zombie_panel.name_given.connect(func() -> void:
		army.changed.emit()
		_saver.save_soon())
	_zombies.zombie_pressed.connect(_keeper.show_zombie)
	_zombies.bury_pressed.connect(_keeper.bury)
	_zompedia.zombie_pressed.connect(_keeper.describe_zombie)
	_zompedia.collection_pressed.connect(_keeper.show_collection)
	_zompedia.mutation_pressed.connect(_keeper.describe_mutation)
	_zompedia.plant_pressed.connect(func(crop_id: StringName) -> void: _plant_panel.open(crop_id, records, outfit, experience.level))
	army.changed.connect(_show_army)
	_raid.invade_pressed.connect(_keeper.invade)
	_raid.lines_changed.connect(_saver.save_soon)
	_raid.teams_pressed.connect(_keeper.show_teams)
	_zombies.errands_pressed.connect(_keeper.show_errands)
	_moon_panel.chosen.connect(_confirm_prestige)
	_rule_panel.chosen.connect(_choose_gifts)
	_errands_panel.send_pressed.connect(_keeper.send_errand)
	_errands_panel.send_all_pressed.connect(_keeper.send_all_errands)
	_teams_panel.team_pressed.connect(_keeper.send_team)
	_pets_panel.go_pressed.connect(pets.switch)
	_pets_panel.train_pressed.connect(_train_pet)
	_pets_panel.shop_pressed.connect(func(kind: StringName) -> void:
		if _has(BuildPicker.SHOP):
			_open_shop(Pets.house_of(kind))
		else:
			_hint.text = "Place your shop first. It waits under Building.")
	_pets_panel.collar_pressed.connect(_show_collar)
	_raid.pets_pressed.connect(_open_pets)
	_closet.look_pressed.connect(_choose_look)
	_store.collar_bought.connect(_buy_collar)
	pets.changed.connect(func() -> void:
		_show_pets()
		dress_houses()
		_saver.save_soon())
	_closet.pressed.connect(_dress)
	outfit.changed.connect(_show_outfit)
	_settings_panel.started_over.connect(_start_over)
	_settings_panel.farmer_chosen.connect(_choose_farmer)
	_settings_panel.code_entered.connect(_use_code)
	_settings_panel.prestige_wanted.connect(_tell_about_prestige)
	_farmer_panel.chosen.connect(_choose_farmer)
	_farmer_panel.closed.connect(_offer_present)
	_homecoming_panel.closed.connect(_offer_present)
	_daily_panel.claim_pressed.connect(_open_present)
	_goals_panel.collect_pressed.connect(_collect_goal)
	_goals_panel.challenge_pressed.connect(_challenge_keeper.collect)
	_goals_panel.page_opened.connect(_explain_goals_page)
	_goals_panel.bonus_pressed.connect(_challenge_keeper.collect_bonus)
	_goals_panel.step_pressed.connect(_event_keeper.collect)
	_goals_panel.all_pressed.connect(_collect_all)
	_trophies_panel.place_pressed.connect(_place_trophy)
	_dialog_tips = {_barn_panel: &"barn", _order_panel: &"orders", _kitchen_panel: &"kitchen", _greenhouse_panel: &"greenhouse", _zombie_panel: &"zombie", _goals_panel: &"goals", _levels_panel: &"levels", _trophies_panel: &"trophies", _roadmap_panel: &"roadmap", _homecoming_panel: &"homecoming", _pets_panel: &"pets"}
	for dialog: Dialog in _dialog_tips:
		dialog.visibility_changed.connect(func() -> void:
			if dialog.visible:
				dialog.set_tip(_guide.first_time(_dialog_tips[dialog])))
	_settings_panel.closed.connect(_apply_tutorials)
	for dialog: Dialog in [_zombie_panel, _order_panel, _kitchen_panel, _greenhouse_panel, _level_panel, _ask_panel, _results_panel, _teams_panel, _errands_panel, _pets_panel, _waiting_panel, _moon_panel, _rule_panel, _collection_panel, _plant_panel, _soil_panel, _homecoming_panel, _daily_panel, _settings_panel, _goals_panel, _records_panel, _levels_panel, _trophies_panel, _farmer_panel, _season_panel, _roadmap_panel]:
		_hud.add_child(dialog)
	_add_guide()
	inventory.changed.connect(_show_inventory)
	_follow_daylight()
	experience.changed.connect(_show_level)
	energy.changed.connect(_show_energy)
	_icons.icon_pressed.connect(_toggle_menu)
	_building.build_pressed.connect(_builder.start_placing)
	_building.shop_wanted.connect(_open_shop)
	_tools.move_pressed.connect(_toggle_edit)
	_tools.dig_pressed.connect(_builder.start_digging)
	_tools.harvest_pressed.connect(_harvest_all)
	_tools.plant_pressed.connect(_plant_all)
	_tools.water_pressed.connect(_care.water_all)
	_soil_panel.bought.connect(_care.improve_soil)
	_level.mouse_filter = Control.MOUSE_FILTER_STOP
	_level.tapped.connect(func() -> void: _levels_panel.open(experience))
	_energy.mouse_filter = Control.MOUSE_FILTER_STOP
	_energy.tapped.connect(_open_store.bind(StorePicker.BOOSTERS, Boosters.ENERGY))
	_gold.tapped.connect(_open_store.bind(PaidItems.GOLD))
	_brains.tapped.connect(_open_store.bind(PaidItems.BRAINS))
	_actions.confirmed.connect(_confirm)
	_actions.cancelled.connect(_cancel)
	_actions.rotated.connect(_builder.rotate)
	_actions.deleted.connect(_builder.delete)
	_pencil = _icons.pencil
	_hud.add_child(_pencil)
	_hud.move_child(_pencil, _icons.get_index())
	_badge.name = "PrestigeBadge"
	_badge.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_badge.mouse_filter = Control.MOUSE_FILTER_STOP
	_badge.tapped.connect(_tell_about_prestige)
	_corner.add_child(_badge)
	_season_dial.name = "Season"
	_season_dial.season_tapped.connect(func(_season: StringName) -> void:
		_guide.mark_seen(&"season_clock")
		_season_panel.open(experience.level))
	_corner.add_child(_season_dial)
	_weather_button.pressed.connect(func() -> void:
		_hint.text = "%s\nThe weather can change in %s." % [
			Weather.TEXTS[_sky.weather], PlotSign.brief_time(Weather.seconds_left())])
	_corner.add_child(_weather_button)
	_waiting_button.name = "Waiting"
	_waiting_button.hide()
	_waiting_button.pressed.connect(func() -> void:
		_guide.mark_seen(&"waiting")
		_waiting_panel.open(_waiting.lines(), mixed_harvest.text() if mixed_harvest.count() > 0 else ""))
	_corner.add_child(_waiting_button)
	_hud.layer = 2
	for forest in _forests:
		add_child(forest)
	move_child(_forests[0], $World.get_index())
	move_child(_forests[1], $World.get_index() + 1)
	add_child(_sky)
	Experience.part = 1.0
	_saver.load_save()
	Rewards.level = experience.level
	_farmer.scale = Vector2.ONE * Stature.on_farm("man")
	_farmer.position = _paths.free_near(_farmer_home())
	_farmer.paths = _paths
	_paths.changed.connect(func() -> void:
		_in_the_way = figures()
		_find_gates())
	_find_gates()
	_follow_weather(true)
	_celebrated_level = experience.level
	orders.fill_board(experience.level)
	_show_army()
	_show_outfit()
	_show_level()
	_raid.brain_days = brain_days
	_raid.endless_week = endless_week
	_show_energy()
	_told_goals = goals.reached()
	_win_trophies()
	_told_challenges = challenges.waiting()
	_told_steps = event.waiting()
	_show_goals()
	Reminders.cancel()
	_apply_tutorials()
	GameSettings.apply_screen()
	_guide.refresh()
	Sound.play_music("farm")
	_show_farm()
	_view.open_on(_farmer)
	get_viewport().size_changed.connect(_fit_screen)
	_fit_screen()
	_stop()
	_challenge_keeper.renew()
	_event_keeper.renew()
	_renew_crop_of_day()
	if _guide.is_done and not _has(BuildPicker.SHOP) and barn:
		_guide.suggest(&"shop_building")
	if not BottomMenu.opening.is_empty():
		_toggle_menu(BottomMenu.opening)
		BottomMenu.opening = &""
	if experience.level >= SEASON_LEVEL:
		_guide.suggest(&"season_clock")
		_guide.suggest(&"season_crops")
		if not GameSettings.has_reminders():
			_guide.suggest(&"reminders")
		if not GameSettings.saves_battery():
			_guide.suggest(&"battery")
		var holiday := Holidays.now()
		if not holiday.is_empty():
			var about := Holidays.ALL[holiday]
			_hint.text = "It's %s!\nThe shop has a %s, and the Closet has a new hat." % [
				about["title"], Structure.title(about["decoration"]).to_lower()]
	_follow_season()
	if outfit.person.is_empty():
		_farmer_panel.popup()
	else:
		await _welcome_back()
	_is_welcomed = true


## Tells what went on while the player was away, before the present of the day.
func _welcome_back() -> void:
	var away := Time.get_unix_time_from_system() - left_at
	if left_at > 0.0 and away >= Homecoming.LEAST_SECONDS and _invasion == null and mode == Mode.WORK:
		_is_looking_around = true
		# The plots find out what ripened.
		_grow_plots(plots.size())
		await get_tree().process_frame
		await get_tree().process_frame
		_is_looking_around = false
		var lines := _homecoming.look_around(away)
		left_at = 0.0
		if not lines.is_empty():
			_homecoming_panel.open(away, lines)
			return
	_offer_present()


func _offer_present() -> void:
	# New players build their barn first.
	if barn and daily.is_waiting():
		_daily_panel.open(daily)


func _choose_farmer(person: StringName) -> void:
	outfit.be(person)
	Sound.play("plant")
	_saver.save_soon()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_go_back()
		# Android can end a paused app without warning.
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_EXIT_TREE:
			_fingers.clear()
			if what == NOTIFICATION_APPLICATION_PAUSED:
				left_at = Time.get_unix_time_from_system()
				_saver.save_on_leaving()
			_saver.save_now()
			if what == NOTIFICATION_APPLICATION_PAUSED and GameSettings.has_reminders():
				Reminders.schedule(_plan_reminders())
		NOTIFICATION_APPLICATION_RESUMED:
			Reminders.cancel()
			if is_node_ready() and _invasion == null and mode == Mode.WORK and not _hud.get_children().any(func(child: Node) -> bool: return child is Dialog and child.visible):
				_welcome_back()


## The phone's back button backs out of what is open before it quits.
func _go_back() -> void:
	var dialogs := _hud.get_children().filter(func(child: Node) -> bool: return child is Dialog and child.visible)
	if _invasion:
		_invasion.retreat_now()
	elif _photo_mode:
		_photo_mode.back()
	elif not dialogs.is_empty():
		# Pages such as How to play open on top of their dialog.
		var last: Dialog = dialogs[-1]
		while last.top_page():
			last = last.top_page()
		last.dismiss()
	elif _icons.is_open:
		_icons.set_open(false)
	elif not _menu.current.is_empty():
		_menu.close()
	elif mode != Mode.WORK:
		_cancel()
	elif holds_seed:
		_put_seed_away()
	else:
		get_tree().quit()


## The pencil starts editing the farm, and ends it.
func _toggle_edit() -> void:
	_icons.set_open(false)
	_menu.close()
	if mode == Mode.EDIT:
		if _moving:
			_builder.put_back()
		_cancel()
		return
	if mode != Mode.WORK:
		_cancel()
	if barn == null and plots.is_empty() and structures.is_empty():
		_hint.text = "Place something first. Then you can edit it here."
		return
	_guide.suggest(&"editing")
	_builder.start_editing()


## Back to the intro screen. Leaving the farm saves it.
func _go_home() -> void:
	get_tree().change_scene_to_file(INTRO_SCENE)


## Opens what is behind an icon, or closes a bottom menu that is already open.
func _toggle_menu(menu: StringName) -> void:
	if menu == &"edit":
		_toggle_edit()
		return
	_icons.set_open(false)
	if menu in [&"goals", &"roadmap", &"trophies", &"high_score", &"photo", &"settings", &"home"]:
		_menu.close()
		match menu:
			&"goals":
				_open_goals()
			&"roadmap":
				_roadmap_panel.open()
			&"trophies":
				_trophies_panel.open(self)
			&"high_score":
				_records_panel.open(records, experience.level)
			&"photo":
				_start_photo()
			&"settings":
				_settings_panel.has_prestige = experience.level >= Unlocks.level_of(Prestige.ID) or records.count(Prestige.COUNT) > 0
				_settings_panel.open()
			&"home":
				_go_home()
		return
	if _menu.current == menu:
		_menu.close()
		return
	_open_grave = null
	_zombies.beside = ""
	_wants_seed = Ground.NO_CELL
	_show_inventory()
	_tools.refresh(barn != null or not plots.is_empty() or not structures.is_empty(), plots.values().any(func(plot: Plot) -> bool: return plot.is_growing()), _ripe_cells().size(), _bare_cells().size(),
		_care.dry_cells().size(), experience.level)
	if menu == &"zompedia":
		_zompedia.refresh(army)
		_zompedia.show_plants(records, experience.level)
	_menu.open(menu)
	if menu == &"closet" and not Costumes.drawn().is_empty():
		_guide.mark_seen(&"costumes")


## Leaves only the farm on the screen.
func _start_photo() -> void:
	mode = Mode.PHOTO
	get_tree().set_group(PlotSign.GROUP, "modulate", Color.TRANSPARENT)
	_hud.hide()
	_photo_mode = PhotoMode.new(experience.level, records.count(Prestige.COUNT))
	_photo_mode.closed.connect(func() -> void:
		_photo_mode.queue_free()
		_photo_mode = null
		get_tree().set_group(PlotSign.GROUP, "modulate", Color.WHITE)
		_hud.show()
		_stop())
	add_child(_photo_mode)


## Whether there is still a spot for the shop.
func _can_build_shop() -> bool:
	return _builder.room_near(Vector2i.ZERO, Structure.span(BuildPicker.SHOP)).has_area()


## Opens the shop where it sells `id`. Without one, the player puts it up first,
## unless the farm is full.
func _open_shop(id: StringName) -> void:
	if not _has(BuildPicker.SHOP) and _can_build_shop():
		_menu.close()
		_builder.start_placing(BuildPicker.SHOP)
		_hint.text = "First you need a shop. It's free!\nDrag it where you want it, then tap Place."
		return
	_show_inventory()
	_menu.open(&"shop")
	_shop.show_item(id)


## The player picked a seed, and holds it until Done. It goes right into the plot that was
## tapped before.
func _take_seed(id: StringName) -> void:
	_menu.close()
	_show_seed()
	hold_seed(true)
	_hint.text = "%s seeds in your hand. Tap or swipe plowed plots, then tap Done." % CROPS[id]
	var cell := _wants_seed
	_wants_seed = Ground.NO_CELL
	if plots.has(cell) and _next_job(plots[cell]) == Plot.State.PLOWED:
		_line_up(cell)
	if _guide.is_done:
		_guide.suggest(&"holding")


func hold_seed(is_held: bool) -> void:
	holds_seed = is_held
	_icons.show_holding(is_held)


func _put_seed_away() -> void:
	hold_seed(false)
	_hint.text = "Seeds put away. Pick one again to plant more."


## Opens the seeds for a plowed plot, unless the player holds one already.
func _ask_for_seed(cell: Vector2i) -> void:
	_toggle_menu(&"seeds")
	_wants_seed = cell


## What a tap or a swipe can do on this plot, or Chores.BUSY. A plot in the line has to wait
## its turn, so an impatient tap never adds a second job.
func _next_job(plot: Plot) -> int:
	return Chores.BUSY if plot.is_lined_up else _chores.state_ahead(plot)


## Shows the seed in use on its button on the farm.
func _show_seed() -> void:
	var id := _seeds.selected
	_icons.show_seed(id)
	_icons.show_seed_count("" if id == Prices.FREE_SEED else str(inventory.amount(id)))


## Updates every place that shows gold or what the player owns.
func _show_inventory() -> void:
	army.capacity = Barn.LEVELS[barn_level]["army"] + (Structure.HOTEL_ROOM if _has(Structure.HOTEL) else 0)
	_gold.show_amount(inventory.gold)
	_brains.show_amount(inventory.brains)
	# The menus catch up when they open, or when the farmer is done.
	if is_in_bulk or _menu.current.is_empty() and _chores.is_long():
		_show_seed()
		return
	_count_graves()
	_zombies.refresh(army, inventory.gold, experience.level)
	_raid.refresh(army, energy, records)
	_seeds.refresh(inventory, experience.level)
	_show_seed()
	_building.refresh(inventory, experience.level, _builder.has_room(), barn != null, _has(BuildPicker.SHOP), farm_size)
	_shop.refresh(inventory, experience.level, farm_size)
	_show_upgrades()
	_store.refresh(boosters, inventory, energy, shortcuts, paid_items, pets, experience.level)
	_closet.refresh(outfit, inventory, pets)
	_raid.show_pets(pets, inventory)


## Tells the army who still lies in a grave, because those take up room as well.
func _count_graves() -> void:
	army.farm_size = farm_size
	army.level = experience.level
	army.buried.clear()
	for structure: Structure in structures.values():
		if structure is Grave and not structure.is_empty():
			army.buried[structure.type] = army.buried.get(structure.type, 0) + 1


## Updates the menus and who strolls around the farm.
func _show_army() -> void:
	_show_inventory()
	_zompedia.refresh(army)
	for zombie: Zombie in _walkers.keys():
		if zombie not in army.zombies:
			_walkers[zombie].queue_free()
			_walkers.erase(zombie)
	for zombie in army.zombies:
		if not _walkers.has(zombie):
			var walker := FarmZombie.new(zombie, _paths)
			walker.position = _random_spot()
			walker.wants_work.connect(_keeper.find_work)
			_plots.add_child(walker)
			_walkers[zombie] = walker


func _random_spot() -> Vector2:
	return _paths.random_spot(_luck)


## Everyone who walks around on the farm.
func figures() -> Array[Node2D]:
	var all: Array[Node2D] = [_farmer]
	all.append_array(_walkers.values())
	if dog:
		all.append(dog)
	if cat:
		all.append(cat)
	return all


## Gates open for whoever comes through, and after a change to the farm everyone
## looks for the way again, one in every frame.
func _guide_figures() -> void:
	_paths.refresh()
	var everyone := figures()
	if not _in_the_way.is_empty():
		var figure: Variant = _in_the_way.pop_back()
		if is_instance_valid(figure):
			figure.make_way()
	for gate in _gates:
		gate.is_open = everyone.any(func(figure: Node2D) -> bool: return gate.has_in_it(figure.position))


func _find_gates() -> void:
	_gates.assign(structures.values().filter(func(structure: Structure) -> bool: return structure.id == Paths.GATE))


## Lets the next few plots grow. On a small farm that is all of them.
func _grow_plots(count: int) -> void:
	var all := plots.values()
	var now := Time.get_unix_time_from_system()
	for step in mini(count, all.size()):
		_next_plot = (_next_plot + 1) % all.size()
		all[_next_plot].grow(now)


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


## Changes what depends on the season. _announce_season() tells about it.
func _follow_season() -> void:
	var next := Seasons.now()
	# A new farm begins in some season, and older saves only know which one it was.
	if season_week < 0 and (season.is_empty() or season == next):
		season_week = Seasons.week()
	if next == season:
		return
	season = next
	_season_dial.queue_redraw()
	# Snow comes and goes.
	for structure: Structure in structures.values():
		structure.queue_redraw()
	if barn:
		barn.queue_redraw()
	_show_inventory()
	if _barn_panel.visible:
		_barn_panel.refresh(barn, inventory.gold, _kept_crops(), experience.level)
	_saver.save_soon()


## Shows the new season once in every week that begins, or when the player is back. It waits
## for the tour, for battles and for whatever else is open.
func _announce_season() -> bool:
	if season_week == Seasons.week() or not _is_welcomed or barn == null or _is_busy() or _photo_mode or _guide.is_touring():
		return false
	_follow_season()
	season_week = Seasons.week()
	_season_panel.announce(experience.level)
	Sound.play("level_up", 0.0)
	_saver.save_now()
	return true


func _follow_daylight() -> void:
	_light.color = Daylight.color()
	_ground.light = Daylight.land_color()
	_ground.season = Seasons.now()
	for forest in _forests:
		forest.season = Seasons.now()
	if not is_equal_approx(_ground.darkness, Daylight.darkness()):
		_ground.darkness = Daylight.darkness()
	for structure: Structure in structures.values():
		structure.glow(Daylight.darkness())
	if barn:
		barn.glow(Daylight.darkness())
	if Daylight.is_night() and experience.level >= 2:
		_guide.suggest(&"night")
	if plots.values().any(func(plot: Plot) -> bool: return plot.shines()):
		_guide.suggest(&"golden")
	if EndlessInvasion.is_open(records):
		_guide.suggest(&"endless")
	if experience.level >= Unlocks.level_of(Prestige.ID):
		_guide.suggest(Prestige.ID)
	if experience.level >= Unlocks.level_of(CropCare.ZOMB_GRO):
		_guide.suggest(CropCare.ZOMB_GRO)
	if experience.level >= Unlocks.level_of(Knacks.BOOTS):
		_guide.suggest(&"knacks")
	if shortcuts.missing() > 0 and experience.level >= Shortcuts.level_of(Shortcuts.BUNDLE):
		_guide.suggest(&"shortcuts")
	if experience.level >= Soil.level_of(Soil.RICH) and not plots.is_empty():
		_guide.suggest(&"soil")
	if experience.level >= Unlocks.level_of(Errands.ID) and not army.zombies.is_empty():
		_guide.suggest(Errands.ID)
	if Rival.is_open(&"brack", records):
		_guide.suggest(&"shields")
	if (dog or cat) and Rival.is_open(Rival.FIRST, records) and army.zombies.size() >= InvasionPicker.FEWEST:
		_guide.suggest(&"pet_fights")
	if not Costumes.drawn().is_empty() and experience.level >= 5:
		_guide.suggest(&"costumes")
	if experience.level >= Unlocks.level_of(ZombieTypes.FARMHAND):
		_guide.suggest(ZombieTypes.FARMHAND)
	if experience.level >= Unlocks.level_of(&"sprig"):
		_guide.suggest(&"planted")
	energy.refill()
	if is_node_ready():
		_follow_weather()
	get_tree().create_timer(LIGHT_CHECK_SECONDS).timeout.connect(func() -> void:
		_renew_crop_of_day()
		_follow_season()
		_follow_daylight())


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
	var is_many := plots.size() > GROW_AT_ONCE
	var has_dry := false
	for plot: Plot in plots.values():
		if plot.is_growing() and not plot.is_watered:
			plot.water(Weather.RAIN_BOOST, is_many)
			has_dry = true
	if has_dry:
		_saver.save_soon()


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
		elif structure is Greenhouse and not structure.is_empty() and not structure.is_ready():
			crops = maxi(crops, structure.seconds_left())
		elif structure is Kitchen and not structure.is_empty() and not structure.is_ready():
			dishes = structure.seconds_left() if dishes == 0 else mini(dishes, structure.seconds_left())
	var full := energy.seconds_until(energy.full) if energy.amount < energy.full and not army.zombies.is_empty() else 0
	var now := Time.get_time_dict_from_system()
	var errands := 0
	for zombie in army.zombies:
		if not zombie.errand.is_empty() and zombie.is_out():
			errands = zombie.seconds_out() if errands == 0 else mini(errands, zombie.seconds_out())
	return Reminders.plan(crops, zombies, dishes, full, now["hour"] * 3600 + now["minute"] * 60 + now["second"], errands)


func _show_level() -> void:
	_badge.show_count(records.count(Prestige.COUNT))
	_level.show_value(experience.title(), experience.progress())
	_apply_perks()


## Picks the crop that sells for more on a new day, and tells about it.
func _renew_crop_of_day() -> void:
	if crop_of_day.renew(experience.level):
		_saver.save_soon()
		if _guide.is_done and _invasion == null:
			_hint.text = "Crop of the day: %s! It sells for twice as much today." % CROPS[crop_of_day.crop]
			_guide.suggest(&"crop_of_day")
	if _has(&"order_board") and barn and orders.renew_daily(experience.level, plots.size(), barn.capacity()):
		_guide.suggest(&"order_of_day")
		_saver.save_soon()
	if Prices.special == crop_of_day.now():
		return
	Prices.special = crop_of_day.now()
	_seeds.refresh(inventory, experience.level)
	if _barn_panel.visible:
		_barn_panel.refresh(barn, inventory.gold, _kept_crops(), experience.level)


## The bonuses from the levels, see Perks.
func _apply_perks() -> void:
	army.level = experience.level
	Rewards.level = experience.level
	Zombie.training_limit = Zombie.MOST_TRAINING + int(Perks.total(Perks.CHEST, experience.level))
	Zombie.farm_strength = Perks.total(Perks.STRENGTH, experience.level) + Prestige.gift_bonus(Prestige.STRENGTH, records)
	if barn:
		barn.extra_room = roundi(Perks.total(Perks.ROOM, experience.level))
		barn.land_room = Land.room(farm_size)


func _show_energy() -> void:
	_energy.show_value("Energy %d" % energy.amount, float(energy.amount) / energy.full)
	_raid.refresh(army, energy, records)
	_store.refresh(boosters, inventory, energy, shortcuts, paid_items, pets, experience.level)


## Pays for a booster and starts it.
func _boost(id: StringName) -> void:
	var price := boosters.price(id, experience.level)
	if id == Boosters.ENERGY and energy.amount == energy.full or id != Boosters.ENERGY and not boosters.has_room(id):
		return
	if not (inventory.spend_brains(price) if Boosters.in_brains(id) else inventory.spend(price)):
		return
	Sound.play("gift")
	if id == Boosters.ENERGY:
		energy.amount = energy.full
		_menu.say("Your zombies feel fresh again!")
	else:
		boosters.start(id)
	boosters.count_buy(id)
	if id != Boosters.ENERGY:
		_menu.say("%s is on!" % Boosters.ALL[id]["title"])
	_show_inventory()
	_saver.save_soon()


## Pays for a one-tap button on the farm.
func _buy_shortcut(id: StringName) -> void:
	if not shortcuts.is_for_sale(id, experience.level) or not inventory.spend_brains(shortcuts.price(id)):
		return
	shortcuts.give(id)
	Sound.play("level_up")
	_throw_confetti()
	_guide.mark_seen(&"shortcuts")
	_menu.say("It's yours for good! Look at the bottom of your farm.")
	_show_inventory()
	_saver.save_soon()


## Boosters run out by the clock, so the farm asks again in every frame.
func _follow_boosters() -> void:
	_farmer.pace = _chores.rush() * (Boosters.HANDS_TIMES if boosters.is_on(Boosters.HANDS) else 1.0)
	var boost := Boosters.PRICE_TIMES if boosters.is_on(Boosters.PRICES) else 1.0
	if event.is_on(WeeklyEvents.MARKET):
		boost *= WeeklyEvents.BETTER_PRICES
	if boost == Prices.boost:
		return
	Prices.boost = boost
	if _barn_panel.visible:
		_barn_panel.refresh(barn, inventory.gold, _kept_crops(), experience.level)


## The XP the player gets instead of the usual `amount`.
func _boosted_xp(amount: int) -> int:
	return amount * (Boosters.XP_TIMES if boosters.is_on(Boosters.XP) else 1)


func _buy(id: StringName) -> void:
	if not inventory.buy(id, _shop.packs_of(id)):
		return
	Sound.play("coin")
	if id == CropCare.ZOMB_GRO:
		_menu.say("%d bags of Zomb-Gro! Tap a growing crop." % inventory.amount(id))
	elif CROPS.has(id):
		_menu.say("You have %d %s seeds!" % [inventory.amount(id), CROPS[id].to_lower()])
	else:
		_menu.say("Bought! Place it from Building.")
	_saver.save_soon()


func _sell(crop_id: StringName, amount: int) -> void:
	_earn_gold(barn.take(crop_id, amount) * Prices.of_crop(crop_id))
	_barn_panel.refresh(barn, inventory.gold, _kept_crops(), experience.level)
	_saver.save_soon()


func _sell_everything() -> void:
	var kept := _kept_crops()
	var worth := barn.worth(kept)
	for id: StringName in barn.crops:
		barn.crops[id] = mini(barn.crops[id], kept.get(id, 0))
	_earn_gold(worth)
	_barn_panel.refresh(barn, inventory.gold, kept, experience.level)
	_hint.text = "Sold for %d gold!" % worth
	_float("+%d" % worth, barn.position, true)
	_saver.save_soon()


## What the open orders ask for, once there is a board to fill them at.
func _kept_crops() -> Dictionary[StringName, int]:
	for structure: Structure in structures.values():
		if structure.id == &"order_board":
			return orders.wanted()
	return {}


## The player turned the phone. Nothing starts over: whatever is open stays open.
func _fit_screen() -> void:
	_view.fit_screen()
	_menu.fit_screen()
	_icons.fit_screen()
	_fit_hud()


## The bars at the top stay clear of the camera hole.
func _fit_hud() -> void:
	var is_wide := Shape.is_wide(self)
	var insets := Shape.insets(self)
	var right := insets.y
	var bar: Control = _gold.get_parent()
	bar.offset_left = TOP_EDGE.x + insets.x
	bar.offset_right = -TOP_EDGE.y - right
	bar.offset_top = 28.0 if is_wide else 64.0
	bar.offset_bottom = bar.offset_top + 84.0
	_brains.offset_left = -TOP_EDGE.y - right
	_brains.offset_right = -TOP_EDGE.y - right
	_brains.offset_top = bar.offset_top + 102.0
	_brains.offset_bottom = _brains.offset_top + 76.0
	_corner.position = Vector2(TOP_EDGE.y + insets.x, bar.offset_top + 98.0)
	var lift := ACTIONS_BOTTOM.y if is_wide else ACTIONS_BOTTOM.x
	_actions.offset_bottom = -lift
	_actions.offset_top = -lift - ActionBar.BUTTON_SIZE.y
	_hint.sit_above(SIDE_HINT_BOTTOM if is_wide else HINT_BOTTOM)
	_guide.top = SIDE_GUIDE_TOP if is_wide else GUIDE_TOP
	_guide.sit()


## Shows a few words rising from a spot on the farm.
func _float(text: String, at: Vector2, has_coin := false, line := 0) -> void:
	if is_in_bulk:
		return
	add_child(FloatingText.new(text, at - Vector2(0, FLOAT_HEIGHT), has_coin, line))


func _throw_confetti() -> void:
	if not is_in_bulk:
		_hud.add_child(Confetti.new())


## Coins fly to the counter from this spot on the screen, or from its middle.
func _earn_gold(amount: int, from := Vector2.INF) -> void:
	if amount <= 0:
		return
	_pay_gold(amount, from)
	records.add(&"gold_earned", amount)


## Gold that comes back to the player, which isn't earned.
func _pay_gold(amount: int, from := Vector2.INF) -> void:
	if not from.is_finite():
		from = get_viewport_rect().size / 2.0
	if not is_in_bulk:
		_hud.add_child(FlyingCoins.new(amount, from, _gold.get_global_rect().get_center()))
	Sound.play("coin")
	inventory.earn(amount)


func _upgrade_barn() -> void:
	if not barn.can_upgrade() or Unlocks.level_of_barn(barn.level + 1) > experience.level or not inventory.spend(Barn.LEVELS[barn.level + 1]["price"]):
		return
	barn.level += 1
	barn_level = barn.level
	_show_army()
	Sound.play("upgrade")
	_barn_panel.refresh(barn, inventory.gold, _kept_crops(), experience.level)
	_hint.text = "Your %s is ready!" % barn.title().to_lower()
	_saver.save_soon()


## Pays like the others, with brains on top.
func _fill_daily_order() -> void:
	if not orders.has_daily() or not Orders.can_fill(orders.daily, barn):
		return
	inventory.add_brains(Orders.DAILY_BRAINS)
	var order := orders.daily
	orders.finish_daily()
	_deliver(order)
	_throw_confetti()


func _fill_order(index: int) -> void:
	var order := orders.list[index]
	if not Orders.can_fill(order, barn):
		return
	orders.finish(index, experience.level)
	_deliver(order)


func _deliver(order: Dictionary) -> void:
	for id: StringName in order["wants"]:
		barn.take(id, order["wants"][id])
	var pay: int = order["gold"]
	if event.is_on(WeeklyEvents.PARCELS):
		pay = ceili(pay * WeeklyEvents.MORE_GOLD)
	_earn_gold(pay)
	records.add(&"orders_filled")
	var xp := _boosted_xp(order["xp"])
	_hint.text = "%s says thanks! +%d gold, +%d XP" % [order["from"], pay, xp]
	_order_panel.refresh(barn)
	_gain_xp(xp)
	_saver.save_soon()


## Returns true if the player reached a new level.
## What XP is good for after the last level.
func _add_legend_stars(count: int) -> void:
	records.add(&"legend_stars", count)
	experience.stars = records.count(&"legend_stars")
	inventory.add_brains(count * LEGEND_BRAINS)
	experience.changed.emit()
	Sound.play("level_up")
	_throw_confetti()
	if not is_in_bulk and not _is_busy():
		_ask_panel.tell("Legend star!", preload("res://assets/sprites/ui/xp_star.png"),
			"You have %d by now. This one brings %d brains, and the next one is waiting." % [experience.stars, count * LEGEND_BRAINS])


func _gain_xp(amount: int) -> bool:
	var before := experience.level
	var has_grown := experience.earn(amount)
	var stars := experience.take_stars()
	if stars > 0:
		_add_legend_stars(stars)
	if not has_grown:
		return false
	# Brains for every second level. It also updates what is unlocked.
	var brains := 0
	for level in range(before + 1, experience.level + 1):
		brains += Experience.brains(level)
		inventory.earn(Perks.gold(level))
	inventory.add_brains(brains)
	_celebrate_level.call_deferred()
	return true


func _use_code(code: String) -> void:
	var reward := PromoCodes.reward(code)
	if reward.is_empty():
		_settings_panel.answer_code("That code doesn't work. Check the spelling.")
		return
	if code in promo_codes.used:
		_settings_panel.answer_code("You already used that code.")
		return
	if reward.has("look") and pets.owns(reward["look"]):
		_settings_panel.answer_code("You already have this one.")
		return
	promo_codes.used.append(code)
	inventory.earn(int(reward.get("gold", 0)))
	inventory.add_brains(int(reward.get("brains", 0)))
	if reward.has("unlimited_gold"):
		inventory.make_gold_unlimited()
	Sound.play("coin")
	_settings_panel.answer_code("It worked! Enjoy.")
	if reward.has("look"):
		pets.give(reward["look"])
		var about := Pets.LOOKS[reward["look"]]
		if inventory.amount(about["kind"]) > 0:
			_settings_panel.answer_code("%s is yours! Look in the Closet, under Pets." % about["title"])
		else:
			_settings_panel.answer_code("%s is yours! Get a house for a pet in the shop first, then look in the Closet." % about["title"])
	if reward.has("max_level") and experience.level < Experience.MAX_LEVEL:
		# Everything from so many levels wouldn't fit on the screen.
		_celebrated_level = Experience.MAX_LEVEL - 1
		_gain_xp(experience.missing())
		_settings_panel.dismiss()
	_saver.save_soon()


## Shows what is new, once the player's finger is off the farm.
func _celebrate_level() -> void:
	if _is_pressing or _invasion or _celebrated_level == experience.level:
		return
	var unlocked: Array[StringName] = []
	for level in range(_celebrated_level + 1, experience.level + 1):
		unlocked.append_array(Unlocks.at_level(level))
	_celebrated_level = experience.level
	Sound.play("level_up", 0.0)
	_order_panel.hide()
	_level_panel.open(experience.level, unlocked)
	# An upgrade is only news to those who have the building.
	_guide.tell_unlocked(unlocked.filter(func(id: StringName) -> bool: return not Upgrades.is_one(id) or _has(News.leads_to(id))))
	for id in unlocked:
		if News.is_building(id):
			_new_in_shop = id
			break
	_throw_confetti()


func _dress(id: StringName) -> void:
	if not outfit.owns(id):
		if Outfit.CLOTHES.get(id, {}).has("crop"):
			return
		var about: Dictionary = Costumes.ALL[id] if Costumes.ALL.has(id) else Outfit.CLOTHES[id]
		# The Buy button stays grey without enough of it.
		if about.has("gold") and not inventory.spend(about["gold"]) or about.has("brains") and not inventory.spend_brains(about["brains"]):
			return
		outfit.add(id)
		Sound.play("coin")
	_menu.say("Looking good!")
	outfit.wear(id)
	_saver.save_soon()


## The first time a crop is planted, the farmer wins its hat.
func _win_hat(crop_id: StringName, at: Vector2) -> void:
	var hat := Outfit.crop_hat(crop_id)
	if outfit.owns(hat):
		return
	outfit.add(hat)
	_show_outfit()
	_hint.text += "\nYou won the %s! It's in your Closet." % Outfit.CLOTHES[hat]["title"].to_lower()
	_float("New hat!", at)
	_guide.suggest(&"crop_hats")


## Puts the next hat from the Closet on a zombie, and after the last one none.
func _change_hat(zombie: Zombie) -> void:
	var hats: Array[StringName] = [&""]
	hats.append_array(outfit.hats())
	if hats.size() == 1:
		_zombie_panel.say_about_hats("Buy a hat in the Closet first")
		return
	zombie.hat = hats[(hats.find(zombie.hat) + 1) % hats.size()]
	Sound.play("plant")
	_keeper.refresh_panel()
	_saver.save_soon()


func _show_outfit() -> void:
	_closet.refresh(outfit, inventory, pets)
	_farmer.wear(outfit)
	_settings_panel.show_farmer(outfit.person_shown())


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
	_saver.save_soon()


## Marks the Goals icon, and says so once when a goal is reached.
func _show_goals() -> void:
	var reached := goals.reached()
	_icons.show_reached_goals(reached.size() + challenges.waiting() + event.waiting())
	for id in reached:
		if id not in _told_goals and _invasion == null:
			_hint.text = "Goal reached! Collect it from Goals, in the menu.\n%s" % goals.title(id)
	_told_goals = reached
	if challenges.waiting() > _told_challenges and _invasion == null:
		_hint.text = "Challenge done! Collect it from Goals, in the menu."
	_told_challenges = challenges.waiting()
	if event.waiting() > _told_steps and _invasion == null:
		_hint.text = "Event reward! Collect it from Goals, in the menu."
	_told_steps = event.waiting()


func _open_goals() -> void:
	_challenge_keeper.renew()
	_event_keeper.renew()
	_goals_panel.open(goals, challenges, event, not event.id.is_empty() and _event_keeper.has_prize(), records, experience.level)


## The pages beside the goals have a tip of their own, for the first time.
func _explain_goals_page(shown: StringName) -> void:
	if shown == GoalsPanel.GOALS:
		return
	var id: StringName = {GoalsPanel.TODAY: &"challenges", GoalsPanel.EVENT: &"event"}.get(shown, &"mastery")
	_goals_panel.set_tip(_guide.first_time(id))
	_guide.mark_seen(id)


## Everything that waits on any of the Goals pages, also several rounds of one goal.
func _collect_all() -> void:
	var gold := inventory.gold
	var brains := inventory.brains
	is_in_bulk = true
	Sound.is_muted = true
	for index in challenges.tasks.size():
		_challenge_keeper.collect(index)
	_challenge_keeper.collect_bonus()
	while event.waiting() > 0:
		_event_keeper.collect()
	while not goals.reached().is_empty():
		for id in goals.reached():
			_collect_goal(id)
	Sound.is_muted = false
	is_in_bulk = false
	Sound.play("gift")
	_catch_up()
	_goals_panel.refresh()
	_goals_panel.say_collected(inventory.gold - gold, inventory.brains - brains)
	_throw_confetti()


func _collect_goal(id: StringName) -> void:
	var paid := goals.collect(id)
	if paid.is_empty():
		return
	Sound.play("gift")
	if paid[2] > 0:
		inventory.add_brains(paid[2])
	_earn_gold(paid[1])
	_throw_confetti()
	_saver.save_soon()
	_goals_panel.refresh()


## A new trophy goes to the Building menu too, to be placed from there.
func _win_trophies() -> void:
	var new := trophies.win(self)
	for id in new:
		inventory.add(Trophies.ALL[id]["metal"])
	_new_trophies.append_array(new)


func _is_busy() -> bool:
	return _is_looking_around or _is_pressing or _invasion != null or mode != Mode.WORK or not _menu.current.is_empty() \
		or _icons.is_open or _celebrated_level != experience.level


## A neighbor is at the gate. The player can let the zombies fight, or leave it.
func _announce_raid() -> void:
	if not raids.is_due(experience.level, records) or _is_busy() or _keeper.defenders().size() < InvasionPicker.FEWEST:
		return
	raids.plan_next()
	_saver.save_soon()
	var from := raids.pick_neighbor(records)
	var text := "%s wants the gold back and sent %d guards! Your zombies can chase them off. It costs no energy, and you can lose nothing." % [
		Rival.ALL[from]["short"], Raid.raiders(from, records.wins_at(from), _keeper._has_fence())]
	if _keeper._has_fence():
		text += "\nYour sentry fence kept some of them out."
	_ask_panel.ask("A raid on your farm!", preload("res://assets/sprites/ui/raid.png"), text, "Defend the farm", _keeper.defend.bind(from))
	_ask_panel.enlarge_picture()
	Sound.play("bark")


## Tells about new trophies when nothing else is going on.
func _celebrate_trophies() -> void:
	if _new_trophies.is_empty() or _is_busy():
		return
	var id := _new_trophies[-1]
	if _new_trophies.size() == 1:
		_ask_panel.ask("You won a trophy!", Trophies.picture(id), "%s\n%s" % [Trophies.ALL[id]["title"], Trophies.ALL[id]["text"]],
			"Put it on the farm", _place_trophy.bind(Trophies.ALL[id]["metal"]))
	else:
		_ask_panel.ask("You won %d trophies!" % _new_trophies.size(), Trophies.picture(id), "They stand on the shelf in the menu, under Trophies.",
			"See them", _trophies_panel.open.bind(self))
	_new_trophies.clear()
	Sound.play("win")
	_throw_confetti()
	_saver.save_soon()


## Hands over the statue of a zombie once the player has found all its changes.
func _unveil_statue() -> void:
	var type := army.next_honor()
	if type.is_empty() or _is_busy() or _ask_panel.visible or _walkers.values().any(func(walker: FarmZombie) -> bool: return walker.is_rising):
		return
	army.honored.append(type)
	var statue := StringName(Army.STATUE % type)
	inventory.add(statue)
	inventory.add_brains(Army.STATUE_BRAINS)
	_ask_panel.ask("Collection complete!", Structure.texture(statue), "Congratulations! You found all %d kinds of %s. You won %d brains!\nIts marble statue now waits under Building, in Decor. Place it for free!" % [
		ZombieTypes.MUTATIONS.size(), ZombieTypes.title(type), Army.STATUE_BRAINS], "Place it now", _builder.start_placing.bind(statue))
	_ask_panel.enlarge_picture()
	Sound.play("win")
	_throw_confetti()
	_show_inventory()
	_saver.save_soon()


## Once, when the first steps are done and nothing else is going on. After that it waits in Settings.
func _offer_sign_in() -> void:
	if GameSettings.offered_sign_in() or not PlayGames.is_available() or not PlayGames.is_known or PlayGames.is_busy or PlayGames.is_signed_in:
		return
	if not _is_welcomed or _is_busy() or _ask_panel.visible or _guide.visible or not _guide.is_done:
		return
	GameSettings.set_offered_sign_in()
	_ask_panel.ask("Google Play Games", null, "Do you want to play with your Google Play Games profile? You can also sign in later, in Settings.", "Sign in", PlayGames.sign_in)


func _place_trophy(metal: StringName) -> void:
	if inventory.amount(metal) > 0:
		_builder.start_placing(metal)
	else:
		_hint.text = "This trophy stands on your farm already."


## What prestige brings at this level and later, and the way to it once it is open.
func _tell_about_prestige() -> void:
	var moons := Prestige.moons(records)
	var lines: Array[String] = []
	if not FarmRules.now.is_empty():
		lines.append("Rule on this farm: %s." % FarmRules.ALL[FarmRules.now]["text"])
	if moons > 0:
		lines.append("Harvest moons so far: %d" % records.count(Prestige.MOONS))
		lines.append("They give you %s." % Prestige.text(moons))
	var better := Prestige.better_from(experience.level)
	if Prestige.reward(experience.level).is_empty():
		lines.append("You can prestige again at level %d. You are at level %d." % [better, experience.level])
		_ask_panel.tell("Prestige", Prestige.PICTURE, "\n".join(lines))
		return
	lines.append("Prestige now for %s." % Prestige.reward_text(experience.level))
	var later := mini(Prestige.MOST_MOONS, moons + Prestige.reward(experience.level)["moons"])
	if later > moons:
		lines.append("With them you have %s, for good." % Prestige.text(later))
	if better > 0:
		lines.append("From level %d on, you get %s." % [better, Prestige.reward_text(better)])
	lines.append("You begin again at level 1, with an empty farm. You keep your brains, clothes, pets, trophies, prizes, zombie collection and records, and your best zombie comes along.")
	_ask_panel.ask("Prestige", Prestige.PICTURE, "\n".join(lines), "Prestige", func() -> void:
			# The first question is still closing.
			await get_tree().create_timer(0.2).timeout
			if Prestige.gifts_left(records).is_empty():
				_confirm_prestige([])
			else:
				_rule_panel.popup())


## Welcomes the player to the new farm, with the title and the monument.
func _celebrate_prestige() -> void:
	if not has_prestiged or _is_busy() or _ask_panel.visible:
		return
	has_prestiged = false
	var count := records.count(Prestige.COUNT)
	_ask_panel.tell("Prestige %d!" % count, Structure.texture(Structure.MONUMENT, Prestige.monument_look),
		"Your title is %s.\nYour moon monument waits under Building, in Decor. Place it for free! It gains a piece every time you prestige." % Prestige.title(count))
	_ask_panel.enlarge_picture()
	Sound.play("win")
	_throw_confetti()


func _choose_gifts(rule: StringName) -> void:
	_next_rule = rule
	_rule_panel.dismiss()
	await get_tree().create_timer(0.2).timeout
	_moon_panel.open(records, Prestige.gifts_for(experience.level, rule))


## `gifts` are what the player wants from the moon, or none if there is nothing left to choose.
func _confirm_prestige(gifts: Array[StringName]) -> void:
	_moon_panel.dismiss()
	await get_tree().create_timer(0.2).timeout
	_ask_panel.ask("Are you sure?", Prestige.PICTURE, "Your land, gold, crops, the other zombies and everything you bought with gold stay behind. This can't be undone.",
		"Yes, prestige", _begin_again.bind(gifts), true, HudStyle.STOP)


func _begin_again(gifts: Array[StringName]) -> void:
	var data := Prestige.save_of(self, gifts, _next_rule)
	_is_erased = true
	SaveFile.write(data)
	get_tree().reload_current_scene()


## The save is gone already. Leaving must not write it again.
func _start_over() -> void:
	_is_erased = true
	get_tree().reload_current_scene()


func _apply_tutorials() -> void:
	_sky.visible = not GameSettings.saves_battery()
	if GameSettings.take_catch_up():
		# On a farm that is just beginning, the first steps simply go on.
		if crops_planted > 0:
			_guide.is_done = _guide.is_done or records.count(&"invasions_won") > 0
			# Tips for what is there already come up now, to be skipped with the rest.
			_follow_daylight()
			_saver.look_for_news()
			_guide.catch_up(experience.level, Unlocks.level_of)
			_lessons.walks.catch_up()
			_hint.text = "Tutorials are on. To look up what you missed, open How to play in Settings."
		_saver.save_soon()


func _add_guide() -> void:
	_guide.next_step = _lessons.next_step
	_guide.tip_spot = _lessons.tip_spot
	_guide.skipped.connect(_lessons.walks.skip)
	_guide.tip_seen.connect(func() -> void: _is_tip_new = true)
	_guide.turned_off.connect(func() -> void:
		_hint.text = "Settings can turn the tutorials on again.")
	_hud.add_child(_guide)
	# Under the dialogs.
	_hud.move_child(_guide, _menu.get_index() + 1)
	_guide.top = GUIDE_TOP
	_guide.sit()
	_guide.pointer.keep_clear = _busy_places
	_hud.add_child(_guide.pointer)
	_hud.move_child(_guide.pointer, _guide.get_index() + 1)
	for dialog: Dialog in _dialog_tips:
		dialog.closed.connect(func() -> void: _guide.mark_seen(_dialog_tips[dialog]))


## What the hand of the tutorial stays off.
func _busy_places() -> Array[Rect2]:
	var places: Array[Rect2] = [_guide.get_global_rect()]
	for part: Control in [_level, _energy, _gold, _brains, _season_dial, _pencil, _icons.store]:
		places.append(part.get_global_rect())
	if not _menu.current.is_empty():
		places.append_array(_menu.head_rects())
	return places


## Keeps the tutorial up to date with what is on the screen.
func _process(delta: float) -> void:
	var is_covered := _hud.get_children().any(func(child: Node) -> bool: return child is Dialog and child.visible)
	_guide.watch(&"menu" if _icons.is_open else _menu.current, is_covered or _invasion != null)
	if _is_tip_new:
		_is_tip_new = false
		_saver.save_soon()
	# One instruction at a time.
	_hint.waits = _guide.is_leading() or is_covered or _icons.is_open or not _menu.current.is_empty()
	_hint.stays = mode != Mode.WORK
	if not is_covered and not _announce_season():
		_announce_raid()
		if _is_welcomed and not _is_busy() and not _ask_panel.visible:
			_keeper.greet_errands()
		_celebrate_prestige()
		_celebrate_trophies()
		_unveil_statue()
		_offer_sign_in()
	_follow_boosters()
	_deaf_for -= delta
	if holds_seed and (mode != Mode.WORK or _invasion):
		hold_seed(false)
	_chores.follow(delta)
	_rounds.follow(delta)
	_count_waiting(delta)
	_farmer.may_stroll = strolls and mode == Mode.WORK and not _chores.is_busy() and not _photo_mode
	_guide_figures()
	_grow_plots(maxi(GROW_AT_ONCE, ceili(plots.size() / float(GROW_ROUND))))
	_show_ripe_crops(delta)
	_care.follow()


func _count_waiting(delta: float) -> void:
	_look_around_in -= delta
	if _look_around_in > 0.0 or not _is_welcomed:
		return
	_look_around_in = WAITING_SECONDS
	var count := _waiting.lines().size() if mode == Mode.WORK and _guide.is_done else 0
	_waiting_button.text = str(count)
	_waiting_button.visible = count > 0
	if count > 2:
		_guide.suggest(&"waiting")


## Whoever stands in front of a ripe crop, or of the time a crop still needs,
## turns see-through.
func _show_ripe_crops(delta: float) -> void:
	var everyone := figures()
	_look_in_front_in -= delta
	if _look_in_front_in <= 0.0:
		_look_in_front_in = SEE_THROUGH_CHECK
		_in_front = everyone.filter(_hides_crop)
	for figure in everyone:
		figure.modulate.a = move_toward(figure.modulate.a, SEE_THROUGH if figure in _in_front else 1.0, delta * 4.0)


## Only the plots right around someone can be behind them.
func _hides_crop(figure: Node2D) -> bool:
	var middle := FarmMap.to_cell(figure.position - Vector2(0, IN_FRONT.y / 2.0))
	for col in range(-1, 2):
		for row in range(-1, 2):
			var plot: Plot = plots.get(middle + Vector2i(col, row))
			if plot == null or plot.state != Plot.State.READY and not plot.is_peeking():
				continue
			var away := figure.position - plot.position
			if away.y > 0.0 and away.y < IN_FRONT.y and absf(away.x) < IN_FRONT.x:
				return true
	return false


## The house is on the farm. If the animal was there before, it only gets its house.
func _move_in(kind: StringName) -> void:
	if inventory.amount(kind) > 0:
		return
	inventory.add(kind)
	var house := pets_home(kind)
	if kind == Pets.DOG:
		_bring_dog()
		_hint.text = "A dog moved in! Look where it barks, and tap there to dig."
	else:
		_bring_cat()
		_hint.text = "A cat moved in! It comes along to your next invasion."
	pets.join(kind)
	if Pets.KINDS.any(func(other: StringName) -> bool: return inventory.amount(other) > 0 and other not in pets.going):
		_hint.text = "The dog fights in your invasions now, and your cat stays home." if kind == Pets.DOG else "The cat fights in your invasions now, and your dog stays home."
	_guide.suggest(&"pet_training")
	var pet: FarmPet = dog if kind == Pets.DOG else cat
	if pet and house.is_finite():
		pet.position = house
	_saver.save_soon()


## The houses of the pets look as their training says, and the monument as the prestiges do.
func dress_houses() -> void:
	for structure: Structure in structures.values():
		if Pets.HOUSES.has(structure.id):
			structure.level = pets.house_look(Pets.HOUSES[structure.id])
		elif structure.id == Structure.MONUMENT:
			structure.level = Prestige.monument_look


## In front of the door of the animal's house, or Vector2.INF without one.
func pets_home(kind: StringName) -> Vector2:
	var id := Pets.house_of(kind)
	for structure: Structure in structures.values():
		if structure.id == id:
			return _paths.free_near(structure.position + FarmMap.TILE * Vector2(0.5 if structure.flipped else -0.5, 0.5))
	return Vector2.INF


func _bring_dog() -> void:
	dog = Dog.new(_paths, _find_buried_cell)
	dog.position = _random_spot()
	dog.find_home = pets_home.bind(Pets.DOG)
	_plots.add_child(dog)
	dog.wear(pets.looks[Pets.DOG])
	Sound.play("bark")


func _bring_cat() -> void:
	if not Pets.is_ready(Pets.CAT):
		return
	cat = FarmPet.new(Pets.CAT, _paths)
	cat.position = _random_spot()
	cat.find_home = pets_home.bind(Pets.CAT)
	_plots.add_child(cat)
	cat.wear(pets.looks[Pets.CAT])
	Sound.play("meow")


func _show_pets() -> void:
	for pet: FarmPet in [dog, cat]:
		if pet:
			pet.wear(pets.looks[pet.kind])
	_raid.show_pets(pets, inventory)
	_closet.refresh(outfit, inventory, pets)
	if _pets_panel.visible:
		_pets_panel.refresh(pets, inventory, experience.level)


func _open_pets() -> void:
	_pets_panel.open(pets, inventory, experience.level)
	_guide.mark_seen(&"pet_fights")


## The pet under the finger, if any.
func _is_on_pet(screen_point: Vector2) -> bool:
	var point := get_canvas_transform().affine_inverse() * screen_point
	return [dog, cat].any(func(pet: FarmPet) -> bool: return pet != null and pet.covers(point))


func _train_pet(kind: StringName) -> void:
	var price := pets.training_price(kind)
	if price == 0 or inventory.amount(kind) == 0 or not inventory.spend(price):
		return
	var look := pets.house_look(kind)
	pets.train(kind)
	_guide.mark_seen(&"pet_training")
	Sound.play("level_up")
	if pets.house_look(kind) > look:
		for structure: Structure in structures.values():
			if structure.id == Pets.house_of(kind):
				structure.wobble()
				_hint.text = "Well trained! Its house looks better now."
				_throw_confetti()


## Puts on a look the player owns, or buys it first.
func _choose_look(look: StringName) -> void:
	var about := Pets.LOOKS[look]
	if inventory.amount(about["kind"]) == 0:
		return
	if not pets.owns(look):
		if about.has("gold") and not inventory.spend(about["gold"]) or about.has("brains") and not inventory.spend_brains(about["brains"]):
			return
		Sound.play("coin")
	_menu.say("Looking good!")
	pets.wear(look)


func _show_collar() -> void:
	_open_store(StorePicker.SHORTCUTS, Pets.COLLAR)


## Opens the Store on one of its tabs, such as with a tap on the gold, brains or energy at the top.
func _open_store(tab: String, id: StringName = &"") -> void:
	if _menu.current != &"store":
		_toggle_menu(&"store")
	_store.show_on(tab, id)


func _buy_collar() -> void:
	if pets.has_collar or not inventory.spend_brains(Pets.COLLAR_BRAINS):
		return
	pets.give_collar()
	for kind in Pets.KINDS:
		if inventory.amount(kind) > 0:
			pets.join(kind)
	Sound.play("level_up")
	_throw_confetti()
	_menu.say("It's yours for good! Your dog and your cat both come along now.")
	_show_inventory()


## Open grass, so the find is never under a plot or a building.
func _find_buried_cell() -> Vector2i:
	var cells: Array[Vector2i] = []
	for col in farm_size:
		for row in farm_size:
			if _builder.is_free(Rect2i(col, row, 1, 1)):
				cells.append(Vector2i(col, row))
	return Ground.NO_CELL if cells.is_empty() else cells.pick_random()


func _dig_up_find(cell: Vector2i) -> void:
	dog.leave_spot(true)
	_send_farmer(cell, &"dig")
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
		_earn_gold(coins, _view.screen_spot(FarmMap.to_world(cell)))
		_hint.text = "The dog found %d gold!" % coins
	_saver.save_soon()


func _show_farm() -> void:
	_ground.farm_size = farm_size
	for forest in _forests:
		forest.surround(farm_size, _ground.land_around(farm_size))


## Nobody sees it behind an invasion.
func show_forest(is_seen: bool) -> void:
	for forest in _forests:
		forest.visible = is_seen


## Touches arrive here as mouse events (Godot emulates them by default).
func _unhandled_input(event: InputEvent) -> void:
	if _invasion:
		return
	if event is InputEventScreenTouch:
		_touch(event)
		return
	if event is InputEventScreenDrag:
		_view.pinch(event)
		return
	if event is InputEventMouseMotion and _is_pressing:
		if _fingers.size() < 2:
			_drag(event)
		return
	var click := event as InputEventMouseButton
	if click == null:
		return
	if click.pressed and click.button_index == MOUSE_BUTTON_WHEEL_UP:
		_view.zoom_at(click.position, WHEEL_ZOOM)
	elif click.pressed and click.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		_view.zoom_at(click.position, 1.0 / WHEEL_ZOOM)
	if click.button_index != MOUSE_BUTTON_LEFT:
		return
	if click.pressed and _deaf_for > 0.0:
		return
	if click.pressed:
		_is_pressing = true
		_is_dragging = false
		_press_position = click.position
		var cell := _target_at(click.position)
		_press_cell = cell
		_grab = Ground.NO_CELL
		if mode in [Mode.PLACE, Mode.EDIT] and _marker.cells.has_point(cell):
			_grab = cell - _marker.cells.position
		_is_swiping = false
		var is_working := mode == Mode.WORK and _menu.current.is_empty() and not _icons.is_open
		_ground.highlighted = cell if is_working and _builder.cells_at(cell).has_area() else Ground.NO_CELL
		if is_working and plots.has(cell):
			_pressed_plot = plots[cell]
			_pressed_plot.pressed = true
			# Without a seed in the hand, a finger on plowed soil moves the view.
			var job := _next_job(plots[cell])
			if job != Chores.BUSY and (job != Plot.State.PLOWED or holds_seed):
				_is_swiping = true
				_swipe_state = job as Plot.State
	elif _is_pressing:
		_is_pressing = false
		_release_highlight()
		_celebrate_level()
		if _is_dragging:
			return
		if _icons.is_open:
			_icons.set_open(false)
		elif not _menu.current.is_empty():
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
		if mode == Mode.EDIT and _moving == null:
			pressed_cell = _target_at(_press_position)
			if _builder.cells_at(pressed_cell).has_area():
				_builder.pick_up(pressed_cell)
				_grab = _cell_at(_press_position) - _marker.cells.position
	if _is_swiping:
		_swipe(motion.position - motion.relative, motion.position)
		return
	if _grab != Ground.NO_CELL:
		_builder.drag_to(_cell_at(motion.position) - _grab)
		return
	_camera.position -= motion.relative / _camera.zoom
	_view.keep_in_view()


## Lines up the swipe's job on every plot between two points on the screen. Plots
## in another state are left alone, so one swipe never plows and plants at once.
func _swipe(from: Vector2, to: Vector2) -> void:
	var steps := maxi(1, ceili(from.distance_to(to) / SWIPE_STEP))
	for step in steps + 1:
		var point := from.lerp(to, float(step) / steps)
		var cell := _target_at(point) if _swipe_state == Plot.State.READY else _cell_at(point)
		if not plots.has(cell) or _next_job(plots[cell]) != _swipe_state:
			continue
		if not _line_up(cell):
			_is_swiping = false
			# Nothing left to do, but the view shouldn't jump either.
			_is_pressing = false
			return


func _release_highlight() -> void:
	_ground.highlighted = Ground.NO_CELL
	if is_instance_valid(_pressed_plot):
		_pressed_plot.pressed = false
	_pressed_plot = null


func _cell_at(screen_point: Vector2) -> Vector2i:
	return FarmMap.to_cell(get_canvas_transform().affine_inverse() * screen_point)


## The cell the player means: the crop under the finger, even where it stands
## in front of another cell, or else the cell itself.
func _target_at(screen_point: Vector2) -> Vector2i:
	var cell := _cell_at(screen_point)
	if mode == Mode.EDIT and _moving == null and not _builder.cells_at(cell).has_area():
		return _builder.picture_at(get_canvas_transform().affine_inverse() * screen_point, cell)
	if mode != Mode.WORK:
		return cell
	if plots.has(cell) and plots[cell].state == Plot.State.READY:
		return cell
	# Graves, order boards and kitchens have something to tap for themselves.
	if structures.has(cell) and structures[cell].id in Structure.TAPPABLE:
		return cell
	var point := get_canvas_transform().affine_inverse() * screen_point
	var best := Ground.NO_CELL
	# A crop reaches over the cells behind it, never further than this.
	for step in TALLEST_CROP * TALLEST_CROP:
		@warning_ignore("integer_division")
		var near := cell + Vector2i(step % TALLEST_CROP, step / TALLEST_CROP) - Vector2i.ONE
		if not plots.has(near):
			continue
		var plot := plots[near]
		# Only a ripe crop counts before what stands right under the finger.
		if _builder.cells_at(cell).has_area() and plot.state != Plot.State.READY:
			continue
		if plot.is_crop_at(point - plot.position) and (best == Ground.NO_CELL
				or plot.position.y > plots[best].position.y):
			best = near
	return cell if best == Ground.NO_CELL else best


func _is_on_farm(cell: Vector2i) -> bool:
	return Rect2i(0, 0, farm_size, farm_size).has_point(cell)


func _tap(cell: Vector2i) -> void:
	match mode:
		Mode.PLACE when placing == BuildPicker.PLOT and _is_on_farm(cell):
			_builder.tap_plot(cell)
		Mode.PLACE:
			if _marker.cells.has_point(cell):
				_confirm()
			elif _is_on_farm(cell):
				_builder.move_preview(cell)
			else:
				_builder.tell_about_land()
		Mode.EDIT:
			_builder.tap_editing(cell)
		Mode.DIG:
			_builder.choose_digging(cell)
		Mode.WORK when plots.has(cell):
			if plots[cell].is_lined_up:
				_hint.text = "The farmer is on the way to this plot."
			elif plots[cell].state == Plot.State.PLOWED and not holds_seed:
				_ask_for_seed(cell)
			else:
				_line_up(cell)
		Mode.WORK when barn_cells.has_point(cell):
			_barn_panel.open(barn, inventory.gold, _kept_crops(), experience.level)
		Mode.WORK when structures.has(cell):
			_visit(structures[cell])
		Mode.WORK when dog and dog.spot == cell:
			_dig_up_find(cell)
		Mode.WORK when _is_on_pet(_press_position):
			_open_pets()
		Mode.WORK when _is_on_farm(cell):
			# Nothing stands here. Plots come from the Building menu, not from a tap.
			if _guide.is_done:
				_guide.suggest(&"plots")


## A tap on something the player built.
func _visit(structure: Structure) -> void:
	if structure.id == &"order_board":
		_order_panel.open(orders, barn)
		return
	if structure.id == BuildPicker.SHOP:
		structure.wobble()
		_toggle_menu(&"shop")
		# The first look into the shop after a new level starts at what is new.
		if not _new_in_shop.is_empty() and _menu.current == &"shop":
			_shop.show_item(_new_in_shop)
			_new_in_shop = &""
		return
	if Pets.HOUSES.has(structure.id):
		structure.wobble()
		_open_pets()
		return
	if structure is Grave:
		_keeper.visit_grave(structure)
		return
	if structure is Kitchen:
		_visit_kitchen(structure)
		return
	if structure is Greenhouse:
		_visit_greenhouse(structure)
		return
	if structure is SentryFence:
		_visit_sentry(structure)
		return
	_hint.text = "%s. %s" % [Structure.title(structure.id), structure.job()]
	_offer_upgrade(structure)


## Asks whether to upgrade a building, if there is something to offer.
func _offer_upgrade(structure: Structure) -> void:
	if not is_instance_valid(structure) or not Upgrades.is_offered(structure, experience.level):
		return
	var next := structure.level + 1
	_ask_panel.ask(Upgrades.title(Upgrades.id_of(structure.id, next)), Structure.texture(structure.id, next),
		"Now: %s\n\nThen: %s" % [Upgrades.text(structure.id, structure.level), Upgrades.text(structure.id, next)],
		"Upgrade for %s gold" % HudStyle.number(Upgrades.price(structure.id, next)),
		_upgrade.bind(structure), Upgrades.can_buy(structure, experience.level, inventory))


func _upgrade(structure: Structure) -> void:
	if not is_instance_valid(structure) or not Upgrades.can_buy(structure, experience.level, inventory) \
			or not inventory.spend(Upgrades.price(structure.id, structure.level + 1)):
		return
	structure.level += 1
	if structure is SentryFence:
		structure.hurry()
	structure.wobble()
	Sound.play("upgrade")
	_guide.mark_seen(&"upgrades")
	_send_farmer(structure.cells.position, &"celebrate")
	_hint.text = "Upgraded! %s" % structure.job()
	_saver.save_soon()


## Picks up what the last visitor dropped, or tells when the next one may come.
func _visit_sentry(sentry: SentryFence) -> void:
	sentry.wobble()
	if not sentry.is_ready():
		_hint.text = "All quiet. The next nosy neighbor may turn up in %s." % PlotSign.brief_time(sentry.seconds_left())
		_offer_upgrade(sentry)
		return
	sentry.collect()
	for other: Structure in structures.values():
		if other is SentryFence and other != sentry:
			other.wait_again()
	records.add(&"neighbors_scared")
	var gold := Rewards.crops_worth(SentryFence.CROPS[sentry.level])
	var who: StringName = Rival.ALL.keys().pick_random()
	_hint.text = "%s ran from your sentry fence and dropped %d gold!" % [Rival.ALL[who]["short"], gold]
	if records.count(&"neighbors_scared") % SentryFence.BRAIN_EVERY == 0:
		inventory.add_brains(1)
		_hint.text = "%s ran from your sentry fence and dropped %d gold and a brain!" % [Rival.ALL[who]["short"], gold]
	_earn_gold(gold, _view.screen_spot(sentry.position))
	Sound.buzz()
	_float("+%d" % gold, sentry.position, true)
	_saver.save_soon()


func _visit_kitchen(kitchen: Kitchen) -> void:
	if kitchen.is_empty():
		_open_kitchen = kitchen
		_kitchen_panel.open(barn, experience.level, Kitchen.PORTIONS[kitchen.level], Upgrades.is_offered(kitchen, experience.level))
	elif kitchen.is_ready():
		_serve(kitchen)
	else:
		_ask_to_finish(kitchen)


func _visit_greenhouse(greenhouse: Greenhouse) -> void:
	if greenhouse.is_empty():
		_open_greenhouse = greenhouse
		_greenhouse_panel.open(inventory, greenhouse, Upgrades.is_offered(greenhouse, experience.level))
	elif greenhouse.is_ready():
		_empty_greenhouse(greenhouse)
	else:
		_ask_to_finish(greenhouse)


## Tells how long a building still needs, and offers to use a brain.
func _ask_to_finish(workshop: Workshop) -> void:
	_ask_panel.ask(workshop.product_title(), workshop.product_picture(),
		"Ready in %s.\nA brain finishes it right away. You have %d." % [
			PlotSign.brief_time(workshop.seconds_left()), inventory.brains],
		"Use 1 brain", func() -> void:
			if is_instance_valid(workshop) and not workshop.is_ready() and inventory.spend_brains(1):
				workshop.finish_now()
				_saver.save_soon(),
		inventory.brains > 0)


## Uses the player's own seeds first, or else buys a pack.
func _grow_inside(crop_id: StringName) -> void:
	if not is_instance_valid(_open_greenhouse) or not _open_greenhouse.is_empty() or not _open_greenhouse.can_grow(crop_id, inventory):
		return
	var batch := _open_greenhouse.batch()
	if inventory.amount(crop_id) < batch:
		inventory.spend(Prices.in_store(crop_id) * _open_greenhouse.packs())
	else:
		inventory.add(crop_id, -batch)
	_open_greenhouse.grow(crop_id)
	crops_planted += batch
	_greenhouse_panel.dismiss()
	Sound.play("plant")
	_send_farmer(_open_greenhouse.cells.position + Vector2i(0, 1), &"plant")
	_hint.text = "%s planted! Ready in %s." % [CROPS[crop_id], PlotSign.brief_time(_open_greenhouse.seconds_left())]
	_win_hat(crop_id, _open_greenhouse.position)
	_saver.save_soon()


## Brings in as many crops as the barn has room for.
func _empty_greenhouse(greenhouse: Greenhouse) -> void:
	var crop_id := greenhouse.making
	var count := 0
	while greenhouse.amount > 0 and _store_crop(crop_id):
		greenhouse.amount -= 1
		count += 1
	if count == 0:
		greenhouse.wobble()
		Sound.play("no")
		return
	if greenhouse.amount == 0:
		greenhouse.take_out()
	else:
		greenhouse.wobble()
	records.add_crop(crop_id, count)
	var earned: int = _boosted_xp(Experience.CROPS[crop_id] * count)
	Sound.play("harvest")
	Sound.buzz()
	_float("+%d XP" % earned, greenhouse.position)
	_hint.text = "%d crops stored! +%d XP. Barn: %d / %d" % [count, earned, barn.stored(), barn.capacity()]
	if _gain_xp(earned):
		_hint.text = "You reached level %d!" % experience.level
	_saver.save_soon()


func _cook(recipe: StringName, portions := 1) -> void:
	if not is_instance_valid(_open_kitchen) or not _open_kitchen.is_empty() or not Recipes.can_cook(recipe, barn, portions) \
			or portions > Kitchen.PORTIONS[_open_kitchen.level]:
		return
	var wants: Dictionary = Recipes.ALL[recipe]["wants"]
	for crop: StringName in wants:
		barn.take(crop, wants[crop] * portions)
	_open_kitchen.cook(recipe, Kitchen.MILL_TIME if _has(&"windmill") else 1.0, portions)
	_kitchen_panel.dismiss()
	Sound.play("kitchen")
	_send_farmer(_open_kitchen.cells.position, &"idle")
	_hint.text = "%s is ready in %s." % [Recipes.title(recipe), PlotSign.brief_time(_open_kitchen.seconds_left())]
	_saver.save_soon()


func _has(id: StringName) -> bool:
	return structures.values().any(func(structure: Structure) -> bool: return structure.id == id)


## Sells the finished dish.
func _serve(kitchen: Kitchen) -> void:
	var dish := kitchen.take_out()
	var gold: int = Recipes.ALL[dish]["gold"] * kitchen.portions
	var xp := _boosted_xp(Recipes.ALL[dish]["xp"] * kitchen.portions)
	records.add(&"dishes_cooked", kitchen.portions)
	_earn_gold(gold, _view.screen_spot(kitchen.position))
	Sound.buzz()
	_float("+%d XP" % xp, kitchen.position)
	_float("+%d" % gold, kitchen.position, true, 1)
	_hint.text = "%s sold! +%d gold, +%d XP" % [Recipes.title(dish), gold, xp]
	_gain_xp(xp)
	_saver.save_soon()


## Goes back to working the farm, dropping any preview or removal.
func _stop() -> void:
	_waiting_harvest = Ground.NO_CELL
	mode = Mode.WORK
	_placed_in_a_row = 0
	_marker.clear()
	_actions.hide()
	_icons.show()


## Swaps the icons for Cancel and a confirm button, so the farm stays clear.
func _ask(confirm_text: String, color := HudStyle.GO, enabled := true, can_rotate := false,
		is_done := false, can_delete := false) -> void:
	_menu.close()
	_icons.set_open(false)
	_icons.hide()
	_actions.show_choice(confirm_text, color, enabled, can_rotate,
		"Done" if is_done or mode == Mode.PLACE and _placed_in_a_row > 0 else "Cancel", can_delete)


func _cancel() -> void:
	if _moving:
		_builder.back_out()
		return
	if mode == Mode.EDIT or mode == Mode.DIG:
		_hint.text = "Your farm looks great!"
	elif _placed_in_a_row > 0:
		_hint.text = "Your farm looks great!"
	else:
		_hint.text = "Placement cancelled."
	_stop()


func _confirm() -> void:
	match mode:
		Mode.PLACE when _builder.can_place(_marker.cells):
			match placing:
				BuildPicker.PLOT:
					_builder.place_plot(_marker.cells.position)
					_view.center_view(_marker.cells)
				BuildPicker.FIELD:
					_builder.place_field(_marker.cells)
				BuildPicker.BARN:
					_builder.place_barn(_marker.cells)
				_:
					_builder.place_structure(_marker.cells)
		Mode.EDIT when _moving and _builder.is_deleting:
			_builder.remove()
		Mode.EDIT when _moving and _builder.is_free(_marker.cells):
			_builder.put_down()
		Mode.DIG when _marker.cells.has_area():
			_builder.dig_up(_marker.cells.position)


## Sends the farmer to a plot, after the plots that are already in the line. Returns
## false if nobody can do the job, such as planting without seeds.
func _line_up(cell: Vector2i) -> bool:
	var plot := plots[cell]
	var ahead := _chores.state_ahead(plot)
	if plot.is_growing():
		return _work(cell)
	if ahead == Chores.BUSY:
		_hint.text = "The farmer is on the way to this plot."
		return true
	var has_room := barn != null and barn.stored() < barn.capacity()
	if ahead == Plot.State.READY and not has_room or ahead == Plot.State.PLOWED and not _has_seed_left(_seeds.selected):
		return _refuse(cell, ahead)
	_chores.add(plot, _seeds.selected)
	if _chores.size() > 1:
		_hint.text = "Jobs waiting for the farmer: %d" % _chores.size()
		_guide.suggest(&"chores")
	return true


## Says why a crop can't be harvested or planted.
func _refuse(cell: Vector2i, state: int) -> bool:
	plots[cell].wobble()
	Sound.play("no")
	if state == Plot.State.PLOWED:
		_say_seeds_are_out(_seeds.selected)
	elif barn:
		_hint.text = "Your barn is full. Tap it to sell."
		_guide.suggest(&"full_barn")
	else:
		_waiting_harvest = cell
		_builder.start_placing(BuildPicker.BARN)
		if _builder.is_free(_marker.cells):
			_hint.text = "Your harvest needs a barn. It's free!\nDrag it where you want it, then tap Place."
	return false


## Does the next job on a plot. Returns false if it couldn't be done.
## Work by a helper leaves the player's hint alone.
func _work(cell: Vector2i, by_player := true, seed_id := _seeds.selected) -> bool:
	var plot := plots[cell]
	var hint := _hint.text
	var before := plot.state
	var crop_id := plot.crop_id
	var crop_name: String = CROPS.get(crop_id, "")
	var is_golden := plot.shines()
	var is_possible := true
	if before == Plot.State.READY:
		is_possible = barn != null and barn.store(crop_id)
	elif before == Plot.State.PLOWED:
		is_possible = inventory.has_seed(seed_id)
	if not is_possible:
		if by_player:
			_refuse(cell, before)
		return false
	if before == Plot.State.PLOWED:
		plot.grow_seconds = GROW_SECONDS[seed_id] * Seasons.grow_time(seed_id)
		var well := Neighbors.find_helper(structures, cell, &"well")
		if well != Ground.NO_CELL:
			plot.grow_seconds *= Neighbors.WELL_TIME[structures[well].level]
		plot.grow_seconds *= 1.0 - Perks.total(Perks.GROWTH, experience.level)
		plot.grow_seconds *= FarmRules.effect("growth")
		plot.grow_seconds *= 1.0 - Prestige.gift_bonus(Prestige.GROWTH, records)
		plot.grow_seconds *= Mastery.time(seed_id, records)
		if boosters.is_on(Boosters.GROWTH):
			plot.grow_seconds *= Boosters.GROW_TIME
	var bonus := _harvest_bonus(cell)
	plot.tap(seed_id)
	Sound.play({Plot.State.EMPTY: "plow", Plot.State.PLOWED: "plant", Plot.State.READY: "harvest"}.get(before, "no"))
	match before:
		Plot.State.EMPTY:
			_hint.text = "Plowed! Tap it again to plant." if holds_seed else "Plowed! Tap it to pick a seed."
		Plot.State.PLOWED:
			_hint.text = "%s planted!" % CROPS[plot.crop_id]
			_match_neighbors(cell)
			_use_seed(plot.crop_id)
			_win_hat(plot.crop_id, plot.position)
			crops_planted += 1
			plot.is_golden = randf() < golden_chance * Soil.GOLDEN_TIMES[plot.soil] * (GHOSTLY_LUCK if army.has_crop_helper(&"ghost_pepper") else 1.0)
		Plot.State.PLANTED, Plot.State.GROWING:
			_hint.text = "%s ripe in %s. Dig it up with Tools." % [
				crop_name, PlotSign.brief_time(plot.seconds_left())]
			if by_player:
				_care.open(cell)
		Plot.State.READY:
			var had_stars := Mastery.stars(crop_id, records)
			records.add_crop(crop_id)
			if crop_id == &"pumpkin":
				records.add(&"pumpkins_harvested")
			var brings_more := _has(&"wheelbarrow") and records.count(&"crops_harvested") % WHEELBARROW_EVERY == 0 and barn.store(crop_id)
			var has_extra := randf() < Soil.EXTRA_CHANCE[plot.soil] * extra_luck and barn.store(crop_id)
			var coins := _pay_bonus(crop_id, bonus, plot.position)
			var earned := _boosted_xp(Experience.CROPS[crop_id])
			if army.has_crop_helper(&"sunflower"):
				earned = ceili(earned * SUNNY_XP)
			if event.is_on(WeeklyEvents.FAIR):
				earned = ceili(earned * WeeklyEvents.MORE_XP)
			_float("+%d XP" % earned, plot.position)
			if coins > 0:
				_float("+%d" % coins, plot.position, true, 1)
			if brings_more or has_extra:
				_float("+%d %s" % [int(brings_more) + int(has_extra), crop_name], plot.position, false, 2)
			if by_player and not _chores.is_long():
				Sound.buzz()
			if _gain_xp(earned):
				_hint.text = "You reached level %d!" % experience.level
			else:
				_hint.text = "%s stored! +%d XP. Barn: %d / %d" % [crop_name, earned, barn.stored(), barn.capacity()]
				if coins > 0:
					_hint.text += "\n+%d bonus gold" % coins
				if brings_more:
					_hint.text += "\nOne more from the wheelbarrow!"
				elif has_extra:
					_hint.text += "\nOne more from the good soil!"
			if experience.level >= MixedHarvest.FROM_LEVEL and mixed_harvest.add(crop_id, plots.size()) and mixed_harvest.count() > 1:
				_hint.text = mixed_harvest.text()
				hint = _hint.text
				_guide.suggest(&"mixed_harvest")
			_find_seeds(crop_id)
			if Prices.RARE.has(crop_id):
				inventory.add_brains(Prices.RARE[crop_id])
				_hint.text = "%s harvested! It had a brain in it." % crop_name
				hint = _hint.text
			if is_golden:
				_celebrate_gold(crop_id, plot.position)
				hint = _hint.text
			if Mastery.stars(crop_id, records) > had_stars:
				_celebrate_mastery(crop_id)
				hint = _hint.text
	if not by_player:
		_hint.text = hint
	_saver.save_soon()
	return true


## A crunchy helper digs up a seed now and then, and any harvest can hide a rare one.
func _find_seeds(crop_id: StringName) -> void:
	if army.has_crop_helper(&"carrot") and records.count(&"crops_harvested") % CRUNCHY_EVERY == 0 and Prices.SEED_PACKS.has(crop_id):
		inventory.add(crop_id)
	if experience.level < Unlocks.level_of(&"brain_berry") or Prices.RARE.has(crop_id) or randf() >= rare_chance:
		return
	inventory.add(&"brain_berry")
	Sound.play("gift")
	_throw_confetti()
	_guide.suggest(&"brain_berry")
	_hint.text = "You found a brain berry seed! Plant it from Seeds."


func _celebrate_gold(crop_id: StringName, at: Vector2) -> void:
	var gold := Prices.CROPS[crop_id] * GOLDEN_PRICE
	records.add(&"golden_crops")
	_earn_gold(gold, _view.screen_spot(at))
	_throw_confetti()
	_float("+%d" % gold, at, true, 3)
	_hint.text = "A golden crop: %s! You got %d gold for it." % [CROPS[crop_id], gold]


## A crop earned another star.
func _celebrate_mastery(crop_id: StringName) -> void:
	var stars := Mastery.stars(crop_id, records)
	Sound.play("level_up", 0.0)
	_throw_confetti()
	_earn_gold(Mastery.STAR_GOLD * stars)
	_hint.text = "%s mastery: %d of %d stars!\n%s" % [CROPS[crop_id], stars, Mastery.NEEDS.size(), Mastery.text(stars)]
	_guide.suggest(&"mastery")


## One row after the other and back again, so that the farmer never walks far.
static func _comes_before(a: Vector2i, b: Vector2i) -> bool:
	if a.x != b.x:
		return a.x < b.x
	return a.y < b.y if a.x % 2 == 0 else a.y > b.y


## In the order the farmer harvests them.
func _ripe_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	cells.assign(plots.keys().filter(func(cell: Vector2i) -> bool: return plots[cell].state == Plot.State.READY))
	cells.sort_custom(_comes_before)
	return cells


func _harvest_all() -> void:
	_menu.close()
	for cell in _ripe_cells():
		if _chores.state_ahead(plots[cell]) == Plot.State.READY and not _line_up(cell):
			return


## Plots without a crop, in the order the farmer plants them.
func _bare_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	cells.assign(plots.keys().filter(
		func(cell: Vector2i) -> bool: return plots[cell].state in [Plot.State.EMPTY, Plot.State.PLOWED]))
	cells.sort_custom(_comes_before)
	return cells


## Plows and plants every bare plot with the chosen seed, until the seeds run out.
func _plant_all() -> void:
	_menu.close()
	for cell in _bare_cells():
		while _chores.state_ahead(plots[cell]) in [Plot.State.EMPTY, Plot.State.PLOWED]:
			if not _line_up(cell):
				return


## Remembers the bonus on every plot in a pair, so the order of harvesting
## doesn't matter.
func _match_neighbors(cell: Vector2i) -> void:
	for near in Neighbors.beside(cell):
		if plots.has(near) and plots[near].crop_id == plots[cell].crop_id:
			plots[near].is_matched = true
			plots[cell].is_matched = true


## The part of a crop's price the player gets on top when harvesting here.
func _harvest_bonus(cell: Vector2i) -> float:
	var bonus := Perks.total(Perks.GOLD, experience.level) + Mastery.bonus(plots[cell].crop_id, records) + Prestige.gold_bonus(records) + mixed_harvest.bonus()
	if plots[cell].is_matched:
		bonus += Neighbors.MATCH_BONUS
	if Neighbors.find_helper(structures, cell, &"scarecrow") != Ground.NO_CELL:
		bonus += Neighbors.SCARECROW_BONUS
	if army.has_crop_helper(&"pumpkin"):
		bonus += GUARD_BONUS
	return bonus


## Pays whole coins and keeps the change for the next harvest.
func _pay_bonus(crop_id: StringName, bonus: float, at: Vector2) -> int:
	_bonus_change += Prices.CROPS[crop_id] * bonus
	# Tenths add up a hair short of a whole coin.
	var coins := floori(_bonus_change + 0.001)
	if coins > 0:
		_bonus_change = maxf(0.0, _bonus_change - coins)
		_earn_gold(coins, _view.screen_spot(at))
	return coins


## The seeds stay chosen after the last one. Which kind comes next is up to the player.
func _use_seed(crop_id: StringName) -> void:
	inventory.use_seed(crop_id)
	if not inventory.has_seed(crop_id):
		_say_seeds_are_out(crop_id)


func _say_seeds_are_out(crop_id: StringName) -> void:
	if holds_seed and crop_id == _seeds.selected:
		hold_seed(false)
	if Prices.RARE.has(crop_id):
		_hint.text = "No brain berry seeds left. Switch to another seed. Harvests hide a new one now and then."
		return
	_hint.text = "No %s seeds left. Switch to another seed, or buy more in the shop." % CROPS[crop_id].to_lower()


## Whether there is a seed that no plot in the line needs.
func _has_seed_left(crop_id: StringName) -> bool:
	return crop_id == Prices.FREE_SEED or inventory.amount(crop_id) > _chores.count_planting(crop_id)


## Puts a ripe crop in the barn, or tells the player why it has to wait.
func _store_crop(crop_id: StringName) -> bool:
	if barn == null:
		_hint.text = "Build a barn to store your harvest."
		return false
	if not barn.store(crop_id):
		_hint.text = "Your barn is full. Tap it to sell."
		_guide.suggest(&"full_barn")
		return false
	return true


## What had to wait while the farmer worked off a long line.
func _catch_up() -> void:
	_show_inventory()
	_saver.save_soon()


## Not while there are plots in the line.
func _send_farmer(cell: Vector2i, pose: StringName) -> void:
	if not _chores.is_busy():
		var cells := _builder.cells_at(cell)
		_farmer.work_by(cells if cells.has_area() else Rect2i(cell, Vector2i.ONE), pose)


func _show_upgrades() -> void:
	var now := UpgradePicker.Standing.new()
	now.gold = inventory.gold
	now.level = experience.level
	now.farm_size = farm_size
	now.soils = _care.soils()
	now.knacks = knacks
	now.barn_level = barn.level if barn else -1
	if experience.level >= Unlocks.level_of(Zombie.TRAINING):
		now.zombies = army.zombies.duplicate()
	for cell in structures:
		var structure := structures[cell]
		if cell == structure.cells.position and Upgrades.ALL.has(structure.id) and structure.level < Upgrades.TOP:
			var id := Upgrades.id_of(structure.id, structure.level + 1)
			now.buildings[id] = now.buildings.get(id, 0) + 1
	_upgrades.refresh(now)


## Buys something in the Upgrade menu.
func _improve(id: StringName, count: int) -> void:
	if UpgradePicker._is_training(id):
		var zombie := _upgrades._trainee(id)
		if zombie in army.zombies:
			_keeper.train(zombie)
	elif Land.is_land(id):
		_expand()
	elif id in Soil.IDS:
		_care.improve_whole_farm(Soil.IDS.find(id), count)
	elif Knacks.ALL.has(id):
		_learn(id)
	elif Upgrades.is_one(id):
		for structure: Structure in structures.values():
			if Upgrades.ALL.has(structure.id) and structure.level < Upgrades.TOP and Upgrades.id_of(structure.id, structure.level + 1) == id:
				_upgrade(structure)
				_menu.say("Upgraded!")
				break
	elif barn:
		_upgrade_barn()
		_menu.say("Upgraded!")
	_show_inventory()


func _learn(id: StringName) -> void:
	if knacks.is_done(id) or knacks.level(id) > experience.level or not inventory.spend(knacks.price(id)):
		return
	knacks.improve(id)
	use_knacks()
	Sound.play("upgrade")
	_menu.say(knacks.text(id))
	_saver.save_soon()


## Puts what the player improved to use.
func use_knacks() -> void:
	energy.refill()
	_farmer.walk_pace = knacks.speed(Knacks.BOOTS)
	energy.speed = knacks.speed(Knacks.GRAVES)
	energy.full = knacks.value(Knacks.TANK)


func _expand() -> void:
	var next := Land.after(farm_size)
	if next == 0 or Land.level_of(next) > experience.level or not inventory.spend(Land.price(next)):
		return
	farm_size = next
	_apply_perks()
	_show_farm()
	Sound.play("upgrade")
	_show_inventory()
	_menu.close()
	_saver.save_soon()
	_hint.text = "Your farm grew to %d x %d!" % [farm_size, farm_size]
	_view.show_new_land()

