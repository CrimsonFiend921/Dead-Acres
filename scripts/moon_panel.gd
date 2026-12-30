class_name MoonPanel
extends Dialog
## The gift that a harvest moon brings to the new farm: the player chooses one.

signal chosen(gift: StringName)

const CARD_SIZE := Vector2(820, 170)
const PICTURES: Dictionary[StringName, Texture2D] = {
	NewFarm.GOLD: preload("res://assets/sprites/hud/reward_gold.png"),
	NewFarm.GROWTH: preload("res://assets/sprites/hud/reward_growth.png"),
	NewFarm.STRENGTH: preload("res://assets/sprites/hud/reward_strength.png"),
}

var _cards: Dictionary[StringName, Button] = {}
var _counts: Dictionary[StringName, StarRow] = {}


func _init() -> void:
	super("A gift from the moon")
	rows.add_child(HudStyle.picture(NewFarm.PICTURE, Vector2(CARD_SIZE.x, 200)))
	rows.add_child(HudStyle.paragraph("Choose one. It stays for good, on this new farm and all that follow.", 34, CARD_SIZE.x))
	for gift in NewFarm.GIFTS:
		rows.add_child(_make_card(gift))


func open(records: Records) -> void:
	for gift in _cards:
		_counts[gift].stars = mini(records.count(gift), NewFarm.MOST_GIFTS)
		_cards[gift].disabled = gift not in NewFarm.gifts_left(records)
	popup()


func _make_card(gift: StringName) -> Button:
	var about := NewFarm.GIFTS[gift]
	var card := HudStyle.button("", CARD_SIZE, 34, HudStyle.CARD)
	card.name = about["title"]
	card.pressed.connect(chosen.emit.bind(gift))
	_cards[gift] = card
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 16)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 20)
	card.add_child(row)
	row.add_child(HudStyle.picture(PICTURES[gift], Vector2(130, 130)))
	var words := VBoxContainer.new()
	words.size_flags_horizontal = SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(words)
	words.add_child(HudStyle.label(about["title"], 40))
	words.add_child(HudStyle.label(about["text"], 30))
	_counts[gift] = StarRow.new(34)
	_counts[gift].most = NewFarm.MOST_GIFTS
	words.add_child(_counts[gift])
	return card
