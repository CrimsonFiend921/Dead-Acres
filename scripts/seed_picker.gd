class_name SeedPicker
extends GridContainer
## The seed cards in the bottom menu. One seed is always selected.

signal seed_selected(crop_id: StringName)

const GAP := 18

var selected: StringName


## `crops` maps a crop id to its display name.
func setup(crops: Dictionary[StringName, String]) -> void:
	columns = 3
	add_theme_constant_override("h_separation", GAP)
	add_theme_constant_override("v_separation", GAP)
	var group := ButtonGroup.new()
	for id in crops:
		var card := PictureCard.new(crops[id], packet(id))
		card.toggle_mode = true
		card.button_group = group
		card.pressed.connect(func() -> void:
			selected = id
			seed_selected.emit(id))
		add_child(card)
		if selected.is_empty():
			selected = id
			card.set_pressed_no_signal(true)


static func packet(crop_id: StringName) -> Texture2D:
	return Sprites.crop_stages(crop_id)[Plot.Stage.SEED_PACKET]
