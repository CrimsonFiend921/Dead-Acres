class_name BarnPanel
extends Dialog
## Shows what the barn holds, sells it, and upgrades the barn.

signal sold(crop_id: StringName, amount: int)
signal sold_everything
signal upgrade_pressed

const ICON_SIZE := Vector2(92, 92)
const NAME_WIDTH := 220.0
## Crops up to this level show from the start, as something to look forward to.
const ALWAYS_SHOWN := 10
const SELL_SIZE := Vector2(170, 84)

var _count := HudStyle.label("", 40)
var _rows: Dictionary[StringName, Dictionary] = {}
var _sell_everything := HudStyle.button("", Vector2(0, 104), 42)
var _upgrade := HudStyle.button("", Vector2(0, 92), 34, HudStyle.SELECTED)


## `crops` maps a crop id to its display name.
func setup(crops: Dictionary[StringName, String]) -> void:
	rows.add_theme_constant_override("separation", 16)
	rows.add_child(_count)
	for id in crops:
		rows.add_child(_make_row(id, crops[id]))
	_sell_everything.pressed.connect(sold_everything.emit)
	rows.add_child(_sell_everything)
	_upgrade.pressed.connect(upgrade_pressed.emit)
	rows.add_child(_upgrade)


func open(barn: Barn, gold: int, kept: Dictionary[StringName, int], level: int) -> void:
	refresh(barn, gold, kept, level)
	popup()


## `kept` holds the crops that Sell everything leaves for the order board.
func refresh(barn: Barn, gold: int, kept: Dictionary[StringName, int], level: int) -> void:
	set_title(barn.title())
	_count.text = "%d / %d crops stored" % [barn.stored(), barn.capacity()]
	for id in _rows:
		var amount: int = barn.crops.get(id, 0)
		var row := _rows[id]
		row["row"].visible = amount > 0 or Seasons.sells(id) and Unlocks.level_of(id) <= maxi(level, ALWAYS_SHOWN)
		row["amount"].text = "x%d" % amount
		row["about"].modulate.a = 1.0 if amount > 0 else 0.4
		row["one"].disabled = amount == 0
		row["all"].disabled = amount == 0
	var worth := barn.worth(kept)
	var keeps_some := worth < barn.worth()
	_sell_everything.disabled = worth == 0
	if worth > 0:
		_sell_everything.text = ("Sell all but orders for %d gold" if keeps_some else "Sell everything for %d gold") % worth
	else:
		_sell_everything.text = "The rest is for orders" if keeps_some else "Nothing to sell yet"
	_upgrade.visible = barn.can_upgrade()
	if barn.can_upgrade():
		var next: Dictionary = Barn.LEVELS[barn.level + 1]
		_upgrade.text = "%s (%d crops, %d zombies): %d gold" % [
			next["title"], next["capacity"], next["army"], next["price"]]
		_upgrade.disabled = gold < next["price"]
		if Unlocks.level_of_barn(barn.level + 1) > level:
			_upgrade.text = "%s: from level %d" % [next["title"], Unlocks.level_of_barn(barn.level + 1)]
			_upgrade.disabled = true


func _make_row(id: StringName, crop_name: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	var about := HBoxContainer.new()
	about.add_theme_constant_override("separation", 18)
	about.add_child(HudStyle.picture(Sprites.crop_stages(id)[Plot.Stage.HARVESTED], ICON_SIZE))
	var words := VBoxContainer.new()
	words.custom_minimum_size.x = NAME_WIDTH
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 0)
	var title := HudStyle.label(crop_name, 38)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	words.add_child(title)
	var price := HBoxContainer.new()
	price.add_child(HudStyle.coin(34))
	price.add_child(HudStyle.label("%d each" % Prices.CROPS[id], 30))
	words.add_child(price)
	about.add_child(words)
	var amount := HudStyle.label("", 44)
	amount.custom_minimum_size.x = 110
	about.add_child(amount)
	row.add_child(about)
	var one := HudStyle.button("Sell 1", SELL_SIZE, 36)
	one.pressed.connect(sold.emit.bind(id, 1))
	row.add_child(one)
	var all := HudStyle.button("Sell all", SELL_SIZE, 36)
	all.pressed.connect(func() -> void: sold.emit(id, Barn.ALL))
	row.add_child(all)
	_rows[id] = {"row": row, "about": about, "amount": amount, "one": one, "all": all}
	return row
