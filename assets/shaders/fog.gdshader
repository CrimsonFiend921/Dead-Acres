shader_type canvas_item;
// Pale green fog in slow drifting banks.

uniform vec2 size = vec2(1080.0, 1920.0);

float random(vec2 seed) {
	return fract(sin(dot(seed, vec2(12.9898, 78.233))) * 43758.5453);
}

float noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 part = smoothstep(0.0, 1.0, fract(point));
	return mix(mix(random(cell), random(cell + vec2(1.0, 0.0)), part.x),
			mix(random(cell + vec2(0.0, 1.0)), random(cell + vec2(1.0, 1.0)), part.x), part.y);
}

void fragment() {
	vec2 point = UV * size / vec2(420.0, 190.0);
	float bank = 0.6 * noise(point + vec2(TIME * 0.10, 0.0)) + 0.4 * noise(point * 2.1 - vec2(TIME * 0.14, 3.0));
	COLOR = vec4(0.74, 0.84, 0.70, smoothstep(0.32, 0.85, bank) * 0.62 * COLOR.a);
}
