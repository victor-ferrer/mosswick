shader_type canvas_item;
// Makes the trees sway. The image stays the same: each row of pixels is only
// read from a little to the side, more so near the top of the tree.

// Pixels per block, like the PIXEL in the drawing scripts.
const float PIXEL = 2.0;
const vec2 PICTURE = vec2(64.0, 96.0);
// Blocks that the top of a tree moves. More than 1 would reach the next
// picture in the image.
const float REACH = 1.0;

varying vec2 world;


void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}


void fragment() {
	float down = UV.y * PICTURE.y;
	// The same for every pixel of a tree, and different for its neighbours.
	vec2 tree = floor(vec2(world.x, world.y - down + 0.5) / vec2(PICTURE.x, 1.0));
	// The wind comes in waves that cross the land from left to right.
	float wind = sin(TIME * 1.3 - tree.x * 0.45 - tree.y * 0.011)
			+ 0.5 * sin(TIME * 2.9 + tree.x * 1.7 + tree.y * 0.3);
	float height = 1.0 - down / PICTURE.y;
	float lean = clamp(wind * height * 1.3, -REACH, REACH);
	// Whole blocks, so the picture stays sharp.
	float blocks = floor(lean + 0.5);
	COLOR = texture(TEXTURE, UV - vec2(blocks * PIXEL * TEXTURE_PIXEL_SIZE.x, 0.0));
}
