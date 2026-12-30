class_name SeasonDrift
extends Node2D
## What floats through the air in fair weather: petals in spring, fireflies in
## summer and leaves in autumn.

const COUNT := 12
const ART := {
	&"spring": [preload("res://assets/sprites/drift/petal_pink.png"), preload("res://assets/sprites/drift/petal_cream.png")],
	&"summer": [preload("res://assets/sprites/drift/firefly.png")],
	&"autumn": [preload("res://assets/sprites/drift/leaf_oak.png"), preload("res://assets/sprites/drift/leaf_maple.png"), preload("res://assets/sprites/drift/leaf_birch.png")],
}
## How long the longer side of a picture is on the screen.
const SIZES: Dictionary[StringName, float] = {&"spring": 34.0, &"summer": 52.0, &"autumn": 46.0}
## The middle of the firefly's tail, as a part of its picture from the middle.
const TAIL := Vector2(-0.29, 0.19)
const GLOW := Color("ffe66b")

var season: StringName = &"":
	set(value):
		season = value
		visible = ART.has(season)
		set_process(visible)

var _age := 0.0


func _process(delta: float) -> void:
	_age += delta
	queue_redraw()


func _draw() -> void:
	var screen := get_viewport_rect().size
	var pictures: Array = ART[season]
	for index in COUNT:
		var art: Texture2D = pictures[index % pictures.size()]
		var size := art.get_size() * SIZES[season] / maxf(art.get_width(), art.get_height())
		var own := fposmod(index * 0.618, 1.0)
		var turn := _age * (0.6 + own) + index
		var sway := sin(turn)
		if season == &"summer":
			var spot := Vector2(fposmod(index * 0.377, 1.0) * screen.x + sway * 70.0,
				lerpf(0.25, 0.75, own) * screen.y + cos(_age * 0.7 + index * 2.0) * 50.0)
			var glow := maxf(0.0, sin(_age * 1.3 + index * 1.7))
			# It looks where it flies.
			draw_set_transform(spot, 0.0, Vector2(1.0 if cos(turn) > 0.0 else -1.0, 1.0))
			draw_texture_rect(art, Rect2(-size / 2.0, size), false, Color(1, 1, 1, 0.55 + 0.45 * glow))
			draw_circle(size * TAIL, 26.0, Color(GLOW, glow * 0.18))
			draw_circle(size * TAIL, 15.0, Color(GLOW, glow * 0.3))
			continue
		var fall := fposmod(own + _age * (0.035 + 0.02 * own), 1.0)
		var at := Vector2(fposmod(index * 0.377 + _age * 0.02, 1.0) * screen.x + sway * 60.0, fall * (screen.y + 80.0) - 40.0)
		draw_set_transform(at, sway * 1.4 + index, Vector2(1.0, 0.35 + 0.5 * absf(sway)))
		draw_texture_rect(art, Rect2(-size / 2.0, size), false)
	draw_set_transform(Vector2.ZERO)
