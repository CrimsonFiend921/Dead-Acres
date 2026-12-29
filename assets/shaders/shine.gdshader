shader_type canvas_item;
render_mode unshaded;
// Turns the rays behind a golden crop, and fades them toward the ground.

uniform float turn_seconds = 24.0;

void fragment() {
	float turn = TIME * 6.28319 / turn_seconds;
	vec2 at = UV - 0.5;
	at = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * at + 0.5;
	vec4 paint = texture(TEXTURE, at);
	float inside = step(0.0, at.x) * step(at.x, 1.0) * step(0.0, at.y) * step(at.y, 1.0);
	COLOR = vec4(paint.rgb, paint.a * inside * smoothstep(0.76, 0.56, UV.y));
}
