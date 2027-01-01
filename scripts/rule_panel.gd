class_name RulePanel
extends Dialog
## Whether the new farm gets a rule that makes it harder, for twice as many gifts.

## Empty for none.
signal chosen(rule: StringName)

const CARD_SIZE := Vector2(820, 150)


func _init() -> void:
	super("A rule for your new farm?", "Close", &"small")
	rows.add_child(HudStyle.paragraph("With a rule every moon brings two gifts instead of one. It lasts as long as that farm.", 34, CARD_SIZE.x))
	for id in FarmRules.ALL:
		rows.add_child(_make_card(id, FarmRules.ALL[id]["title"], FarmRules.ALL[id]["text"], HudStyle.CARD))
	rows.add_child(_make_card(&"", "No rule", "One gift for each moon, and everything as usual", HudStyle.PANEL))


func _make_card(id: StringName, title: String, text: String, color: Color) -> Button:
	var card := HudStyle.button("%s\n%s" % [title, text], CARD_SIZE, 34, color)
	card.name = title
	card.pressed.connect(chosen.emit.bind(id))
	return card
