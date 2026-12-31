class_name RoadmapPanel
extends Dialog
## What is planned for the game, to scroll through: a large picture for every update, with a
## poster under it that describes it. Upright the next one is below, and on a phone on its
## side to the right. There are no dates, because plans change.
##
## When an update is out, its stop becomes DONE and the one after it NEXT. Every stop has a
## picture of 1280 x 960 with its id as the name in assets/roadmap/.

enum When { DONE, NEXT, LATER }

const STOPS: Array[Dictionary] = [
	{"id": &"the_farm_opens", "when": When.DONE, "title": "The farm opens!", "text": "Grow crops, raise zombies and invade the neighbors. This is the farm you are playing now."},
	{"id": &"undead_barnyard", "when": When.NEXT, "title": "Undead Barnyard", "text": "Chickens, cows, pigs and sheep move in, and all of them are a little undead. They eat your crops and give you eggs, milk and more to sell or cook."},
	{"id": &"pretty_paths", "when": When.LATER, "title": "Pretty Paths", "text": "Lay paths of dirt, stone or old bones across your grass. New bridges, benches and garden arches make yours the proudest farm around."},
	{"id": &"haunted_orchard", "when": When.LATER, "title": "Haunted Orchard", "text": "Plant trees with grumpy faces that bear fruit again and again. Beehives beside your flowers fill up with honey, and your kitchen gets new dishes."},
	{"id": &"ghostly_pond", "when": When.LATER, "title": "Ghostly Pond", "text": "Dig a pond, bring a bone rod and wait for a bite. Which ghost fish come up depends on the season, the weather and the time of day."},
	{"id": &"midnight_market", "when": When.LATER, "title": "Midnight Market", "text": "One night a week, a ghost parks a wagon on your farm. It wants no gold, only eggs, honey and fish, and it trades them for rare things."},
	{"id": &"frostbite_peak", "when": When.LATER, "title": "Frostbite Peak", "text": "A new neighbor lives high up in the snow, and wants no visitors. Visit anyway, beat a new boss and bring home a new kind of zombie."},
]
const BADGES: Dictionary[When, String] = {When.DONE: "Out now", When.NEXT: "Coming next", When.LATER: "Later"}
const COLORS: Dictionary[When, Color] = {When.DONE: Color("6f9a35"), When.NEXT: Color("d9731c"), When.LATER: Color("966e46")}
const WIDTH := 860.0
const FRAME := 14.0
## On a phone on its side a picture and its poster fit the height together, so the picture is
## smaller and cut a little at the top and bottom.
const SIDE_WIDTH := 680.0
const TALL := 0.75
const SIDE_TALL := 0.64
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
	var scene := HudStyle.picture(picture.bind(stop["id"]), Vector2(1.0, SIDE_TALL if _is_wide else TALL) * (_width - 2.0 * FRAME))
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
	poster.add_theme_stylebox_override("panel", Stall.box(&"note", 50.0 if _is_wide else 60.0, 28.0 if _is_wide else 40.0))
	var room := _width - (100.0 if _is_wide else 120.0)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 8)
	poster.add_child(lines)
	lines.add_child(HudStyle.paragraph(stop["title"], 42 if _is_wide else 54, room))
	lines.add_child(HudStyle.paragraph(stop["text"], 27 if _is_wide else 34, room))
	return poster
