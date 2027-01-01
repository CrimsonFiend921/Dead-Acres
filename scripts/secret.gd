class_name Secret
extends RefCounted
## What the player's level hasn't opened yet is a surprise. Everywhere it is only a dark shape in
## a chained box: no name, no level, no price, and nothing to tap. Texts leave it out as well.

## Turns a picture into a shape of one color.
const SHAPE := Color(0, 0, 0, 0.8)
const LOCK := preload("res://assets/sprites/ui/lock.png")
## Parts of How to play that are about something a level opens. They are left out until then.
## By what opens it, or the level.
const SENTENCES: Dictionary[String, Variant] = {
	"A well beside it helps as well.": &"well",
	"So does Zomb-Gro.": &"zomb_gro",
	"Richer soil brings extra crops.": &"rich_soil",
	"The shop sells Zomb-Gro. Tap the bag over the crop to use one.": &"zomb_gro",
	"Buy a well in the shop and place it beside your plots, so that they grow faster.": &"well",
	"Drizzle waters.": &"drizzle", "Pip plants.": &"pip", "Mort tends the graves.": &"mort", "Brutus plows.": &"brutus",
	"The Farmhand plows, plants and harvests.": &"farmhand", "Sprig feeds your crops.": &"sprig",
	"Only Farmhands depend on your level: one at level 18, and five at level 100.": &"farmhand",
	"Farmhands depend on your level: one at level 18, and one more at levels 38, 58, 78 and 100. Each one you have makes the next cost 250 gold more.": &"farmhand",
	"A greenhouse grows seasonal crops all year.": &"greenhouse",
	"A brain also wakes a knocked out zombie. Tap it under Zombies.": &"grave",
}


## `what` is a name in Unlocks or a level. Nothing at all is never hidden.
static func is_hidden(what: Variant, level: int) -> bool:
	return not Unlocks.has(level, what) if what is int else Unlocks.level_of(what) > level


## The text without what is still a secret at this level.
static func known(text: String, level: int) -> String:
	for sentence in SENTENCES:
		if text.contains(sentence) and is_hidden(SENTENCES[sentence], level):
			text = text.replace(sentence, "").replace("  ", " ").strip_edges()
	return text


## A chained box with a dark shape in it. `texture` is a picture, or a Callable that gives one.
static func box(texture: Variant, size: Vector2) -> Control:
	var chained := PanelContainer.new()
	chained.custom_minimum_size = size
	chained.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chained.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chained.add_theme_stylebox_override("panel", Stall.box(&"card_locked", size.x * 0.13, size.y * 0.13))
	chained.add_child(shape(texture, size * 0.7))
	return chained


static func shape(texture: Variant, size: Vector2) -> TextureRect:
	var picture := HudStyle.picture(texture, size)
	picture.modulate = SHAPE
	return picture


## A whole row of a list, with a chained box for everything in it and a lock at its end.
static func row(textures: Array, size: Vector2) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = size
	card.add_theme_stylebox_override("panel", Stall.box(&"slip_off", 22.0, 8.0))
	var parts := HBoxContainer.new()
	parts.add_theme_constant_override("separation", 10)
	card.add_child(parts)
	for texture: Variant in textures:
		parts.add_child(box(texture, Vector2.ONE * (size.y - 22.0)))
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parts.add_child(gap)
	parts.add_child(HudStyle.picture(LOCK, Vector2(56, 70)))
	return card
