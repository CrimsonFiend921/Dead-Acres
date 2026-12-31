class_name RoadmapPanel
extends Dialog
## What is planned for the game, to scroll through: a large picture for every update, with a
## poster under it that names its new feature. Upright the next one is below, and on a phone on its
## side to the right. There are no dates, because plans change.
##
## When an update is out, its stop becomes DONE and the one after it NEXT. Every stop has a
## picture of 1280 x 960 with its id as the name in assets/roadmap/, and may say with "top" how
## much of it is cut off above on a phone on its side.

enum When { DONE, NEXT, LATER }

const STOPS: Array[Dictionary] = [
	{"id": &"the_farm_opens", "top": 0.24, "when": When.DONE, "title": "The farm opens!",
		"feature": "Growing crops, raising zombies and invading the neighbors", "text": "This is the farm you are playing now."},
	{"id": &"undead_barnyard", "when": When.NEXT, "title": "Undead Barnyard",
		"feature": "Farm animals: chickens, cows, pigs and sheep", "text": "They eat your crops and give you eggs, milk and more to sell or cook.", "also": RECIPES},
	{"id": &"pretty_paths", "when": When.LATER, "title": "Pretty Paths",
		"feature": "Paths of dirt, stone and old bones", "text": "Lay them across your grass and make yours the proudest farm around."},
	{"id": &"haunted_orchard", "when": When.LATER, "title": "Haunted Orchard",
		"feature": "Fruit trees and beehives", "text": "The trees bear fruit again and again, and hives beside flowers make more honey.", "also": CROPS},
	{"id": &"ghostly_pond", "top": 0.15, "when": When.LATER, "title": "Ghostly Pond",
		"feature": "Fishing in your own pond", "text": "Which ghost fish bite depends on the season, the weather and the time of day.", "also": RECIPES},
	{"id": &"midnight_market", "when": When.LATER, "title": "Midnight Market",
		"feature": "A ghost trader who visits one night a week", "text": "The ghost wants no gold, only eggs, honey and fish, and trades them for rare things.", "also": CROPS},
	{"id": &"frostbite_peak", "top": 0.25, "when": When.LATER, "title": "Frostbite Peak",
		"feature": "A fifth neighbor to invade, high up in the snow", "text": "Climb up, beat a new boss and bring home a new kind of zombie.", "also": CROPS},
]
## What every update brings besides its feature.
const EXTRAS: Array[String] = [
	"• 2+ NEW Player & Pet Costumes",
	"• NEW Farm decoration and items",
]
## What only some of them bring, see "also" of a stop.
const CROPS := "• Fresh NEW crops and Zombies"
const RECIPES := "• NEW craftable recipes"
const BADGES: Dictionary[When, String] = {When.DONE: "Out now", When.NEXT: "Coming next", When.LATER: "Later"}
const COLORS: Dictionary[When, Color] = {When.DONE: Color("6f9a35"), When.NEXT: Color("d9731c"), When.LATER: Color("966e46")}
const FEATURE := Color("6f9a35")
const WIDTH := 860.0
const FRAME := 14.0
## On a phone on its side a picture and its poster fit the height together, so the picture is
## smaller and cut a little at the top and bottom.
const SIDE_WIDTH := 720.0
const TALL := 0.75
const SIDE_TALL := 0.53
## The width of the label before the feature there.
const SIDE_LABEL := 180.0
## The badge sticks out of the picture at the top.
const BADGE_OUT := 30.0
## The poster hangs this far under its picture, on two ropes.
const ROPE := 26
const BETWEEN := 44
## What the sign, the button and the edges take of an upright screen.
const AROUND := 620.0
## What the window and some of the farm beside it take of the width of a phone on its side.
const SIDE_AROUND := 420.0
const OUTLINE := Color("2b1a0e")
const WOOD := Color("6d4425")
const STRAW := Color("d9a94e")

var _stops := BoxContainer.new()
var _list := ScrollContainer.new()
var _frames: Array[Control] = []
var _is_wide := false
var _width := WIDTH


func _init() -> void:
	super("Roadmap")
	_stops.add_theme_constant_override("separation", BETWEEN)
	_list.scroll_deadzone = 20
	_list.mouse_filter = MOUSE_FILTER_PASS
	_list.add_child(_stops)
	rows.add_child(_list)
	_fill()


## Puts up the pictures and posters for the way the phone is held.
func _fill() -> void:
	for old in _stops.get_children():
		_stops.remove_child(old)
		old.queue_free()
	_frames.clear()
	_width = SIDE_WIDTH if _is_wide else WIDTH
	_stops.vertical = not _is_wide
	_list.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if _is_wide else ScrollContainer.SCROLL_MODE_DISABLED
	_list.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED if _is_wide else ScrollContainer.SCROLL_MODE_AUTO
	_list.scroll_horizontal = 0
	_list.scroll_vertical = 0
	for stop in STOPS:
		_stops.add_child(_make_stop(stop))
	var note := HudStyle.paragraph("Plans can change. More will be added with the updates.", 30, 300.0 if _is_wide else WIDTH)
	note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_stops.add_child(note)


func open() -> void:
	_list.scroll_horizontal = 0
	_list.scroll_vertical = 0
	popup()


static func picture(id: StringName) -> Texture2D:
	return load("res://assets/roadmap/%s.webp" % id)


## The part of a picture that fits the frame, starting so low that its main things are whole.
static func _cut(stop: Dictionary, tall: float) -> Texture2D:
	var whole := picture(stop["id"])
	if tall >= TALL:
		return whole
	var part := AtlasTexture.new()
	part.atlas = whole
	var size := whole.get_size()
	part.region = Rect2(0.0, size.y * float(stop.get("top", 0.18)), size.x, size.x * tall)
	return part


func _fit_screen() -> void:
	if Shape.is_wide(self) != _is_wide:
		_is_wide = not _is_wide
		_fill()
	super()


## Upright it is as high as the screen allows, and sideways as wide.
func _fit_height() -> void:
	if is_inside_tree():
		var needed := _stops.get_combined_minimum_size()
		var screen := get_viewport_rect().size
		_list.custom_minimum_size = Vector2(minf(needed.x, screen.x - SIDE_AROUND), needed.y + 24.0) if _is_wide \
				else Vector2(needed.x + 24.0, minf(needed.y, screen.y - AROUND))
	super()


func _make_stop(stop: Dictionary) -> Control:
	var both := VBoxContainer.new()
	both.add_theme_constant_override("separation", ROPE)
	both.mouse_filter = MOUSE_FILTER_PASS
	both.add_child(_make_scene(stop))
	var poster := _make_poster(stop)
	both.add_child(poster)
	both.draw.connect(func() -> void:
		for x: float in [_width * 0.2, _width * 0.8]:
			var from := Vector2(x, poster.position.y - ROPE - 8.0)
			var to := Vector2(x, poster.position.y + 12.0)
			both.draw_line(from, to, OUTLINE, 16.0)
			both.draw_line(from, to, STRAW, 8.0))
	both.sort_children.connect(both.queue_redraw)
	return both


func _make_scene(stop: Dictionary) -> Control:
	var room := MarginContainer.new()
	room.add_theme_constant_override("margin_top", int(BADGE_OUT))
	room.mouse_filter = MOUSE_FILTER_PASS
	var frame := PanelContainer.new()
	var wood := HudStyle.flat(WOOD, OUTLINE, 5)
	wood.set_corner_radius_all(18)
	wood.set_content_margin_all(FRAME)
	frame.add_theme_stylebox_override("panel", wood)
	frame.mouse_filter = MOUSE_FILTER_PASS
	var tall := SIDE_TALL if _is_wide else TALL
	var scene := HudStyle.picture(_cut.bind(stop, tall), Vector2(1.0, tall) * (_width - 2.0 * FRAME))
	scene.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	frame.add_child(scene)
	room.add_child(frame)
	_frames.append(frame)
	var badge := HudStyle.label(BADGES[stop["when"]], 38)
	HudStyle.outline(badge, 10)
	var board := HudStyle.flat(COLORS[stop["when"]], OUTLINE, 5)
	board.set_corner_radius_all(14)
	board.content_margin_left = 30
	board.content_margin_right = 30
	board.content_margin_top = 6
	board.content_margin_bottom = 6
	badge.add_theme_stylebox_override("normal", board)
	# On top of the frame, outside of its layout.
	var holder := Control.new()
	holder.mouse_filter = MOUSE_FILTER_IGNORE
	holder.add_child(badge)
	badge.set_anchors_and_offsets_preset(PRESET_CENTER_TOP)
	badge.grow_horizontal = GROW_DIRECTION_BOTH
	badge.position.y = -BADGE_OUT
	room.add_child(holder)
	return room


func _make_poster(stop: Dictionary) -> Control:
	var poster := PanelContainer.new()
	poster.mouse_filter = MOUSE_FILTER_PASS
	poster.add_theme_stylebox_override("panel", Stall.box(&"note", 44.0 if _is_wide else 60.0, 22.0 if _is_wide else 40.0))
	var room := _width - (88.0 if _is_wide else 120.0)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 6 if _is_wide else 12)
	poster.add_child(lines)
	lines.add_child(HudStyle.paragraph(stop["title"], 38 if _is_wide else 54, room))
	lines.add_child(_make_feature(stop["feature"], room))
	var is_out_since_the_start: bool = stop["id"] == &"the_farm_opens"
	# Sideways there is no room for both the text and the list.
	if not _is_wide or is_out_since_the_start:
		lines.add_child(HudStyle.paragraph(stop["text"], 26 if _is_wide else 34, room))
	if not is_out_since_the_start:
		lines.add_child(_make_extras(stop))
	return poster


## The list of what the update brings besides its feature.
func _make_extras(stop: Dictionary) -> Control:
	var list := VBoxContainer.new()
	list.mouse_filter = MOUSE_FILTER_PASS
	list.add_theme_constant_override("separation", 0 if _is_wide else 4)
	list.size_flags_horizontal = SIZE_SHRINK_CENTER
	var extras := EXTRAS.duplicate()
	if stop.has("also"):
		extras.append(stop["also"])
	for extra in extras:
		var line := HudStyle.label(extra, 28 if _is_wide else 38)
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		list.add_child(line)
	return list


## What the update adds to the game: a colored label and the feature's name under it, or beside
## it on a phone on its side.
func _make_feature(feature: String, room: float) -> Control:
	var both := BoxContainer.new()
	both.vertical = not _is_wide
	both.mouse_filter = MOUSE_FILTER_PASS
	both.add_theme_constant_override("separation", 14 if _is_wide else 4)
	var tag := _make_label("New feature", FEATURE)
	tag.size_flags_horizontal = SIZE_SHRINK_CENTER
	tag.size_flags_vertical = SIZE_SHRINK_CENTER
	both.add_child(tag)
	var text := HudStyle.paragraph(feature, 29 if _is_wide else 42, room - SIDE_LABEL - 14.0 if _is_wide else room)
	if _is_wide:
		tag.custom_minimum_size.x = SIDE_LABEL
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	both.add_child(text)
	return both


func _make_label(title: String, color: Color) -> Label:
	var tag := HudStyle.label(title, 24 if _is_wide else 32)
	HudStyle.outline(tag, 7)
	var back := HudStyle.flat(color, OUTLINE, 3)
	back.set_corner_radius_all(10)
	back.content_margin_left = 14
	back.content_margin_right = 14
	back.content_margin_top = 2
	back.content_margin_bottom = 2
	tag.add_theme_stylebox_override("normal", back)
	return tag
