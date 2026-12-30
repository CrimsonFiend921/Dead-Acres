shader_type canvas_item;
// Colors the grey metal of a tool, and leaves its wooden handle and the outline alone.

uniform vec4 metal : source_color = vec4(1.0);
uniform bool rainbow = false;

void fragment() {
	vec3 drawn = texture(TEXTURE, UV).rgb;
	float most = max(drawn.r, max(drawn.g, drawn.b));
	float least = min(drawn.r, min(drawn.g, drawn.b));
	float grey = 1.0 - smoothstep(0.2, 0.35, (most - least) / max(most, 0.01));
	vec3 other = metal.rgb;
	if (rainbow) {
		other = 0.55 + 0.45 * cos(6.2832 * (UV.y * 2.2 + vec3(0.0, 0.67, 0.33)));
	}
	// The metal is drawn darker than white.
	COLOR.rgb = mix(COLOR.rgb, COLOR.rgb * other * 1.25, grey);
}
