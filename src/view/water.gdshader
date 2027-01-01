shader_type canvas_item;
// Draws ripples on the water. A shader runs on the graphics card, once for every
// pixel, and answers one question: which colour is this one?

uniform vec4 dark : source_color = vec4(0.216, 0.443, 0.498, 1.0);
uniform vec4 light : source_color = vec4(0.435, 0.69, 0.71, 1.0);

// Pixels per block, like the PIXEL in the drawing scripts.
const float PIXEL = 2.0;
// Few steps per second suit the chunky look better than smooth movement.
const float STEPS_PER_SECOND = 8.0;

// The place in the world, so that ripples don't stop where a tile does.
varying vec2 world;


void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}


// Looks random, but always gives the same number for the same place.
float random(vec2 place) {
	return fract(sin(dot(place, vec2(12.9898, 78.233))) * 43758.5453);
}


// The water is divided into areas with one ripple each. It grows, shrinks and
// then starts again somewhere else in its area.
bool is_ripple(vec2 block, vec2 area, float longest, float seconds, float time) {
	vec2 number = floor(block / area);
	vec2 inside = block - number * area;
	float age = time / seconds + random(number + longest);
	vec2 chance = number + floor(age) * 0.731;
	vec2 start = floor(vec2(random(chance), random(chance + 5.3)) * (area - vec2(longest, 0.0)));
	float width = longest * sin(fract(age) * PI);
	float from_middle = abs(inside.x + 0.5 - start.x - longest / 2.0);
	return inside.y == start.y && from_middle < width / 2.0;
}


void fragment() {
	vec2 block = floor(world / PIXEL);
	float time = floor(TIME * STEPS_PER_SECOND) / STEPS_PER_SECOND;
	if (is_ripple(block, vec2(25.0, 11.0), 7.0, 3.5, time)) {
		COLOR.rgb = light.rgb;
	} else if (is_ripple(block, vec2(19.0, 7.0), 10.0, 6.0, time)) {
		COLOR.rgb = dark.rgb;
	}
}
