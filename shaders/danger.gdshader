shader_type canvas_item;
// Poucas almas: vinho escorrendo das bordas, no ritmo do coração.

uniform vec2 area = vec2(1280.0, 720.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec2 p = UV * area;
	float n = vnoise(p / 60.0) * 0.6 + vnoise(p / 18.0) * 0.4;
	float d = distance(UV, vec2(0.5)) * 1.41 + (n - 0.5) * 0.22;
	float beat = 0.8 + 0.2 * sin(TIME * 3.0);
	COLOR = vec4(0.30, 0.055, 0.10, smoothstep(0.74, 1.05, d) * 0.85 * beat);
}
