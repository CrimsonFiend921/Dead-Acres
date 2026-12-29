class_name SeasonDrift
extends Node2D
## What floats through the air in fair weather: petals in spring, fireflies in
## summer and leaves in autumn.

const COUNT := 12
const COLORS: Dictionary[StringName, Array] = {
	&"spring": [Color("f7b7cf"), Color("fde3ec")],
	&"summer": [Color("ffe66b"), Color("d9ff8a")],
	&"autumn": [Color("e07b2c"), Color("c94f2b"), Color("e8b13a")],
}

var season: StringName = &"":
	set(value):
		season = value
		visible = COLORS.has(season)
		set_process(visible)

var _age := 0.0


func _process(delta: float) -> void:
	_age += delta
	queue_redraw()


func _draw() -> void:
	var screen := get_viewport_rect().size
	var colors := COLORS[season]
	for index in COUNT:
		var color: Color = colors[index % colors.size()]
		var own := fposmod(index * 0.618, 1.0)
		var sway := sin(_age * (0.6 + own) + index)
		if season == &"summer":
			var spot := Vector2(fposmod(index * 0.377, 1.0) * screen.x + sway * 70.0,
				lerpf(0.25, 0.75, own) * screen.y + cos(_age * 0.7 + index * 2.0) * 50.0)
			var glow := maxf(0.0, sin(_age * 1.3 + index * 1.7))
			draw_circle(spot, 14.0, Color(color, glow * 0.22))
			draw_circle(spot, 5.0, Color(color, glow * 0.95))
			continue
		var fall := fposmod(own + _age * (0.035 + 0.02 * own), 1.0)
		var at := Vector2(fposmod(index * 0.377 + _age * 0.02, 1.0) * screen.x + sway * 60.0, fall * (screen.y + 80.0) - 40.0)
		draw_set_transform(at, sway * 1.4 + index, Vector2(1.0, 0.35 + 0.5 * absf(sway)))
		var size := 15.0 if season == &"autumn" else 10.0
		draw_colored_polygon(PackedVector2Array([Vector2(-size, 0), Vector2(-size * 0.2, -size * 0.6),
			Vector2(size, 0), Vector2(-size * 0.2, size * 0.6)]), Color(color, 0.85))
	draw_set_transform(Vector2.ZERO)
