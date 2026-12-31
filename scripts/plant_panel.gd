class_name PlantPanel
extends Dialog
## One crop up close: what it needs, and what it gives. Opened from the Plants tab of the Zompedia.

const WIDTH := 840.0
const LABEL_WIDTH := 270.0
const PICTURE_SIZE := Vector2(220, 170)
const TEXT_SIZE := 30
## For the crops the shop always sells, by the season they grow best in.
const BEST: Dictionary[StringName, String] = {
	&"spring": "All year. 25% faster in spring, and sells for 20% more in the other seasons.",
	&"summer": "All year. 25% faster in summer, and sells for 20% more in the other seasons.",
	&"autumn": "All year. 25% faster in autumn, and sells for 20% more in the other seasons.",
	&"winter": "All year. 25% faster in winter, and sells for 20% more in the other seasons.",
}
## For the four crops of one season.
const ONLY: Dictionary[StringName, String] = {
	&"spring": "Seeds are sold only in spring.", &"summer": "Seeds are sold only in summer.",
	&"autumn": "Seeds are sold only in autumn.", &"winter": "Seeds are sold only in winter.",
}

var _picture := HudStyle.picture(null, PICTURE_SIZE)
var _needs := _make_list("What it needs")
var _gives := _make_list("What it gives")


func _init() -> void:
	super()
	rows.add_child(_picture)
	rows.add_child(_needs.get_parent())
	rows.add_child(_gives.get_parent())


func open(id: StringName, records: Records, outfit: Outfit, level: int) -> void:
	set_title(Farm.CROPS[id])
	_picture.texture = Sprites.crop(id)
	_fill(_needs, needs(id, level))
	_fill(_gives, gives(id, records, outfit))
	popup()


## Lines of a name and what goes with it.
static func needs(id: StringName, level: int) -> Array[Array]:
	var from := Unlocks.level_of(id)
	var lines: Array[Array] = [["Level", "From the start" if from <= 1 else "Level %d" % from if from > level else "Level %d, reached" % from]]
	var seeds := "Free"
	if Prices.RARE.has(id):
		seeds = "Not for sale. Any harvest can hide one."
	elif id != Prices.FREE_SEED:
		seeds = "%s gold for %d" % [HudStyle.number(Prices.in_store(id)), Prices.pack_size(id)]
	lines.append(["Seeds", seeds])
	lines.append(["Season", ONLY[Seasons.of(id)] if Seasons.CROPS.values().has(id) else BEST[Seasons.of(id)]])
	lines.append(["Time to ripen", PlotSign.brief_time(int(Farm.GROW_SECONDS[id]))])
	return lines


static func gives(id: StringName, records: Records, outfit: Outfit) -> Array[Array]:
	var harvest := "%s gold when sold, and %d XP" % [HudStyle.number(Prices.CROPS[id]), Experience.CROPS[id]]
	if Prices.RARE.has(id):
		harvest += "\nIt has a brain in it."
	var lines: Array[Array] = [["Each harvest", harvest]]
	var stars := Mastery.stars(id, records)
	var mastery := "%d of %d stars" % [stars, Mastery.NEEDS.size()]
	if stars < Mastery.NEEDS.size():
		mastery += "\nNext star after %s more harvests" % HudStyle.number(Mastery.needs(id, stars + 1) - records.crop_count(id))
	lines.append(["Mastery", mastery])
	var change := ZombieTypes.MUTATIONS[id]
	lines.append(["Beside a grave", "%s\n%s%s" % [change["title"], change["text"], "\n" + change["job"] if change.has("job") else ""]])
	lines.append(["Fed to a zombie", "%s\nIn its next invasion" % ZombieTypes.MEALS[id]["text"]])
	var dishes := Recipes.ALL.keys().filter(func(dish: StringName) -> bool: return Recipes.ALL[dish]["wants"].has(id)).map(Recipes.title)
	if not dishes.is_empty():
		lines.append(["Dishes", "\n".join(dishes)])
	lines.append(["Farmer hat", "It's yours" if outfit.owns(Outfit.crop_hat(id)) else "Plant it once to win it"])
	return lines


static func _make_list(title: String) -> VBoxContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size.x = WIDTH
	var style := HudStyle.box(HudStyle.PANEL, HudStyle.BORDER, 5)
	style.set_content_margin_all(20)
	style.content_margin_left = 34
	card.add_theme_stylebox_override("panel", style)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	list.add_child(HudStyle.label(title, 38))
	card.add_child(list)
	return list


func _fill(list: VBoxContainer, lines: Array[Array]) -> void:
	# The first one is the title.
	for old in list.get_children().slice(1):
		list.remove_child(old)
		old.queue_free()
	for line in lines:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		list.add_child(row)
		for index in 2:
			var words := HudStyle.paragraph(line[index], TEXT_SIZE, LABEL_WIDTH if index == 0 else WIDTH - LABEL_WIDTH - 60.0)
			words.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			words.size_flags_vertical = SIZE_FILL
			if index == 0:
				words.add_theme_color_override("font_color", HudStyle.BORDER.darkened(0.25))
			row.add_child(words)
