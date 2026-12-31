shader_type canvas_item;
// Céu de sangue: nuvens em redemoinho, presas à grade de pixels e a 7 tons.

uniform vec2 area = vec2(640.0, 360.0);
uniform vec2 moon = vec2(320.0, 74.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float cloud(vec2 p) {
	return noise(p) * 0.55 + noise(p * 2.1 + 7.0) * 0.28 + noise(p * 4.3 + 3.0) * 0.17;
}

float bayer(vec2 p) {
	ivec2 q = ivec2(p) & ivec2(3);
	int m[16] = int[](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(m[q.y * 4 + q.x]) + 0.5) / 16.0 - 0.5;
}

void fragment() {
	vec2 px = floor(UV * area);
	vec2 q = vec2(px.x / 110.0, px.y / 42.0);
	float t = floor(TIME * 12.0) / 12.0 * 0.05;
	vec2 bend = vec2(cloud(q + t), cloud(q * 1.2 - t + 4.0));
	float v = cloud(q + bend * 1.9 + vec2(t * 1.6, 0.0));
	float d = distance(px, moon);
	float light = v * 0.72 + px.y / area.y * 0.30 - 0.16;
	light += 0.42 * exp(-d / 85.0);
	float level = clamp(floor(light * 7.0 + bayer(px) * 0.9), 0.0, 6.0);
	vec3 tones[7] = vec3[](
		vec3(0.043, 0.027, 0.047), vec3(0.082, 0.039, 0.067), vec3(0.133, 0.047, 0.078),
		vec3(0.204, 0.059, 0.082), vec3(0.302, 0.075, 0.086), vec3(0.427, 0.102, 0.094),
		vec3(0.576, 0.157, 0.110));
	COLOR = vec4(tones[int(level)], 1.0);
}
