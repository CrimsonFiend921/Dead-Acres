class_name FarmArt
extends RefCounted
## Shared drawing helpers and crop artwork.
## Everything is original and drawn in code: chunky shapes, dark outlines.
## Each function draws onto the CanvasItem passed in, from inside its _draw().

const OUTLINE := Color("3b2417")
const OUTLINE_WIDTH := 5.0

const LEAF := Color("5cc13c")
const LEAF_DARK := Color("3f9a33")
const CARROT := Color("ff8a24")
const PUMPKIN := Color("ff9d2e")
const PUMPKIN_DARK := Color("ee7a1c")
const CORN := Color("ffd83d")
const DEAD_STEM := Color("9a7b4f")
const DEAD_LEAF := Color("7d6444")


static func ellipse_points(center: Vector2, radius: Vector2, steps := 48) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in steps:
		points.append(center + Vector2.from_angle(TAU * i / steps) * radius)
	return points


## Filled polygon with a smoothed edge.
static func shape(ci: CanvasItem, points: PackedVector2Array, color: Color) -> void:
	ci.draw_colored_polygon(points, color)
	var edge := points.duplicate()
	edge.append(points[0])
	ci.draw_polyline(edge, color, 1.5, true)


static func oval(ci: CanvasItem, center: Vector2, radius: Vector2, color: Color, outlined := true) -> void:
	if outlined:
		shape(ci, ellipse_points(center, radius + Vector2.ONE * OUTLINE_WIDTH), OUTLINE)
	shape(ci, ellipse_points(center, radius), color)


## Thick line with round ends.
static func limb(ci: CanvasItem, from: Vector2, to: Vector2, width: float, color: Color, outlined := true) -> void:
	if outlined:
		limb(ci, from, to, width + OUTLINE_WIDTH * 2.0, OUTLINE, false)
	ci.draw_line(from, to, color, width, true)
	ci.draw_circle(from, width / 2.0, color, true, -1.0, true)
	ci.draw_circle(to, width / 2.0, color, true, -1.0, true)


## Leaf-shaped blade running from base to tip.
static func leaf(ci: CanvasItem, base: Vector2, tip: Vector2, width: float, color: Color) -> void:
	for outlined: bool in [true, false]:
		var grow := OUTLINE_WIDTH if outlined else 0.0
		var along := (tip - base).normalized()
		var side := along.orthogonal() * (width / 2.0 + grow)
		var start := base - along * grow
		var end := tip + along * grow * 1.6
		var points := PackedVector2Array()
		for i in 9:
			var t := i / 8.0
			points.append(start.lerp(end, t) + side * sin(PI * t))
		for i in range(7, 0, -1):
			var t := i / 8.0
			points.append(start.lerp(end, t) - side * sin(PI * t))
		shape(ci, points, OUTLINE if outlined else color)


static func face(ci: CanvasItem, center: Vector2, s: float) -> void:
	for x: float in [-9.0, 9.0]:
		ci.draw_circle(center + Vector2(x, 0) * s, 4.0 * s, OUTLINE, true, -1.0, true)
	ci.draw_arc(center + Vector2(0, 3) * s, 5.0 * s, 0.3, PI - 0.3, 8, OUTLINE, 3.0 * s, true)


static func sprout(ci: CanvasItem, base: Vector2, s: float) -> void:
	limb(ci, base, base + Vector2(0, -14) * s, 5.0 * s, LEAF_DARK)
	leaf(ci, base + Vector2(0, -13) * s, base + Vector2(-20, -28) * s, 13.0 * s, LEAF)
	leaf(ci, base + Vector2(0, -13) * s, base + Vector2(20, -28) * s, 13.0 * s, LEAF)


static func withered(ci: CanvasItem, base: Vector2, s: float) -> void:
	limb(ci, base, base + Vector2(4, -34) * s, 6.0 * s, DEAD_STEM)
	limb(ci, base + Vector2(4, -34) * s, base + Vector2(22, -30) * s, 6.0 * s, DEAD_STEM)
	leaf(ci, base + Vector2(22, -30) * s, base + Vector2(32, -6) * s, 14.0 * s, DEAD_LEAF)
	leaf(ci, base + Vector2(2, -18) * s, base + Vector2(-20, -4) * s, 13.0 * s, DEAD_LEAF)


## Draws one plant standing on `base`. `ripe` adds the vegetable.
static func crop(ci: CanvasItem, id: StringName, base: Vector2, s: float, ripe: bool) -> void:
	match id:
		&"carrot":
			_carrot(ci, base, s, ripe)
		&"pumpkin":
			_pumpkin(ci, base, s, ripe)
		&"corn":
			_corn(ci, base, s, ripe)


static func _carrot(ci: CanvasItem, base: Vector2, s: float, ripe: bool) -> void:
	var top := base + Vector2(0, -44 if ripe else 0) * s
	for tip: Vector2 in [Vector2(-24, -30), Vector2(24, -30), Vector2(0, -42)]:
		leaf(ci, top, top + tip * s, 16.0 * s, LEAF)
	if ripe:
		# Wide shoulders tapering to a point: two passes, outline then fill.
		for outlined: bool in [true, false]:
			var grow := OUTLINE_WIDTH if outlined else 0.0
			var color := OUTLINE if outlined else CARROT
			for i in 13:
				var t := i / 12.0
				var center := base + Vector2(0, lerpf(-32, 10, t)) * s
				ci.draw_circle(center, lerpf(21, 4, t * t) * s + grow, color, true, -1.0, true)
		face(ci, base + Vector2(0, -32) * s, s * 0.9)
		ci.draw_line(base + Vector2(-9, -11) * s, base + Vector2(0, -11) * s, PUMPKIN_DARK, 3.5 * s, true)
		ci.draw_line(base + Vector2(2, -2) * s, base + Vector2(8, -2) * s, PUMPKIN_DARK, 3.5 * s, true)


static func _pumpkin(ci: CanvasItem, base: Vector2, s: float, ripe: bool) -> void:
	if not ripe:
		leaf(ci, base, base + Vector2(-32, -16) * s, 24.0 * s, LEAF_DARK)
		leaf(ci, base, base + Vector2(32, -16) * s, 24.0 * s, LEAF_DARK)
		leaf(ci, base, base + Vector2(0, -36) * s, 24.0 * s, LEAF)
		return
	var middle := base + Vector2(0, -20) * s
	limb(ci, middle + Vector2(0, -20) * s, middle + Vector2(5, -34) * s, 9.0 * s, LEAF_DARK)
	leaf(ci, middle + Vector2(4, -24) * s, middle + Vector2(32, -36) * s, 16.0 * s, LEAF)
	oval(ci, middle + Vector2(-17, 0) * s, Vector2(19, 22) * s, PUMPKIN_DARK)
	oval(ci, middle + Vector2(17, 0) * s, Vector2(19, 22) * s, PUMPKIN_DARK)
	oval(ci, middle, Vector2(19, 25) * s, PUMPKIN, false)
	face(ci, middle, s)


static func _corn(ci: CanvasItem, base: Vector2, s: float, ripe: bool) -> void:
	var height := -58.0 if ripe else -36.0
	limb(ci, base, base + Vector2(0, height) * s, 8.0 * s, LEAF_DARK)
	if ripe:
		oval(ci, base + Vector2(0, -52) * s, Vector2(17, 30) * s, CORN)
		for y: float in [-74.0, -34.0]:
			for x: float in [-7.0, 0.0, 7.0]:
				ci.draw_circle(base + Vector2(x, y) * s, 2.5 * s, PUMPKIN, true, -1.0, true)
		face(ci, base + Vector2(0, -56) * s, s * 0.85)
	leaf(ci, base + Vector2(0, -4) * s, base + Vector2(-28, -40) * s, 15.0 * s, LEAF)
	leaf(ci, base + Vector2(0, -4) * s, base + Vector2(28, -40) * s, 15.0 * s, LEAF)
