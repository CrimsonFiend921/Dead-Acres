shader_type canvas_item;
render_mode unshaded;
// A badge that floats up and down.

uniform float height = 7.0;
uniform float seconds = 1.4;

void vertex() {
	VERTEX.y += sin(TIME * TAU / seconds) * height;
}
