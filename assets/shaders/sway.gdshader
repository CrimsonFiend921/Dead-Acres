shader_type canvas_item;
// Plants lean with the wind. Their roots stay where they are.

// How far below the middle of the plot the plant stands.
uniform float root = 48.0;
// How far the top of a plant 100 high moves to each side.
uniform float reach = 5.0;
uniform float speed = 1.7;
// A golden crop is painted in shades of gold, and light runs over it.
uniform bool is_golden = false;

void vertex() {
	vec2 world = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xy;
	float gust = sin(TIME * speed - world.x * 0.004) + 0.4 * sin(TIME * speed * 2.3 - world.y * 0.01);
	VERTEX.x += gust * reach * max(root - VERTEX.y, 0.0) / 100.0;
}

void fragment() {
	if (is_golden) {
		vec4 paint = texture(TEXTURE, UV);
		float light = dot(paint.rgb, vec3(0.3, 0.55, 0.15));
		vec3 gold = mix(vec3(0.24, 0.11, 0.03), vec3(1.0, 0.72, 0.12), smoothstep(0.05, 0.55, light));
		gold = mix(gold, vec3(1.0, 0.97, 0.7), smoothstep(0.55, 0.95, light));
		float shine = 1.0 - abs(fract(UV.x * 0.5 + UV.y * 0.5 - TIME * 0.45) - 0.5) * 14.0;
		COLOR.rgb = gold + max(shine, 0.0) * 0.45 * step(0.2, light);
		COLOR.a = paint.a * COLOR.a;
	}
}
