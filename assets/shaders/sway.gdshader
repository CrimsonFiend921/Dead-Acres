shader_type canvas_item;
// Plants lean with the wind. Their roots stay where they are.

// How far below the middle of the plot the plant stands.
uniform float root = 48.0;
// How far the top of a plant 100 high moves to each side.
uniform float reach = 5.0;
uniform float speed = 1.7;

void vertex() {
	vec2 world = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xy;
	float gust = sin(TIME * speed - world.x * 0.004) + 0.4 * sin(TIME * speed * 2.3 - world.y * 0.01);
	VERTEX.x += gust * reach * max(root - VERTEX.y, 0.0) / 100.0;
}
