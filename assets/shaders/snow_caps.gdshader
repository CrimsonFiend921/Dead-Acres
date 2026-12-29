shader_type canvas_item;
// Snow that lies on top of a picture: on the roof, the branches and the fence.

uniform float amount = 0.0;
const vec3 SNOW = vec3(0.93, 0.97, 1.0);

void fragment() {
	// A plain shape without a picture stays as it is.
	if (amount > 0.0 && TEXTURE_PIXEL_SIZE.x < 0.5 && COLOR.a > 0.1) {
		float deep = amount * (0.05 + 0.022 * sin(UV.x * 38.0) + 0.012 * sin(UV.x * 91.0));
		float open = 0.0;
		for (int i = 1; i <= 5; i++) {
			float up = UV.y - deep * float(i) / 5.0;
			open = max(open, up < 0.0 ? 1.0 : 1.0 - texture(TEXTURE, vec2(UV.x, up)).a);
		}
		COLOR.rgb = mix(COLOR.rgb, SNOW, smoothstep(0.4, 0.8, open) * 0.95);
	}
}
