class_name Guide
extends PanelContainer
## The tutorial. It walks new players through every first step, from the barn to
## the first invasion, with a zombie hand at what to tap. It also explains each menu
## the first time it is opened. Settings can turn it off.

signal turned_off
signal tip_seen
## The player doesn't want to try this now.
signal skipped

const TEXT_WIDTH := 540.0
const REFRESH_SECONDS := 0.15
## The tour sits lower on a phone held upright, so the hand fits between it and the bars.
const TOUR_DROP := 150.0

## Tips that nothing in particular leads to, so everything else goes first.
const CAN_WAIT: Array[StringName] = [&"forest", &"side_by_side", &"kinds", &"pet_training", &"crop_hats"]
## Shown the first time, by menu, dialog or event. The last lessons take place in
## the invasion itself, see Invasion.
const TIPS: Dictionary[StringName, String] = {
	&"menu": "Everything for your farm is in here now. The bag at the bottom left is a short way to your seeds.",
	&"seeds": "Pick what you want to plant. Then tap or swipe your plowed plots, and tap Done when you have enough. Every seed fills one plot. Only carrots never run out. The shop sells more.",
	&"holding": "New: crops are only planted while you have seeds in your hand. Tap or swipe plowed plots to plant, and tap Done when you have enough.",
	&"building": "Place plots, your barn and what you bought in the shop. The pencil under the Store moves, rotates and deletes them later.",
	&"tools": "Dig up a growing crop to get its seed back. More tools open up as you reach higher levels.",
	&"shop": "Spend your gold here. Tap something to choose it, and press Buy. New seeds, buildings and decorations open up as you reach higher levels.",
	&"store": "Boosters help you for half an hour. They cost gold or brains that you earned. Seeds and buildings are in the shop on your farm.",
	&"order_of_day": "New on the order board: the order of the day! It wants five kinds of crops and pays three times their price, but only until midnight.",
	&"collection": "New in the Zompedia: a collection of every zombie with every mutation. Find all 19 of one kind to win its marble statue and 50 brains!",
	&"waiting": "New: the green number at the top left counts everything that waits for you. Tap it for a list that leads you there.",
	&"mixed_harvest": "Harvest many different crops in one day! Each one adds 3% gold to all harvests until midnight, up to 30%.",
	&"shortcuts": "New in the Store: buttons for your farm that harvest, plant or water everything with one tap. They cost many brains, but only once.",
	&"upgrade": "Spend gold here to make your farm better for good, such as with more land. More opens up as you reach higher levels.",
	&"knacks": "New: your farmer and your zombies can get better for good. Good boots let your farmer walk 20% faster, for 500 gold. Tap Upgrade in the menu, then Farmer.",
	&"shop_building": "New: your shop is a building now! It's free, and waits for you under Building. It sells seeds and buildings.",
	&"zombies": "This is your army. Tap a zombie to feed it, name it, or give it a job on the farm. Shambo harvests ripe crops.",
	&"zompedia": "Every zombie and every change there is. The dark ones are still waiting to be grown, and the chained boxes open up as you reach higher levels. A crop right beside a grave can change the zombie in it, and later crops make stronger ones. Tap Plants to see what every crop needs and gives.",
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
	&"bigger_barn": "You have enough gold for a bigger barn! It holds more crops, and more zombies can live on your farm. Tap your barn, and then the button to upgrade it.",
	&"natures": "Every zombie has a personality of its own, such as Lazy, Brave or Hungry. Read here what it does.",
	&"favorites": "Switch on Favorite for a zombie you want to keep. Any other can be let go to make room, and a quarter of its basic price comes back.",
	&"training": "New: train your zombies with gold. Every training makes a zombie tougher and stronger, for good.",
	&"goals": "Reach these goals as you play, and collect gold and brains for them here.",
	&"challenges": "Three small challenges are waiting here every day. Finish all of them for a bonus. New ones come at midnight.",
	&"crop_of_day": "Every day one crop sells for twice as much. Look for the x2 in your seeds, and for the price in your barn.",
	&"brain_days": "The first three wins of a day bring brains. After that you still win gold and XP. Brains come back at midnight.",
	&"shields": "Captain Brack's swamp is open! Guards with a shield at their health bar stop most of what is thrown from afar, until the shield breaks. Every hit wears it down.",
	&"ranks": "You beat this neighbor so often that you can raise the rank now. Tap Rank in the Invasion menu for stronger guards and more loot.",
	&"teams": "Some zombies are stronger together. Send a whole team, and everyone in the line gets its bonus. Tap a team to put it first.",
	&"errands": "New: zombies who have nothing to do can run errands. They leave for 8 hours and bring back gold, seeds or something rare. Zombies with more stars bring more. Tap Zombies in the menu, and then Errands.",
	&"event": "Every week has an event, from Monday to Sunday. It makes one thing better, and its last reward is a decoration that nobody sells.",
	&"mastery": "The more you harvest a crop, the more stars it gets. Every star makes it pay more and grow faster. See them all in Goals.",
	&"golden": "Look, a golden crop! They are rare, and you get ten times the gold for one. Harvest it!",
	&"homecoming": "Zombies with a job on the farm keep busy while you are away. Tap a zombie to give it one.",
	&"endless": "The endless invasion is open! Choose Endless in the Invasion menu, and see how many waves your zombies can beat.",
	&"prestige": "New: you can prestige! You begin again at level 1, and harvest moons make every farm after that better for good. You get one moon now, two from level 75 and three at level 100. Open Settings, and then Prestige, whenever you like.",
	&"roadmap": "Here is what comes to Dead Acres next. Scroll down to see all of it.",
	&"trophies": "Big milestones win you a trophy. Tap one that you have won to put it on your farm.",
	&"levels": "Here is what your levels opened up. What is still in a chained box is a surprise. Harvests, orders, dishes and invasions give XP.",
	&"brains": "You have a brain! Brains are rare. One wakes a knocked out zombie, or finishes a grave right away.",
	&"weather": "The weather changes every few hours. Tap the cloud at the top to see what it does for your farm.",
	&"night": "It gets dark on your farm when it gets dark outside. Graves work faster until the morning.",
	&"season_clock": "The round clock at the top shows the season. A new one begins every Monday and brings its own crop. Tap the clock to see what each season does.",
	&"season_crops": "New: every crop has a season, shown by the round sign on your seeds. In its season it grows 25% faster. In the season across the clock it is rare and sells for 20% more.",
	&"battery": "Is your phone old or low on battery? Turn on Save battery in Settings. Your farm grows just as fast.",
	&"reminders": "Want to know when your crops are ripe? Turn on reminders in Settings, and your phone tells you.",
	&"watering": "Tap a growing crop, then the watering can over it. Each crop can be watered once, and ripens sooner.",
	&"soil": "New: rich soil! One harvest in ten brings an extra crop, for 1,500 gold a plot. Tap a growing crop and then the soil over it, or open Upgrade in the menu for many plots at once.",
	&"zomb_gro": "The shop now sells Zomb-Gro in the Farm tab, five bags for 75 gold. One bag saves a growing crop half of its time. Tap the crop, and then the bag over it.",
	&"pets": "Pets help in every invasion. The dog gives your zombies more health, and the cat makes guards hit weaker. Switch on who fights along. Training costs gold and makes a pet stronger for good, up to level 10.",
	&"pet_fights": "New: your pet fights along in invasions! To switch it on or off, tap the pet button in the Invasion menu.",
	&"costumes": "New in the Closet: whole costumes for your farmer! They are only a look. Save up your brains for the one you like best.",
	&"crop_hats": "New hats for your farmer! Plant a crop for the first time, and you win its hat. There is one for each of the 19 crops. Find them in the Closet, under Hats.",
	&"farmhand": "The Farmhand is here! It plows, plants and harvests for you. Tap an empty grave to bury one, for 500 gold. You can have only one at first, and one more at levels 38, 58, 78 and 100.",
	&"brain_berry": "Brain berry seeds are rare. Harvests hide one now and then, and nobody sells them. Every ripe berry has a brain in it!",
	&"planted": "A new kind of zombie: Sprig, who has a seedling on its head. With a job on the farm, it feeds your growing crops, so they ripen sooner. Tap an empty grave to bury one, for 450 gold.",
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
	&"walk_seeds": "Well done! Every seed packet has seeds for a few plots. The better the crop, the longer it grows and the more it pays.",
	&"walk_pets": "Well done! It roams your farm now, and it helps you in invasions. The dog also barks where a treasure is buried: tap that spot to dig.",
	&"pet_training": "Train your pet! Tap it or its house, and then tap Train. The first time costs 400 gold, and every time after that twice as much. Each training makes it stronger in invasions, for good. At level 5 and at level 10, its house gets a better look too.",
	&"pet_houses": "New: pets have a house of their own now! Yours is a gift, and waits for you under Building.",
	&"larger_things": "New: big decorations really are big now! Those without enough room around them wait for you under Building. Place them for free where you like.",
	&"walk_build": "Well done! The shop has more buildings for you. Tap one on your farm at any time to see what it does.",
	&"walk_order": "Well done! New orders come in all the time. Swap one if you don't like it.",
	&"walk_job": "Well done! Each of the seven kinds has a job of its own, and holds the tool for it. It keeps working while you are away, and it can still join invasions.",
	&"walk_feeding": "Well done! Every crop helps in its own way, for one invasion. Carrots make zombies faster, and corn makes them stronger.",
	&"walk_changing": "Well done! A changed zombie will rise from this grave. After this first one, it takes some luck: a 1 in 5 chance. What counts is the crop beside the grave when you bury someone, so now you can harvest it. Every crop makes a change of its own. The Zompedia collects them.",
	&"walk_goal": "Well done! Every goal has a next step with a larger reward. Three new challenges wait there every day.",
	&"walk_land": "Your farm has grown! More land has room for more plots and buildings, and also for more zombies of each kind.",
	&"walk_kitchen": "Well done! Tap the kitchen again when the dish is ready, and the gold is yours.",
	&"walk_greenhouse": "Well done! Tap the greenhouse again when everything is ripe. The harvest goes to your barn.",
	&"forest": "Wild forest grows all around your farm. When you buy more land under Upgrade, it makes room.",
	&"kinds": "Your farm has room for only so many zombies of each kind. The card shows how many you have. More land makes room for more.",
	&"full_farm": "No more zombies fit on your farm. Upgrade your barn to make room, or let one go for a little gold: tap it under Zombies.",
	&"full_barn": "Your barn is full, so nothing more can be harvested. Tap it to sell something. A bigger barn holds more.",
	&"knocked_out": "Beaten zombies aren't lost. They rest in the ground for a while and come back by themselves. A brain wakes one right away.",
	&"no_energy": "Your zombies are tired. Energy comes back by itself, a little every few minutes. The Store sells more.",
	&"side_by_side": "Matching crops side by side pay 10% more. So plant the same crop in a row!",
	&"mutant": "This zombie has changed! The crop beside its grave made it stronger. Tap it under Zombies to see how.",
	&"stars": "One of your zombies won a star! Every star makes it stronger for good. It gets them by winning invasions.",
	&"dream": "",
	&"bolt": "",
	&"land": "Your farm is filling up. You can buy more land under Upgrade in the menu.",
}

## Shows new players around the screen while their first crop grows.
const TOUR: Array[StringName] = [&"tour_level", &"tour_energy", &"tour_money", &"tour_edit", &"tour_clock", &"tour_store", &"tour_seeds", &"tour_menu"]
## The tips that show when something is opened, with what has to be unlocked before.
const ON_OPENING: Dictionary[StringName, StringName] = {
	&"menu": &"", &"seeds": &"", &"building": &"", &"tools": &"", &"shop": &"", &"store": &"", &"closet": &"", &"zompedia": &"", &"upgrade": &"",
	&"barn": &"", &"goals": &"", &"challenges": &"", &"event": &"", &"mastery": &"", &"levels": &"", &"trophies": &"", &"roadmap": &"",
	&"zombies": &"grave", &"zombie": &"grave", &"invasion": &"grave", &"homecoming": &"grave", &"teams": &"grave", &"natures": &"grave", &"favorites": &"grave",
	&"orders": &"order_board", &"kitchen": &"kitchen", &"greenhouse": &"greenhouse", &"pets": &"dog_house", &"errands": &"errands",
}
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
		if _tip.is_empty():
			skipped.emit()
			refresh()
			return
		for id in TOUR:
			mark_seen(id)
		refresh())
	_off.pressed.connect(func() -> void:
		GameSettings.set_tutorials(false)
		refresh()
		turned_off.emit())


## What a tip says. News has those for new levels. It is loaded when needed, because it knows
## most of the game, which the tests can't load yet when they ask for a tip.
static func words(id: StringName) -> String:
	return TIPS[id] if TIPS.has(id) else load("res://scripts/news.gd").text(StringName(String(id).trim_prefix(NEW)))


static func knows(id: StringName) -> bool:
	return TIPS.has(id) or id.begins_with(NEW) and not words(id).is_empty()


## The tip for something that is opened now, or nothing if the player knows it.
func first_time(id: StringName) -> String:
	return "" if id in seen or not GameSettings.tutorials() else TIPS[id]


func mark_seen(id: StringName) -> void:
	if id not in seen and knows(id):
		seen.append(id)
		tip_seen.emit()
	_queue.erase(id)


## Shows a tip when the player has a moment, unless it was seen before.
func suggest(id: StringName) -> void:
	if id in seen or id in _queue:
		return
	# Whatever just happened goes before what can wait.
	var at := _queue.find_custom(func(other: StringName) -> bool: return other in CAN_WAIT)
	if at < 0 or id in CAN_WAIT:
		_queue.append(id)
	else:
		_queue.insert(at, id)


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
		if knows(StringName(NEW + id)):
			suggest(StringName(NEW + id))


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


## For players who turn the tutorials on again: whatever came up or could be opened meanwhile
## counts as seen, so nobody has to tap through it. Only what is still ahead gets a tip. How to
## play has all of it, to look up at any time. `level_of` gives the level that brings a tip.
func catch_up(level: int, level_of: Callable) -> void:
	var missed: Array[StringName] = _queue + TOUR
	for id in ON_OPENING:
		if level_of.call(ON_OPENING[id]) <= level:
			missed.append(id)
	for id in missed:
		mark_seen(id)


func refresh() -> void:
	_refresh_in = REFRESH_SECONDS
	_tip = &""
	if _is_busy or not GameSettings.tutorials() or not next_step.is_valid():
		_say("")
		return
	var step: Dictionary = next_step.call()
	if not _menu.is_empty() and TIPS.has(_menu) and _menu not in seen and not step.get("in_menu", false):
		_tip = _menu
	elif _menu.is_empty() and not _queue.is_empty() and (_spot_of(_queue[0]).position.is_finite() if _queue[0] in TOUR else not step.has("at")):
		_tip = _queue[0]
	if not _tip.is_empty():
		_say(words(_tip), _spot_of(_tip))
	elif _menu.is_empty() or step.get("in_menu", false):
		_say(step.get("text", ""), step.get("at", Vector2.INF), step.get("skips", false))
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


func _say(text: String, at: Variant = Vector2.INF, can_skip := false) -> void:
	visible = not text.is_empty()
	_got_it.visible = not _tip.is_empty()
	_got_it.text = "Next" if _tip in TOUR and _tip != TOUR.back() else "Got it"
	_skip.visible = _tip in TOUR and _tip != TOUR.back() or _tip.is_empty() and can_skip
	_skip.text = "Not now" if _tip.is_empty() else "Skip the tour"
	_off.visible = _tip.is_empty()
	if _text.text != text:
		_text.text = text
		sit()
	pointer.point_at(at if visible else Vector2.INF)
