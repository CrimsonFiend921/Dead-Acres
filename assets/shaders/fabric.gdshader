shader_type canvas_item;
// A pattern on the farmer's clothes, in a second color.

uniform int pattern = 0;
uniform vec4 second : source_color = vec4(1.0);
uniform float cell = 13.0;

void fragment() {
	vec2 point = UV / TEXTURE_PIXEL_SIZE / cell;
	vec2 part = abs(fract(point) - 0.5);
	float on = 0.0;
	vec3 other = second.rgb;
	if (pattern == 0) {
		on = step(part.x, 0.25);
	} else if (pattern == 1) {
		on = 0.5 * step(part.x, 0.2) + 0.5 * step(part.y, 0.2);
	} else if (pattern == 2) {
		on = step(length(part), 0.27);
	} else {
		on = 0.75;
		other = 0.55 + 0.45 * cos(6.2832 * (point.y * 0.22 + vec3(0.0, 0.67, 0.33)));
	}
	COLOR.rgb = mix(COLOR.rgb, texture(TEXTURE, UV).rgb * other, on);
}
