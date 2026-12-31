shader_type canvas_item;
// Troca de tela: tinta preta que se recolhe e revela a próxima cena.

uniform float cover = 0.0;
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
	float n = vnoise(p / 150.0) * 0.50 + vnoise(p / 46.0 + 9.0) * 0.28 + vnoise(p / 13.0) * 0.14 + vnoise(p / 4.0) * 0.08;
	n = n * 0.75 + 0.25 * (1.0 - distance(UV, vec2(0.5)));
	float k = mix(-0.05, 1.0, cover);
	COLOR = vec4(0.035, 0.030, 0.042, smoothstep(n - 0.05, n, k));
}
