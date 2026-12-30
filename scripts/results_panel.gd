class_name ResultsPanel
extends Dialog
## What an invasion brought home, and how every zombie did.

const TEXT_WIDTH := 820.0
const PORTRAIT_SIZE := Vector2(84, 84)
const COLUMNS := 2

var _news := HudStyle.paragraph("", 36, TEXT_WIDTH)
var _grid := GridContainer.new()


func _init() -> void:
	super("", "Back to the farm")
	rows.add_child(_news)
	_grid.columns = COLUMNS
	_grid.size_flags_horizontal = SIZE_SHRINK_CENTER
	_grid.add_theme_constant_override("h_separation", 24)
	_grid.add_theme_constant_override("v_separation", 14)
	rows.add_child(_grid)


func open(title: String, news: String, line: Array[Zombie], fighters: Array[Fighter], promoted: Array[Zombie], is_won := true) -> void:
	set_look(&"victory" if is_won else &"defeat")
	set_title(title)
	_news.text = news
	for old in _grid.get_children():
		old.queue_free()
	var best := 0.0
	for fighter in fighters:
		best = maxf(best, fighter.dealt)
	for index in line.size():
		# They went in one by one, so the last ones may not have had their turn.
		var fighter: Fighter = fighters[index] if index < fighters.size() else null
		_grid.add_child(_make_row(line[index], fighter,
			fighter != null and best > 0.0 and fighter.dealt == best, line[index] in promoted))
	popup()


## What a zombie did, without rubbing it in.
static func deeds(fighter: Fighter) -> String:
	if fighter == null:
		return "Cheered the others on"
	var damage := roundi(fighter.dealt)
	if fighter.is_down:
		return "%d damage, knocked out" % damage if damage > 0 else "Knocked out, but brave"
	return "%d damage" % damage if damage > 0 else "Kept them busy"


func _make_row(zombie: Zombie, fighter: Fighter, is_best: bool, is_promoted: bool) -> Control:
	var row := HBoxContainer.new()
	row.custom_minimum_size.x = (TEXT_WIDTH - 24) / COLUMNS
	row.add_theme_constant_override("separation", 14)
	var portrait := HudStyle.picture(ZombieTypes.portrait(zombie.type), PORTRAIT_SIZE)
	portrait.modulate = ZombieSlot.OUT_TINT if fighter and fighter.is_down else Color.WHITE
	row.add_child(portrait)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 0)
	for text: String in [
			zombie.title() + (" - best!" if is_best else ""), deeds(fighter)]:
		var label := HudStyle.label(text, 28 if words.get_child_count() == 0 else 25)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		words.add_child(label)
	if is_promoted:
		var stars := StarRow.new(24)
		stars.stars = zombie.rank()
		stars.custom_minimum_size.x = stars.stars * 24
		stars.size_flags_horizontal = SIZE_SHRINK_BEGIN
		words.add_child(stars)
	row.add_child(words)
	return row
