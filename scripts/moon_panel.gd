class_name MoonPanel
extends Dialog
## The gifts that the harvest moons bring to the new farm. The player chooses them one by one.

signal chosen(gifts: Array[StringName])

const CARD_SIZE := Vector2(820, 170)
const PICTURES: Dictionary[StringName, Texture2D] = {
	Prestige.GOLD: preload("res://assets/sprites/hud/reward_gold.png"),
	Prestige.GROWTH: preload("res://assets/sprites/hud/reward_growth.png"),
	Prestige.STRENGTH: preload("res://assets/sprites/hud/reward_strength.png"),
}

var _text := HudStyle.paragraph("", 34, CARD_SIZE.x)
var _records: Records
## The gifts chosen so far, and how many there are to choose.
var _gifts: Array[StringName] = []
var _count := 1
var _cards: Dictionary[StringName, Button] = {}
var _counts: Dictionary[StringName, StarRow] = {}


func _init() -> void:
	super("A gift from the moon")
	rows.add_child(HudStyle.picture(Prestige.PICTURE, Vector2(CARD_SIZE.x, 200)))
	rows.add_child(_text)
	for gift in Prestige.GIFTS:
		rows.add_child(_make_card(gift))


func open(records: Records, count := 1) -> void:
	_records = records
	_count = mini(count, Prestige.GIFTS.keys().reduce(func(sum: int, gift: StringName) -> int: return sum + maxi(0, Prestige.MOST_GIFTS - records.count(gift)), 0))
	_gifts = []
	_show()
	popup()


func _show() -> void:
	_text.text = "Choose one. It stays for good, on this new farm and all that follow." if _count == 1 \
		else "Choose %d gifts. They stay for good, on this new farm and all that follow." % _count if _gifts.is_empty() else "Gifts left to choose: %d" % (_count - _gifts.size())
	for gift in _cards:
		var stars := _records.count(gift) + _gifts.count(gift)
		_counts[gift].stars = mini(stars, Prestige.MOST_GIFTS)
		_cards[gift].disabled = stars >= Prestige.MOST_GIFTS


func _choose(gift: StringName) -> void:
	_gifts.append(gift)
	_show()
	if _gifts.size() == _count or _cards.values().all(func(card: Button) -> bool: return card.disabled):
		chosen.emit(_gifts)


func _make_card(gift: StringName) -> Button:
	var about := Prestige.GIFTS[gift]
	var card := HudStyle.button("", CARD_SIZE, 34, HudStyle.CARD)
	card.name = about["title"]
	card.pressed.connect(_choose.bind(gift))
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
	_counts[gift].most = Prestige.MOST_GIFTS
	words.add_child(_counts[gift])
	return card
