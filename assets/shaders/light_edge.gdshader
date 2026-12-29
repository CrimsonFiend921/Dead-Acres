shader_type canvas_item;
// A light line around a picture, so a dark one stands out on dark grass. The
// picture may fill its file to the rim: the line is drawn outside of it.

uniform vec4 edge : source_color = vec4(1.0, 0.95, 0.84, 1.0);
// In pixels of the picture.
uniform float width = 7.0;
// How large the picture is shown, compared with its file.
uniform float shown = 0.5;

varying vec4 tint;

void vertex() {
	vec2 outward = sign(UV - 0.5);
	VERTEX += outward * width * shown;
	UV += outward * width * TEXTURE_PIXEL_SIZE;
	tint = COLOR;
}

// 1 on the picture, 0 outside of it.
float inside(vec2 at) {
	vec2 both = step(vec2(0.0), at) * step(at, vec2(1.0));
	return both.x * both.y;
}

void fragment() {
	float near = 0.0;
	for (int i = 0; i < 16; i++) {
		float turn = float(i) * TAU / 16.0;
		vec2 at = UV + vec2(cos(turn), sin(turn)) * width * TEXTURE_PIXEL_SIZE;
		near = max(near, texture(TEXTURE, at).a * inside(at));
	}
	float own = texture(TEXTURE, UV).a * inside(UV);
	COLOR = vec4(mix(edge.rgb, texture(TEXTURE, UV).rgb, own), max(own, near * edge.a)) * tint;
}
