class_name ClosetPicker
extends CardTabs
## The Closet menu: clothes and tools for the farmer. A tap buys something, and
## puts on what the player owns.

signal pressed(id: StringName)

## Grey pictures, shown in the color of the clothes.
const PICTURES: Dictionary[StringName, Texture2D] = {
	&"hat": preload("res://assets/sprites/hats/farm_cap.png"),
	&"shirt": preload("res://assets/standins/clothes/shirt.svg"),
	&"overalls": preload("res://assets/standins/clothes/overalls.svg"),
	&"tool": preload("res://assets/standins/clothes/fork.svg"),
}

var _cards: Dictionary[StringName, PictureCard] = {}


func _init() -> void:
	super()
	peeks = true
	for kind in Outfit.KINDS:
		var cards: Array[PictureCard] = []
		var group := ButtonGroup.new()
		for id in Outfit.of_kind(kind):
			var about := Outfit.CLOTHES[id]
			var card := PictureCard.new(about["title"], about.get("art", about.get("picture", PICTURES[kind])))
			if about.has("color"):
				card.tint_picture(about["color"])
				card.paint_picture(Outfit.fabric(id, PICTURES[kind].get_width() / 7.0))
			card.toggle_mode = true
			card.button_group = group
			card.pressed.connect(pressed.emit.bind(id))
			_cards[id] = card
			cards.append(card)
		add_tab(Outfit.KINDS[kind], cards)


func refresh(outfit: Outfit) -> void:
	for id in _cards:
		var card := _cards[id]
		var about := Outfit.CLOTHES[id]
		card.visible = outfit.owns(id) or Holidays.sells(id)
		card.set_pressed_no_signal(outfit.is_worn(id))
		if outfit.is_worn(id):
			card.set_note("Wearing")
		elif outfit.owns(id):
			card.set_note("Wear it")
		elif about.has("gold"):
			card.set_price(about["gold"])
		else:
			card.set_note("%d brains" % about["brains"])
