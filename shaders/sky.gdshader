shader_type canvas_item;
// Poente parado no tempo: ouro no horizonte, brasa no meio e noite no alto, em 9 tons.

uniform vec2 area = vec2(640.0, 360.0);
uniform vec2 sun = vec2(320.0, 74.0);
uniform float horizon = 260.0;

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
	vec2 q = vec2(px.x / 150.0, px.y / 22.0);
	float t = floor(TIME * 12.0) / 12.0 * 0.05;
	vec2 bend = vec2(cloud(q + t), cloud(q * 1.2 - t + 4.0));
	float v = cloud(q + bend * 1.9 + vec2(t * 1.6, 0.0));
	float d = distance(px, sun);
	float low = clamp(px.y / horizon, 0.0, 1.0);
	float light = v * 0.42 + low * low * 0.72 - 0.14;
	light += 0.30 * exp(-d / 95.0);
	float level = clamp(floor(light * 9.0 + bayer(px) * 0.9), 0.0, 8.0);
	vec3 tones[9] = vec3[](
		vec3(0.067, 0.055, 0.102), vec3(0.122, 0.071, 0.133), vec3(0.204, 0.086, 0.149),
		vec3(0.318, 0.110, 0.145), vec3(0.463, 0.153, 0.129), vec3(0.627, 0.239, 0.122),
		vec3(0.792, 0.376, 0.153), vec3(0.910, 0.553, 0.231), vec3(0.980, 0.757, 0.412));
	COLOR = vec4(tones[int(level)], 1.0);
}
