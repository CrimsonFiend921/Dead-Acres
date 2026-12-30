class_name Stall
extends Control
## The wooden farm stand that every menu stands in, made from Jon's shop picture: a
## roof with a sign, a wall, two posts and a stone base, with a few things of its own
## for each menu. Its pieces also frame the windows and buttons, see HudStyle.

const ART: Dictionary[StringName, Texture2D] = {
	&"roof_wide": preload("res://assets/sprites/stall/roof_wide.png"),
	&"roof_tall": preload("res://assets/sprites/stall/roof_tall.png"),
	&"wall": preload("res://assets/sprites/stall/wall.png"),
	&"post_left": preload("res://assets/sprites/stall/post_left.png"),
	&"post_right": preload("res://assets/sprites/stall/post_right.png"),
	&"base_wide": preload("res://assets/sprites/stall/base_wide.png"),
	&"base_tall": preload("res://assets/sprites/stall/base_tall.png"),
	&"card": preload("res://assets/sprites/stall/card.png"),
	&"card_owned": preload("res://assets/sprites/stall/card_owned.png"),
	&"card_locked": preload("res://assets/sprites/stall/card_locked.png"),
	&"card_chosen": preload("res://assets/sprites/stall/card_chosen.png"),
	&"plank": preload("res://assets/sprites/stall/plank.png"),
	&"plank_light": preload("res://assets/sprites/stall/plank_light.png"),
	&"plank_gold": preload("res://assets/sprites/stall/plank_gold.png"),
	&"plank_tan": preload("res://assets/sprites/stall/plank_tan.png"),
	&"board": preload("res://assets/sprites/stall/board.png"),
	&"slip": preload("res://assets/sprites/stall/slip.png"),
	&"slip_gold": preload("res://assets/sprites/stall/slip_gold.png"),
	&"slip_light": preload("res://assets/sprites/stall/slip_light.png"),
	&"frame": preload("res://assets/sprites/stall/frame.png"),
	&"button": preload("res://assets/sprites/stall/button.png"),
	&"button_go": preload("res://assets/sprites/stall/button_go.png"),
	&"button_off": preload("res://assets/sprites/stall/button_off.png"),
	&"sign": preload("res://assets/sprites/stall/sign.png"),
}
## How much of a piece keeps its shape at each edge, while the middle stretches.
const EDGES: Dictionary[StringName, float] = {
	&"plank": 24.0, &"plank_light": 24.0, &"plank_gold": 24.0, &"plank_tan": 24.0, &"board": 28.0,
	&"slip": 20.0, &"slip_gold": 20.0, &"slip_light": 20.0, &"frame": 52.0,
	&"button": 28.0, &"button_go": 28.0, &"button_off": 28.0,
}
## Where the roof ends and the wall begins, as a part of the roof's height.
const EAVES := 0.86
## The page under the roof starts here.
const ROOF_GAP := 6.0
const BASE_HEIGHT := 62.0
const POST := 62.0
## From the roof's edge to the post.
const SIDE := 26.0
## The board of the sign, in the pictures of the two roofs.
const BOARD_TALL := Rect2(405, 66, 536, 160)
const BOARD_WIDE := Rect2(578, 66, 536, 160)
const TITLE_SIZE := 124.0
## Longer than this it is a message, and not in capitals.
const LONGEST_TITLE := 13
const GOLD_LETTERS := preload("res://assets/shaders/gold_letters.gdshader")
const LANTERN := {"art": preload("res://assets/sprites/stall/lantern.png"), "x": -44.0, "hangs": true, "tall": 142.0}
## The things of each menu. `x` is their middle, from the left, or from the right below
## zero. They stand on the base, hang from the roof or sit on the beam.
const THINGS: Dictionary[StringName, Array] = {
	&"shop": [{"art": preload("res://assets/sprites/decorations/jack_o_lantern.png"), "x": 60.0, "tall": 118.0}, LANTERN],
	&"store": [{"art": preload("res://assets/sprites/paid/gold_medium.png"), "x": 60.0, "tall": 112.0}, LANTERN],
	&"seeds": [{"art": preload("res://assets/sprites/tools/seed_pack.png"), "x": 58.0, "tall": 116.0}, LANTERN],
	&"building": [{"art": preload("res://assets/sprites/decorations/hay_bale.png"), "x": 66.0, "tall": 98.0}, LANTERN],
	&"tools": [{"art": preload("res://assets/sprites/tools/watering_can.png"), "x": 66.0, "tall": 100.0}, LANTERN],
	&"zombies": [{"art": preload("res://assets/sprites/decorations/moon_lamp.png"), "x": 52.0, "tall": 132.0}, LANTERN],
	&"zompedia": [{"art": preload("res://assets/sprites/decorations/garden_gnome.png"), "x": 52.0, "tall": 122.0}, LANTERN],
	&"invasion": [{"art": preload("res://assets/sprites/decorations/victory_flag.png"), "x": 52.0, "tall": 150.0}, LANTERN],
	&"closet": [{"art": preload("res://assets/sprites/hats/top_hat.png"), "x": 62.0, "tall": 88.0},
		{"art": preload("res://assets/sprites/hats/cowboy.png"), "x": 88.0, "sits": true, "tall": 104.0}, LANTERN],
	&"upgrade": [{"art": preload("res://assets/sprites/hud/reward_chest.png"), "x": 66.0, "tall": 104.0}, LANTERN],
}

var is_wide := false
var menu: StringName = &"shop":
	set(value):
		menu = value
		queue_redraw()
var title := make_title()


func _init() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	add_child(title)


func roof() -> Texture2D:
	return ART[&"roof_wide" if is_wide else &"roof_tall"]


func roof_height() -> float:
	return size.x * roof().get_height() / roof().get_width()


## Writes on the sign, as large as fits.
func say(words: String) -> void:
	title.text = words
	fit_title()


func fit_title() -> void:
	var zoom := size.x / roof().get_width()
	var board := BOARD_WIDE if is_wide else BOARD_TALL
	write(title, Rect2(board.position * zoom, board.size * zoom), TITLE_SIZE * zoom)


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
	var room := place.size.x * (0.76 if is_title else 1.3)
	var letters := mini(HudStyle.fitting_size(sign.text, 100, room), roundi(largest if is_title else largest * 0.52))
	sign.add_theme_font_size_override("font_size", letters)
	sign.add_theme_constant_override("outline_size", maxi(roundi(letters * 0.2), 8))
	sign.position = place.position
	sign.size = place.size
	(sign.material as ShaderMaterial).set_shader_parameter("height", place.size.y)
	(sign.material as ShaderMaterial).set_shader_parameter("spread", 0.5 if is_title else 0.9)


func _draw() -> void:
	var top := roof_height() * EAVES
	var foot := size.y - BASE_HEIGHT
	_draw_wall(Rect2(SIDE + 20, top - 20, size.x - SIDE * 2 - 40, foot - top + 24))
	for step in 7:
		draw_rect(Rect2(SIDE + 20, top, size.x - SIDE * 2 - 40, 26.0 + step * 12), Color(0.1, 0.02, 0.0, 0.09))
	for is_left: bool in [true, false]:
		var post := ART[&"post_left" if is_left else &"post_right"]
		_draw_down(post, Rect2(SIDE if is_left else size.x - SIDE - POST, top - 20, POST, foot - top + 24), post.get_width())
	draw_texture_rect(ART[&"base_wide" if is_wide else &"base_tall"], Rect2(4, foot - 6, size.x - 8, BASE_HEIGHT + 6), false)
	draw_texture_rect(roof(), Rect2(0, 0, size.x, roof_height()), false)
	for thing: Dictionary in THINGS.get(menu, []):
		var art: Texture2D = thing["art"]
		var tall: float = thing["tall"]
		var room := Vector2(tall * art.get_width() / art.get_height(), tall)
		var x: float = thing["x"] if thing["x"] > 0.0 else size.x + thing["x"]
		var y := top - 22 if thing.has("hangs") else roof_height() * 0.31 - tall if thing.has("sits") else foot + 24 - tall
		draw_texture_rect(art, Rect2(Vector2(x - room.x / 2.0, y), room), false)


func _draw_wall(place: Rect2) -> void:
	var wall := ART[&"wall"]
	var x := 0.0
	while x < place.size.x:
		var part := minf(wall.get_width(), place.size.x - x)
		_draw_down(wall, Rect2(place.position.x + x, place.position.y, part, place.size.y), part)
		x += part


## Fills `place` downwards with the first `width` of a picture, again and again.
func _draw_down(art: Texture2D, place: Rect2, width: float) -> void:
	var y := 0.0
	while y < place.size.y:
		var part := minf(art.get_height(), place.size.y - y)
		draw_texture_rect_region(art, Rect2(place.position.x, place.position.y + y, place.size.x, part), Rect2(0, 0, width, part))
		y += part


## One of the pieces, at any size. `across` and `down` keep what is inside off its edge.
static func box(piece: StringName, across := 10.0, down := 6.0) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = ART[piece]
	style.set_texture_margin_all(EDGES.get(piece, 0.0))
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
