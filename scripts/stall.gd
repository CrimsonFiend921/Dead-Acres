class_name Stall
extends Control
## The old barn that every menu stands in, from Jon's art: a roof with a hanging sign, a
## wall, two posts and a row of stones, with a thing of its own for each menu. Its pieces also frame the windows and buttons, see HudStyle.

const ART: Dictionary[StringName, Texture2D] = {
	&"roof_wide": preload("res://assets/sprites/stall/roof_wide.png"),
	&"roof_tall": preload("res://assets/sprites/stall/roof_tall.png"),
	&"wall": preload("res://assets/sprites/stall/wall.png"),
	&"post_left": preload("res://assets/sprites/stall/post_left.png"),
	&"post_right": preload("res://assets/sprites/stall/post_right.png"),
	&"base": preload("res://assets/sprites/stall/base.png"),
	&"bracket": preload("res://assets/sprites/stall/bracket.png"),
	&"card": preload("res://assets/sprites/stall/card.png"),
	&"card_owned": preload("res://assets/sprites/stall/card_owned.png"),
	&"card_locked": preload("res://assets/sprites/stall/card_locked.png"),
	&"card_chosen": preload("res://assets/sprites/stall/card_chosen.png"),
	&"plate": preload("res://assets/sprites/stall/plate.png"),
	&"plate_owned": preload("res://assets/sprites/stall/plate_owned.png"),
	&"plate_locked": preload("res://assets/sprites/stall/plate_locked.png"),
	&"plate_chosen": preload("res://assets/sprites/stall/plate_chosen.png"),
	&"tab": preload("res://assets/sprites/stall/tab.png"),
	&"tab_open": preload("res://assets/sprites/stall/tab_open.png"),
	&"plank_light": preload("res://assets/sprites/stall/plank_light.png"),
	&"plank_light_plain": preload("res://assets/sprites/stall/plank_light_plain.png"),
	&"plank_gold": preload("res://assets/sprites/stall/plank_gold.png"),
	&"plank_gold_plain": preload("res://assets/sprites/stall/plank_gold_plain.png"),
	&"button_buy": preload("res://assets/sprites/stall/button_buy.png"),
	&"button_go_plain": preload("res://assets/sprites/stall/button_go_plain.png"),
	&"board": preload("res://assets/sprites/stall/board.png"),
	&"slip": preload("res://assets/sprites/stall/slip.png"),
	&"slip_off": preload("res://assets/sprites/stall/slip_off.png"),
	&"note": preload("res://assets/sprites/stall/note.png"),
	&"tile": preload("res://assets/sprites/stall/tile.png"),
	&"tile_today": preload("res://assets/sprites/stall/tile_today.png"),
	&"tile_past": preload("res://assets/sprites/stall/tile_past.png"),
	&"window_tall": preload("res://assets/sprites/stall/window_tall.png"),
	&"window_small": preload("res://assets/sprites/stall/window_small.png"),
	&"slot_empty": preload("res://assets/sprites/stall/slot_empty.png"),
	&"slot": preload("res://assets/sprites/stall/slot.png"),
	&"slot_chosen": preload("res://assets/sprites/stall/slot_chosen.png"),
	&"slot_out": preload("res://assets/sprites/stall/slot_out.png"),
	&"field": preload("res://assets/sprites/stall/field.png"),
	&"ribbon": preload("res://assets/sprites/stall/ribbon.png"),
	&"fill_green": preload("res://assets/sprites/stall/fill_green.png"),
	&"fill_orange": preload("res://assets/sprites/stall/fill_orange.png"),
	&"slip_gold": preload("res://assets/sprites/stall/slip_gold.png"),
	&"slip_light": preload("res://assets/sprites/stall/slip_light.png"),
	&"button": preload("res://assets/sprites/stall/button.png"),
	&"button_go": preload("res://assets/sprites/stall/button_go.png"),
	&"button_off": preload("res://assets/sprites/stall/button_off.png"),
}
## How much of a piece keeps its shape at each edge, while the middle stretches.
const EDGES: Dictionary[StringName, Vector2] = {
	&"tab": Vector2(26, 28), &"tab_open": Vector2(26, 28),
	&"plank_light": Vector2(32, 18), &"plank_gold": Vector2(32, 18), &"plank_light_plain": Vector2(20, 18), &"plank_gold_plain": Vector2(20, 18),
	&"button": Vector2(32, 18), &"button_go": Vector2(32, 18), &"button_off": Vector2(32, 18), &"button_go_plain": Vector2(20, 18),
	&"button_buy": Vector2(50, 60),
	&"board": Vector2(28, 28), &"slip": Vector2(20, 20), &"slip_gold": Vector2(20, 20), &"slip_light": Vector2(20, 20), &"slip_off": Vector2(20, 20), &"note": Vector2(40, 44),
	&"slot_empty": Vector2(18, 18), &"slot": Vector2(18, 18), &"slot_chosen": Vector2(18, 18), &"slot_out": Vector2(18, 18),
	&"field": Vector2(24, 22), &"fill_green": Vector2(18, 16), &"fill_orange": Vector2(18, 16),
	&"tile": Vector2(28, 28), &"tile_past": Vector2(28, 28), &"tile_today": Vector2(76, 76),
	&"window_tall": Vector2(78, 76), &"window_small": Vector2(92, 82),
}
## The eaves stick out over both sides of the screen on a phone held upright.
const OVERHANG := 50.0
## The crow sits above the roof, by this part of its picture. The beam under the roof ends
## at the next one, and the sign hangs down to the end.
const CROW_TALL := 0.18
const CROW_WIDE := 0.17
const EAVES_TALL := 0.9
const EAVES_WIDE := 0.88
## The page under the roof starts here.
const ROOF_GAP := 4.0
const BASE_HEIGHT := 70.0
## The outer edge of the posts, in the pictures of the two roofs.
const POST_AT_TALL := 47.0
const POST_AT_WIDE := 56.0
## A post without the hand that holds on to it.
const POST := 75.0
const HAND := 25.0
## The sign in the pictures of the two roofs: its middle and its size, and how crooked it hangs.
const BOARD_TALL := Rect2(592, 328, 500, 160)
const BOARD_WIDE := Rect2(901, 304, 580, 170)
const TILT := -0.05
## Where the round piece of wood for the Close button is.
const CLOSE_TALL := Vector2(1058, 377)
const CLOSE_WIDE := Vector2(1658, 345)
const TITLE_SIZE := 118.0
## Longer than this it is a message, and not in capitals.
const LONGEST_TITLE := 13
const GOLD_LETTERS := preload("res://assets/shaders/gold_letters.gdshader")
const LANTERN := {"art": preload("res://assets/sprites/stall/lantern.png"), "x": -40.0, "hangs": true, "tall": 140.0}
## The things of each menu. `x` is their middle, from the left, or from the right below
## zero. They stand on the base or hang from the roof.
## One more small thing for each menu. It sits on the roof, or on a phone on its side,
## where the roof ends at the edge of the screen, at the right foot. The arm reaches up
## from behind the roof.
const ORNAMENTS: Dictionary[StringName, Texture2D] = {
	&"shop": preload("res://assets/sprites/stall/decor_skull.png"), &"store": preload("res://assets/sprites/stall/decor_candle.png"),
	&"seeds": preload("res://assets/sprites/stall/decor_straw.png"), &"building": preload("res://assets/sprites/stall/decor_horseshoe.png"),
	&"tools": preload("res://assets/sprites/stall/decor_horseshoe.png"), &"zombies": preload("res://assets/sprites/stall/decor_arm.png"),
	&"zompedia": preload("res://assets/sprites/stall/decor_candle.png"), &"invasion": preload("res://assets/sprites/stall/decor_bones.png"),
	&"closet": preload("res://assets/sprites/stall/decor_skull.png"), &"upgrade": preload("res://assets/sprites/stall/decor_straw.png"),
}
const ORNAMENT_AT := 0.66
const THINGS: Dictionary[StringName, Array] = {
	&"shop": [LANTERN, {"art": preload("res://assets/sprites/stall/thing_shop.png"), "x": 78.0, "tall": 168.0}],
	&"store": [LANTERN, {"art": preload("res://assets/sprites/stall/thing_store.png"), "x": 92.0, "tall": 140.0}],
	&"seeds": [LANTERN, {"art": preload("res://assets/sprites/stall/thing_seeds.png"), "x": 94.0, "tall": 128.0}],
	&"building": [LANTERN, {"art": preload("res://assets/sprites/stall/thing_building.png"), "x": 98.0, "tall": 140.0}],
	&"tools": [LANTERN, {"art": preload("res://assets/sprites/stall/thing_tools.png"), "x": 92.0, "tall": 166.0}],
	&"zombies": [LANTERN, {"art": preload("res://assets/sprites/stall/thing_zombies.png"), "x": 88.0, "tall": 156.0}],
	&"zompedia": [LANTERN, {"art": preload("res://assets/sprites/stall/thing_zompedia.png"), "x": 86.0, "tall": 140.0}],
	&"invasion": [LANTERN, {"art": preload("res://assets/sprites/stall/thing_invasion.png"), "x": 92.0, "tall": 168.0}],
	&"closet": [LANTERN, {"art": preload("res://assets/sprites/stall/thing_closet.png"), "x": 72.0, "tall": 176.0}],
	&"upgrade": [LANTERN, {"art": preload("res://assets/sprites/stall/thing_upgrade.png"), "x": 98.0, "tall": 142.0}],
}

var is_wide := false
var menu: StringName = &"shop":
	set(value):
		menu = value
		queue_redraw()
var title := make_title()


## The lantern shines at night.
var _light := LampGlow.by_the_clock()


func _init() -> void:
	add_child(_light)
	mouse_filter = MOUSE_FILTER_STOP
	add_child(title)


func roof() -> Texture2D:
	return ART[&"roof_wide" if is_wide else &"roof_tall"]


## The roof as it is drawn, wider than the stand on a phone held upright. The crow
## is above it.
func roof_rect() -> Rect2:
	var out := 0.0 if is_wide else OVERHANG
	var wide := size.x + out * 2.0
	var tall := wide * roof().get_height() / roof().get_width()
	return Rect2(-out, -tall * (CROW_WIDE if is_wide else CROW_TALL), wide, tall)


## Down to the lower edge of the sign.
func roof_height() -> float:
	return roof_rect().end.y


## Between the posts.
func inner_width() -> float:
	return size.x - _post_x() * 2.0 - POST * 2.0


func close_spot() -> Vector2:
	return roof_rect().position + (CLOSE_WIDE if is_wide else CLOSE_TALL) * _zoom()


func _zoom() -> float:
	return roof_rect().size.x / roof().get_width()


func _post_x() -> float:
	return roof_rect().position.x + (POST_AT_WIDE if is_wide else POST_AT_TALL) * _zoom()


## Writes on the sign, as large as fits.
func say(words: String) -> void:
	title.text = words
	fit_title()


func fit_title() -> void:
	var zoom := _zoom()
	var board := BOARD_WIDE if is_wide else BOARD_TALL
	var tall := board.size * zoom
	write(title, Rect2(roof_rect().position + board.position * zoom - tall / 2.0, tall), TITLE_SIZE * zoom)
	title.pivot_offset = tall / 2.0
	title.rotation = TILT


## Golden letters for a sign.
static func make_title() -> Label:
	var made := Label.new()
	made.mouse_filter = MOUSE_FILTER_IGNORE
	made.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	made.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	made.clip_text = true
	made.add_theme_color_override("font_color", Color.WHITE)
	made.add_theme_color_override("font_outline_color", Color("3a1708"))
	made.add_theme_constant_override("line_spacing", -6)
	var gold := ShaderMaterial.new()
	gold.shader = GOLD_LETTERS
	made.material = gold
	return made


## Fits what a sign says into `place`. A message takes two lines.
static func write(sign: Label, place: Rect2, largest: float) -> void:
	var is_title := sign.text.length() <= LONGEST_TITLE
	sign.uppercase = is_title
	sign.autowrap_mode = TextServer.AUTOWRAP_OFF if is_title else TextServer.AUTOWRAP_WORD_SMART
	var room := place.size.x * (0.84 if is_title else 1.5)
	var letters := mini(HudStyle.fitting_size(sign.text, 100, room), roundi(largest if is_title else largest * 0.52))
	sign.add_theme_font_size_override("font_size", letters)
	sign.add_theme_constant_override("outline_size", maxi(roundi(letters * 0.2), 8))
	sign.position = place.position
	sign.size = place.size
	(sign.material as ShaderMaterial).set_shader_parameter("height", place.size.y)
	(sign.material as ShaderMaterial).set_shader_parameter("spread", 0.5 if is_title else 0.9)


func _draw() -> void:
	var over := roof_rect()
	var top := over.position.y + over.size.y * (EAVES_WIDE if is_wide else EAVES_TALL)
	var foot := size.y - BASE_HEIGHT
	var left := _post_x()
	var right := size.x - left - POST
	draw_texture_rect(ART[&"wall"], Rect2(left + POST - 6, top - 12, right - left - POST + 12, foot - top + 24), false)
	for step in 6:
		draw_rect(Rect2(left + POST - 6, top, right - left - POST + 12, 20.0 + step * 13), Color(0.1, 0.03, 0.0, 0.08))
	# The straw at both ends lies outside of the stones.
	draw_texture_rect(ART[&"base"], Rect2(over.position.x - 10, foot - 64, over.size.x + 20, 64.0 + BASE_HEIGHT + 6), false)
	_draw_post(ART[&"post_left"], left - HAND, top - 12, foot + 6)
	_draw_post(ART[&"post_right"], right, top - 12, foot + 6)
	var ornament: Texture2D = ORNAMENTS.get(menu)
	if ornament:
		var stands := Vector2(over.position.x + over.size.x * ORNAMENT_AT, over.position.y + over.size.y * 0.235)
		if is_wide:
			stands = Vector2(size.x - left - 96.0, size.y - 14.0)
		elif menu == &"zombies":
			stands.y += 24.0
		draw_texture(ornament, stands - Vector2(ornament.get_width() / 2.0, ornament.get_height()))
	draw_texture_rect(roof(), over, false)
	draw_texture(ART[&"bracket"], Vector2(left - 6, top - 52))
	for thing: Dictionary in THINGS.get(menu, []):
		var art: Texture2D = thing["art"]
		var tall: float = thing["tall"]
		var room := Vector2(tall * art.get_width() / art.get_height(), tall)
		var x: float = thing["x"] if thing["x"] > 0.0 else size.x + thing["x"]
		var y := close_spot().y + 52.0 if thing.has("hangs") else size.y - 12.0 - tall
		if is_wide:
			x += left if x < size.x / 2.0 else -left
		draw_texture_rect(art, Rect2(Vector2(x - room.x / 2.0, y), room), false)
		if thing.has("hangs"):
			_light.put([[art, Rect2(Vector2(x - room.x / 2.0, y), room)]])


## The lower end keeps its place. A short menu cuts off the top, a tall one stretches it.
func _draw_post(post: Texture2D, x: float, top: float, bottom: float) -> void:
	var part := minf(bottom - top, post.get_height())
	draw_texture_rect_region(post, Rect2(x, top, post.get_width(), bottom - top), Rect2(0, post.get_height() - part, post.get_width(), part))


## One of the pieces, at any size. `across` and `down` keep what is inside off its edge.
static func box(piece: StringName, across := 10.0, down := 6.0) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = ART[piece]
	var edge: Vector2 = EDGES.get(piece, Vector2.ZERO)
	style.texture_margin_left = edge.x
	style.texture_margin_right = edge.x
	style.texture_margin_top = edge.y
	style.texture_margin_bottom = edge.y
	style.content_margin_left = across
	style.content_margin_right = across
	style.content_margin_top = down
	style.content_margin_bottom = down
	return style


## Puts a light board behind a label that would be hard to read on the wall.
static func back(label: Label) -> void:
	label.add_theme_stylebox_override("normal", box(&"slip_light", 18.0, 8.0))


## White letters with a dark edge, for the colored buttons and cards.
static func whiten(text: Control, edge := 10) -> void:
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		text.add_theme_color_override(color_name, Color.WHITE)
	text.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.75))
	text.add_theme_color_override("font_outline_color", HudStyle.TEXT)
	text.add_theme_constant_override("outline_size", edge)
