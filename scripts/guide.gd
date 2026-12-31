class_name Guide
extends PanelContainer
## The tutorial. It walks new players through every first step, from the barn to
## the first invasion, with a zombie hand at what to tap. It also explains each menu
## the first time it is opened. Settings can turn it off.

signal turned_off
signal tip_seen

const TEXT_WIDTH := 540.0
const REFRESH_SECONDS := 0.15
## The tour sits lower on a phone held upright, so the hand fits between it and the bars.
const TOUR_DROP := 150.0

## Shown the first time, by menu, dialog or event. The last lessons take place in
## the invasion itself, see Invasion.
const TIPS: Dictionary[StringName, String] = {
	&"menu": "Everything for your farm is in here now. The bag at the bottom left is a short way to your seeds.",
	&"seeds": "Pick what you want to plant. Then tap or swipe your plowed plots, and tap Done when you have enough. Every seed fills one plot. Only carrots never run out. The shop sells more.",
	&"holding": "New: crops are only planted while you have seeds in your hand. Tap or swipe plowed plots to plant, and tap Done when you have enough.",
	&"building": "Place plots, your barn and what you bought in the shop. The pencil under the Store moves, rotates and deletes them later.",
	&"tools": "Dig up a growing crop to get its seed back. From level 10 you can harvest everything at once.",
	&"shop": "Spend your gold here. Tap something to choose it, and press Buy. New seeds, buildings and decorations open up as you reach higher levels.",
	&"store": "Boosters help you for half an hour. They cost gold or brains that you earned. Seeds and buildings are in the shop on your farm.",
	&"order_of_day": "New on the order board: the order of the day! It wants five kinds of crops and pays three times their price, but only until midnight.",
	&"collection": "New in the Zompedia: a collection of every zombie with every mutation. Every four you find of one kind win brains!",
	&"waiting": "New: the green number at the top left counts everything that waits for you. Tap it for a list that leads you there.",
	&"mixed_harvest": "Harvest many different crops in one day! Each one adds 3% gold to all harvests until midnight, up to 30%.",
	&"shortcuts": "New in the Store: buttons for your farm that harvest, plant or water everything with one tap. They cost many brains, but only once.",
	&"upgrade": "Spend gold here to make your farm better for good: more land, richer soil, a quicker farmer, better buildings and more energy.",
	&"knacks": "New: your farmer and your zombies can get better for good. Look under Upgrade in the menu!",
	&"shop_building": "New: your shop is a building now! It's free, and waits for you under Building. It sells seeds and buildings.",
	&"zombies": "This is your army. Tap a zombie to feed it, name it, or give it a job on the farm.",
	&"zompedia": "Every zombie and mutation there is. The dark ones are still waiting to be grown.",
	&"invasion": "Pick a neighbor and send at least 3 zombies. Each one uses 5 energy, which comes back over time.",
	&"closet": "Dress up your farmer. Tap something to try it on. It is only yours once you press Buy.",
	&"barn": "Your harvest is kept here. Sell it for gold, or save some to feed your zombies and fill orders.",
	&"orders": "Neighbors pay extra for these crops. Tap Send when your barn has enough.",
	&"kitchen": "A kitchen turns crops from your barn into dishes that sell for much more. It cooks one at a time.",
	&"greenhouse": "Seasons don't matter in a greenhouse. It grows 5 seasonal crops at once, any time of the year.",
	&"zombie": "Feed it before an invasion, or let it help on the farm. Every invasion it wins brings it closer to a star.",
	&"sentry_fence": "Your sentry fence is on guard. Nosy neighbors run from it and drop gold. Look for the coin over it!",
	&"upgrades": "New: you can upgrade your well, kitchen, greenhouse and sentry fence with gold. Tap one of them when it isn't busy.",
	&"wheelbarrow": "With a wheelbarrow on your farm, every fifth crop you harvest brings one more, as long as your barn has room.",
	&"zombie_hotel": "The zombie hotel is open. It has beds for 10 more zombies, and those who were knocked out get up in half the time.",
	&"natures": "Every zombie has a personality of its own, such as Lazy, Brave or Hungry. Read here what it does.",
	&"training": "New: train your zombies with gold. Every training makes a zombie tougher and stronger, for good.",
	&"goals": "Reach these goals as you play, and collect gold and brains for them here.",
	&"challenges": "Three small challenges are waiting here every day. Finish all of them for a bonus. New ones come at midnight.",
	&"crop_of_day": "Every day one crop sells for twice as much. Look for the x2 in your seeds, and for the price in your barn.",
	&"brain_days": "The first three wins of a day bring brains. After that you still win gold and XP. Brains come back at midnight.",
	&"shields": "Captain Brack's swamp is open! Guards with a shield at their health bar stop most of what is thrown from afar, until the shield breaks. Every hit wears it down.",
	&"ranks": "You beat this neighbor so often that you can raise the rank now. Tap Rank in the Invasion menu for stronger guards and more loot.",
	&"teams": "Some zombies are stronger together. Send a whole team, and everyone in the line gets its bonus. Tap a team to put it first.",
	&"errands": "New: zombies who have nothing to do can run errands. They leave for 8 hours and bring back gold, seeds or something rare. Zombies with more stars bring more.",
	&"event": "Every week has an event, from Monday to Sunday. It makes one thing better, and its last reward is a decoration that nobody sells.",
	&"mastery": "The more you harvest a crop, the more stars it gets. Every star makes it pay more and grow faster. See them all in Goals.",
	&"golden": "Look, a golden crop! They are rare, and you get ten times the gold for one. Harvest it!",
	&"homecoming": "Zombies with a job on the farm keep busy while you are away. Tap a zombie to give it one.",
	&"endless": "The endless invasion is open! Choose Endless in the Invasion menu, and see how many waves your zombies can beat.",
	&"new_farm": "You reached the last level! In Settings you can begin again with a bonus, whenever you like.",
	&"trophies": "Big milestones win you a trophy. Tap one that you have won to put it on your farm.",
	&"levels": "Here is what every level opens up, and what comes next. Harvests, orders, dishes and invasions give XP.",
	&"brains": "You have a brain! Brains are rare. One wakes a knocked out zombie, or finishes a grave right away.",
	&"weather": "The weather changes every few hours. Tap the cloud at the top to see what it does for your farm.",
	&"night": "It gets dark on your farm when it gets dark outside. Graves work faster until the morning.",
	&"season_clock": "The round clock at the top shows the season. A new one begins every Monday and brings its own crop. Tap the clock to see what each season does.",
	&"season_crops": "New: every crop has a season, shown by the round sign on your seeds. In its season it grows 25% faster. In the others it is rare and sells for 20% more.",
	&"battery": "Is your phone old or low on battery? Turn on Save battery in Settings. Your farm grows just as fast.",
	&"reminders": "Want to know when your crops are ripe? Turn on reminders in Settings, and your phone tells you.",
	&"watering": "Tap a growing crop, then the watering can over it. Each crop can be watered once, and ripens sooner.",
	&"soil": "New: rich soil! Your plots can get better with gold. Tap a growing crop and then the soil over it, or open Upgrade in the menu for many plots at once.",
	&"zomb_gro": "The shop now sells bags of Zomb-Gro, in the Farm tab. One bag saves a growing crop half of its time.",
	&"pets": "Pets help in every invasion. The dog gives your zombies more health, and the cat makes guards hit weaker. Choose who comes along, and train them with gold.",
	&"pet_fights": "New: your dog fights along in invasions! Tap it on your farm, or look in the Invasion menu, to train it.",
	&"costumes": "New in the Closet: whole costumes for your farmer! They are only a look. Save up your brains for the one you like best.",
	&"farmhand": "The Zombies menu now sells a rare seed. It grows a farmhand who plows, plants and harvests for you. Each seed costs more than the last.",
	&"brain_berry": "Brain berry seeds are rare. Harvests hide one now and then, and nobody sells them. Every ripe berry has a brain in it!",
	&"planted": "A new kind of zombie: Sprig never leaves the soil and pushes it along. Zombies like this take longer to grow, and they are worth it.",
	&"editing": "Tap a plot, building or decoration to pick it up. Then drag it, rotate it or delete it. Tap Done when you like your farm.",
	&"looking": "Drag with one finger to look around, and spread two fingers to zoom in.",
	&"plots": "New plots come from the Building menu. Choose Plot there, and then tap every spot where you want one.",
	&"swiping": "Swipe over several plots to line them up. The farmer plows, plants or harvests them one after the other. To plant, pick a seed first.",
	&"chores": "The farmer does one plot at a time. Plots with a white edge are next in line, and you can add more meanwhile.",
	&"tour_level": "The star shows your level. Harvests, orders and invasions fill it up. Tap it to see what comes next.",
	&"tour_energy": "This is your zombies' energy. Only invasions use it up, and it comes back over time. Farming is always free.",
	&"tour_money": "Here are your gold and your brains. Gold comes from selling what you harvest. Brains are rare, so save them up.",
	&"tour_edit": "With this pencil you move, rotate or delete anything on your farm.",
	&"tour_clock": "This clock shows the season. A new one begins every Monday. Tap it to see what each season does.",
	&"tour_store": "The Store has boosters that help you for half an hour.",
	&"tour_seeds": "Your seeds are in this bag. Tap it to pick what you want to plant.",
	&"tour_menu": "Everything else is behind these planks: buildings, tools, zombies, goals and more. In Settings, you find a page on how to play.",
	&"opened_well": "New in your shop: a well. Crops you plant around it grow 25% faster.",
	&"opened_order_board": "New in your shop: an order board. Neighbors order crops there and pay more than your barn does.",
	&"opened_scarecrow": "New in your shop: a scarecrow. Harvests around it pay 20% extra gold.",
	&"opened_silo": "New in your shop: a silo. It makes room for 50 more crops in your barn.",
	&"opened_dog": "New in your shop: pets! The dog digs up treasures on your farm, and pets help you in invasions.",
	&"opened_kitchen": "New in your shop: a kitchen. It cooks your crops into dishes that sell for much more.",
	&"opened_harvest_all": "New in Tools: harvest every ripe crop at once.",
	&"opened_greenhouse": "New in your shop: a greenhouse. It grows the crops of every season, all year long.",
	&"opened_training": "New: you can train your zombies with gold. Open Zombies in the menu and tap one of them.",
	&"opened_water_all": "New in Tools: water all your growing crops at once.",
	&"opened_wheelbarrow": "New in your shop: a wheelbarrow. Every fifth crop you harvest brings one more.",
	&"opened_land_9": "New: more land is for sale! Look under Upgrade in the menu.",
	&"opened_sentry_fence": "New in your shop: a sentry fence. It scares off nosy neighbors, and they drop gold.",
	&"opened_plant_all": "New in Tools: plant all your plowed plots at once.",
	&"opened_windmill": "New in your shop: a windmill. Your kitchens cook 25% faster with it.",
	&"opened_zombie_hotel": "New in your shop: a zombie hotel. It has beds for 10 more zombies.",
	&"dream": "",
	&"bolt": "",
	&"land": "Your farm is filling up. You can buy more land under Upgrade in the menu.",
}

## Shows new players around the screen while their first crop grows.
const TOUR: Array[StringName] = [&"tour_level", &"tour_energy", &"tour_money", &"tour_edit", &"tour_clock", &"tour_store", &"tour_seeds", &"tour_menu"]
## A tip for something that a new level opened has this before its id.
const NEW := "opened_"

## Every first step is taken.
var is_done := false
## Tips the player has seen.
var seen: Array[StringName] = []
## Returns the next step: its "text", the spot on the screen to point "at", and
## "in_menu" when it leads through the open menu. Empty when there is nothing
## to say right now.
var next_step := Callable()
## Returns where the thing is that a tip is about, for the hand: a Rect2 on the screen, or
## Pointer.NOWHERE.
var tip_spot := Callable()
var pointer := Pointer.new()
## How far down it is, and how far from the middle to the left.
var top := 0.0

var _text := HudStyle.paragraph("", 34, TEXT_WIDTH)
var _got_it := HudStyle.button("Got it", Vector2(220, 72), 32)
var _off := HudStyle.button("Turn off tutorials", Vector2(280, 58), 24, HudStyle.PANEL)
var _skip := HudStyle.button("Skip the tour", Vector2(280, 58), 24, HudStyle.PANEL)
var _tip: StringName = &""
var _queue: Array[StringName] = []
var _menu: StringName = &""
var _is_busy := false
var _refresh_in := 0.0


func _init() -> void:
	var style := Stall.box(&"note")
	style.set_content_margin_all(34)
	add_theme_stylebox_override("panel", style)
	mouse_filter = MOUSE_FILTER_STOP
	hide()
	var parts := VBoxContainer.new()
	parts.add_theme_constant_override("separation", 10)
	parts.add_child(_text)
	for button: Button in [_got_it, _skip, _off]:
		button.size_flags_horizontal = SIZE_SHRINK_CENTER
		parts.add_child(button)
	add_child(parts)
	_got_it.pressed.connect(func() -> void:
		mark_seen(_tip)
		refresh())
	_skip.pressed.connect(func() -> void:
		for id in TOUR:
			mark_seen(id)
		refresh())
	_off.pressed.connect(func() -> void:
		GameSettings.set_tutorials(false)
		refresh()
		turned_off.emit())


## The tip for something that is opened now, or nothing if the player knows it.
func first_time(id: StringName) -> String:
	return "" if id in seen or not GameSettings.tutorials() else TIPS[id]


func mark_seen(id: StringName) -> void:
	if id not in seen and TIPS.has(id):
		seen.append(id)
		tip_seen.emit()
	_queue.erase(id)


## Shows a tip when the player has a moment, unless it was seen before.
func suggest(id: StringName) -> void:
	if id not in seen and id not in _queue:
		_queue.append(id)


## Goes around the screen once, before any other tip.
func start_tour() -> void:
	var left: Array[StringName] = []
	for id in TOUR:
		if id not in seen and id not in _queue:
			left.append(id)
	_queue = left + _queue


## The tips that still wait for a good moment, so that they aren't lost with the game closed.
func waiting() -> Array[StringName]:
	return _queue


## Tells what a new level brings, once each.
func tell_unlocked(ids: Array[StringName]) -> void:
	for id in ids:
		if TIPS.has(NEW + id):
			suggest(NEW + id)


## The farm tells which menu is open, and whether something covers the farm.
func watch(menu: StringName, is_busy: bool) -> void:
	if menu != _menu:
		if _tip == _menu:
			mark_seen(_menu)
		_menu = menu
		_refresh_in = 0.0
	_is_busy = is_busy


func _process(delta: float) -> void:
	_refresh_in -= delta
	if _refresh_in <= 0.0:
		refresh()


## Starts over with every tip, for players who turn the tutorials on again.
func start_over() -> void:
	seen.clear()
	if is_done:
		start_tour()


func refresh() -> void:
	_refresh_in = REFRESH_SECONDS
	_tip = &""
	if _is_busy or not GameSettings.tutorials() or not next_step.is_valid():
		_say("")
		return
	var step: Dictionary = {} if is_done else next_step.call()
	if not _menu.is_empty() and TIPS.has(_menu) and _menu not in seen and not step.get("in_menu", false):
		_tip = _menu
	elif _menu.is_empty() and not _queue.is_empty() and (_spot_of(_queue[0]).position.is_finite() if _queue[0] in TOUR else not step.has("at")):
		_tip = _queue[0]
	if not _tip.is_empty():
		_say(TIPS[_tip], _spot_of(_tip))
	elif _menu.is_empty() or step.get("in_menu", false):
		_say(step.get("text", ""), step.get("at", Vector2.INF))
	else:
		_say("")


func _spot_of(tip: StringName) -> Rect2:
	return tip_spot.call(tip) if tip_spot.is_valid() else Pointer.NOWHERE


## Whether the tour around the screen is still going on.
func is_touring() -> bool:
	return GameSettings.tutorials() and _queue.any(func(tip: StringName) -> bool: return tip in TOUR)


## Whether it leads the player right now, rather than showing a tip.
func is_leading() -> bool:
	return visible and _tip.is_empty()


## Goes to its place at the top, as large as it needs to be.
func sit() -> void:
	set_anchors_preset(PRESET_CENTER_TOP)
	grow_horizontal = GROW_DIRECTION_BOTH
	offset_left = 0.0
	offset_right = 0.0
	var drop := TOUR_DROP if _tip in TOUR and not Shape.is_wide(self) else 0.0
	offset_top = top + drop
	offset_bottom = top + drop


func _say(text: String, at: Variant = Vector2.INF) -> void:
	visible = not text.is_empty()
	_got_it.visible = not _tip.is_empty()
	_got_it.text = "Next" if _tip in TOUR and _tip != TOUR.back() else "Got it"
	_skip.visible = _tip in TOUR and _tip != TOUR.back()
	_off.visible = _tip.is_empty()
	if _text.text != text:
		_text.text = text
		sit()
	pointer.point_at(at if visible else Vector2.INF)
