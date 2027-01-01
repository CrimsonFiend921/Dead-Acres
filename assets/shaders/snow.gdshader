shader_type canvas_item;
// Round flakes that drift down in three layers.

uniform vec2 size = vec2(1080.0, 1920.0);

float random(vec2 seed) {
	return fract(sin(dot(seed, vec2(12.9898, 78.233))) * 43758.5453);
}

float layer(vec2 point, float cell, float speed, float radius) {
	point.y -= TIME * speed;
	point.x += sin(point.y / 170.0 + TIME * 0.7) * cell * 0.25;
	vec2 id = floor(point / cell);
	vec2 center = vec2(0.25 + 0.5 * random(id), 0.25 + 0.5 * random(id + 17.0));
	float away = length(fract(point / cell) - center) * cell;
	return step(0.4, random(id + 5.0)) * smoothstep(radius, radius * 0.4, away);
}

void fragment() {
	vec2 point = UV * size;
	float snow = 0.9 * layer(point, 190.0, 150.0, 10.0) + 0.7 * layer(point, 130.0, 105.0, 7.0)
			+ 0.5 * layer(point, 84.0, 70.0, 4.5);
	COLOR = vec4(0.93, 0.97, 1.0, (0.06 + clamp(snow, 0.0, 1.0) * 0.85) * COLOR.a);
}
