shader_type canvas_item;
// Slanted streaks of rain in three layers, over a slightly darker farm.

uniform vec2 size = vec2(1080.0, 1920.0);

float random(float seed) {
	return fract(sin(seed * 91.345) * 47453.32);
}

float layer(vec2 point, float width, float speed, float seed) {
	point.x += point.y * 0.16;
	float column = floor(point.x / width);
	float offset = random(column + seed);
	float drop = fract(point.y / (width * 11.0) - TIME * speed * (0.8 + 0.4 * offset) + offset * 7.0);
	float across = abs(fract(point.x / width) - 0.5);
	float is_there = step(0.45, random(column * 3.7 + seed));
	return is_there * smoothstep(0.80, 0.98, drop) * smoothstep(0.09, 0.02, across);
}

void fragment() {
	vec2 point = UV * size;
	float rain = 0.55 * layer(point, 46.0, 1.7, 1.0) + 0.4 * layer(point, 31.0, 1.9, 5.0)
			+ 0.25 * layer(point, 21.0, 2.2, 9.0);
	COLOR = vec4(mix(vec3(0.05, 0.12, 0.22), vec3(0.8, 0.9, 1.0), clamp(rain * 2.0, 0.0, 1.0)),
			(0.16 + rain * 0.8) * COLOR.a);
}
