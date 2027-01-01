class_name HowToPanel
extends Dialog
## How to play, on one page: a picture and a line or two for everything that matters.
## A button on each opens its steps, see HowToSteps. Opened from the settings.

const WIDTH := 860.0
const PICTURE_SIZE := Vector2(96, 96)
const STEPS_BUTTON := Vector2(280, 68)
## What the sign, the button and the edges take of an upright screen.
const AROUND := 620.0
## A picture under assets/, a title and what to do. The season clock is drawn, so it has none.
## Then what opens it, by its name in Unlocks or as a level, if it isn't there from the start.
## Sentences about something later are in Secret.SENTENCES.
const PARTS: Array[Array] = [
	["icons/menu.png", "Your screen", "The bars, the clock and the buttons around your farm, and what each of them is for."],
	["icons/building.png", "Plots", "Tap the planks at the bottom right, then Building and Plot. Tap every spot where you want one."],
	["icons/seeds.png", "Crops", "Tap a plot to plow it, and again to pick a seed. Tap or swipe more plots to plant them too, then tap Done. Tap ripe crops to harvest."],
	["sprites/tools/watering_can.png", "Faster crops", "Tap a growing crop to water it, once each. A well beside it helps as well. So does Zomb-Gro. Richer soil brings extra crops."],
	["sprites/hud/coin.png", "Gold", "Your harvest goes to the barn. Tap the barn to sell it, or to make it bigger. Matching crops side by side pay 10% more."],
	["icons/store.png", "Shop and Store", "The shop on your farm sells seeds and buildings. The Store at the top right has boosters."],
	["sprites/hud/star.png", "Levels", "Harvests, orders and invasions give XP. Every second level brings something new. Tap the star to see what."],
	["sprites/buildings/order_board.png", "Orders", "Neighbors pay extra for what they order on the board.", &"order_board"],
	["sprites/buildings/kitchen.png", "Dishes", "A kitchen turns crops into dishes that sell for much more.", &"kitchen"],
	["icons/closet.png", "Hats and clothes", "Dress up your farmer in the Closet. Plant a crop for the first time to win its hat. Everything else costs gold or brains."],
	["icons/zombies.png", "Zombies", "Buy a grave, tap it and bury someone. A zombie can feed on crops before an invasion, or do a job on your farm. Tap it under Zombies.", &"grave"],
	["sprites/zombies/portrait_shambo.png", "Zombie jobs", "Every kind of zombie has a job of its own. Shambo harvests. Drizzle waters. Pip plants. Mort tends the graves. Brutus plows. The Farmhand plows, plants and harvests. Sprig feeds your crops.", &"grave"],
	["sprites/zombies/mixed/shambo/carrot_idle.webp", "Changed zombies", "Plant a crop right beside a grave, so that both share an edge. Then bury someone while it still stands there. It has a 1 in 5 chance to change the zombie. Every crop does something else, such as making it faster or tougher, and later crops make stronger zombies. The Zompedia collects them. Find all 19 changes of one kind to win 50 brains and its marble statue, which you place for free under Building.", &"grave"],
	["sprites/terrain/grave_plot_fresh.png", "Room for zombies", "The barn decides how many zombies you can have, and your land how many of each kind. More land makes room for more. Only Farmhands depend on your level: one at level 18, and five at level 100.", &"grave"],
	["icons/invasion.png", "Invasions", "Send at least 3 zombies to a neighbor. Each one uses 5 energy, which comes back over time. Beaten zombies come back after a rest.", &"grave"],
	["sprites/hud/reward_chest.png", "Errands", "Zombies who have nothing to do can leave for 8 hours and bring back gold, seeds or something rare.", &"errands"],
	["sprites/pets/dog_sit.png", "Pets", "The dog gives your zombies more health, and the cat makes guards hit weaker. Your shop has a house for each. Place it, and the pet moves in. Tap a pet or its house to train it with gold, or to switch on that it fights in invasions. At level 5 and 10 its house gets a better look.", &"dog_house"],
	["sprites/ui/raid.png", "Raids", "Neighbors come to get their gold back. Your zombies chase them off. It costs no energy, and you can lose nothing.", 16],
	["sprites/hud/brain.png", "Brains", "They are rare. Win invasions, reach goals and gain levels to get them."],
	["icons/goals.png", "Goals", "Goals, daily challenges and the event of the week pay gold and brains. Collect them under Goals."],
	["sprites/hud/reward_land.png", "Better for good", "Under Upgrade you buy more land, and everything else that makes your farm better for good. The forest makes room for new land."],
	["sprites/hud/edit.png", "Move things", "Tap the pencil under the Store, then what you want to move, rotate or delete."],
	["sprites/hud/harvest_moon.png", "Prestige", "Begin again at level 1 for harvest moons, which make every later farm better for good. Your badge, your title and your moon monument show how often you did it.", &"prestige"],
	["icons/roadmap.png", "Roadmap", "Tap the planks and then Roadmap to see what comes to the game next."],
	["", "Seasons", "The round clock at the top left shows the season. Crops grow faster in their own season and sell for more in the one across the clock. Tap the clock to see which."],
]


var _parts_list := VBoxContainer.new()
var _list := ScrollContainer.new()
var _steps := StepsPanel.new()


func _init() -> void:
	super("How to play")
	_parts_list.add_theme_constant_override("separation", 12)
	_list.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_list.scroll_deadzone = 20
	_list.mouse_filter = MOUSE_FILTER_PASS
	_list.add_child(_parts_list)
	rows.add_child(_list)
	add_child(_steps)


## The parts that the player's level has opened.
static func parts(level: int) -> Array:
	return PARTS.filter(func(part: Array) -> bool: return part.size() < 4 or not Secret.is_hidden(part[3], level))


func popup() -> void:
	for old in _parts_list.get_children():
		_parts_list.remove_child(old)
		old.queue_free()
	var shown := parts(Rewards.level)
	for part: Array in shown:
		_parts_list.add_child(_make_part(part[0], part[1], Secret.known(part[2], Rewards.level)))
	_parts_list.add_child(HudStyle.paragraph("Drag with one finger to look around, and spread two fingers to zoom in.", 30, WIDTH))
	if shown.size() < PARTS.size():
		_parts_list.add_child(HudStyle.paragraph("More pages appear here as you reach higher levels.", 30, WIDTH))
	super()


## It scrolls inside of the window on a phone held upright, and with it on its side.
func _fit_height() -> void:
	if is_inside_tree():
		var needed := _parts_list.get_combined_minimum_size()
		_list.custom_minimum_size = Vector2(needed.x + 24.0, needed.y if Shape.is_wide(self) else minf(needed.y, get_viewport_rect().size.y - AROUND))
	super()


func _make_part(picture: String, title: String, text: String) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size.x = WIDTH
	card.mouse_filter = MOUSE_FILTER_PASS
	var style := HudStyle.box(HudStyle.PANEL, HudStyle.BORDER, 5)
	style.set_content_margin_all(12)
	style.content_margin_left = 24
	card.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	card.add_child(row)
	if picture.is_empty():
		var clock := SeasonDial.new(PICTURE_SIZE.x)
		clock.mouse_filter = MOUSE_FILTER_IGNORE
		row.add_child(clock)
	else:
		row.add_child(HudStyle.picture(load("res://assets/" + picture), PICTURE_SIZE))
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 0)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(words)
	var heading := HudStyle.label(title, 36)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	words.add_child(heading)
	var lines := HudStyle.paragraph(text, 28, WIDTH - PICTURE_SIZE.x - 80.0)
	lines.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	words.add_child(lines)
	var steps := HudStyle.button("Step by step", STEPS_BUTTON, 28)
	steps.size_flags_horizontal = SIZE_SHRINK_END
	steps.mouse_filter = MOUSE_FILTER_PASS
	steps.pressed.connect(_steps.open.bind(title))
	words.add_child(steps)
	return card
