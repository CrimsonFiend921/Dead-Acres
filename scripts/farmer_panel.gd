class_name FarmerPanel
extends Dialog
## Asks who the farmer is, once for every farm.

signal chosen(person: StringName)


func _init() -> void:
	super("Who runs this farm?", "Later")
	var choice := FarmerChoice.new(Vector2(370, 560))
	rows.add_child(choice)
	rows.add_child(HudStyle.paragraph("You can switch any time in Settings.", 32, 700.0))
	choice.chosen.connect(func(person: StringName) -> void:
		chosen.emit(person)
		dismiss())
