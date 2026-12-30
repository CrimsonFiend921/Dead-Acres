shader_type canvas_item;
// Light letters turn to gold, from bright at the top to deep at the bottom. The dark edge stays.
uniform float height = 100.0;
// How much of the height the letters take.
uniform float spread = 0.5;
varying float down;
varying vec4 paint;
void vertex() {
	down = (VERTEX.y / height - 0.5) / spread + 0.5;
	paint = COLOR;
}
void fragment() {
	float light = step(0.7, paint.r) * step(0.7, paint.b);
	vec3 gold = mix(vec3(1.0, 0.92, 0.32), vec3(0.92, 0.60, 0.08), smoothstep(0.05, 0.95, down));
	COLOR.rgb = mix(COLOR.rgb, gold, light);
}
