class_name HowToPanel
extends Dialog
## How to play, on one page: a picture and a line or two for everything that matters.
## Opened from the settings.

const WIDTH := 860.0
const PICTURE_SIZE := Vector2(96, 96)
## A picture under assets/, a title and what to do. The season clock is drawn, so it has none.
const PARTS: Array[Array] = [
	["icons/building.png", "Plots", "Tap the planks at the bottom right, then Building and Plot. Tap every spot where you want one."],
	["icons/seeds.png", "Crops", "Tap a plot to plow it, and again to pick a seed. Tap or swipe more plots to plant them too, then tap Done. Tap ripe crops to harvest."],
	["sprites/hud/coin.png", "Gold", "Your harvest goes to the barn. Tap the barn to sell it."],
	["icons/store.png", "Shop and Store", "The shop on your farm sells seeds and buildings. The Store at the top right has boosters."],
	["sprites/hud/star.png", "Levels", "Harvests, orders and invasions give XP. Every second level brings something new. Tap the star to see what."],
	["icons/zombies.png", "Zombies", "Buy a grave, tap it and bury someone. Tap a zombie to feed it or give it a job."],
	["icons/invasion.png", "Invasions", "Send at least 3 zombies to a neighbor. Each one uses 5 energy, which comes back over time."],
	["sprites/hud/brain.png", "Brains", "They are rare. Win invasions, reach goals and gain levels to get them."],
	["sprites/hud/edit.png", "Move things", "Tap the pencil under the Store, then what you want to move, rotate or delete."],
	["", "Seasons", "The round clock at the top left shows the season. Crops grow faster in their own season and sell for more in the others. Tap the clock to see which."],
]


func _init() -> void:
	super("How to play")
	rows.add_theme_constant_override("separation", 12)
	for part in PARTS:
		rows.add_child(_make_part(part[0], part[1], part[2]))
	rows.add_child(HudStyle.paragraph("Drag with one finger to look around, and spread two fingers to zoom in.", 30, WIDTH))


func _make_part(picture: String, title: String, text: String) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size.x = WIDTH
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
	return card
