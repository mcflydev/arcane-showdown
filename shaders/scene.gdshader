shader_type canvas_item;
// Cenário pintado com vida: a profundidade desloca com o mouse, a névoa anda e os lampiões tremem.

uniform sampler2D depth_map : filter_linear;
uniform vec2 area = vec2(1280.0, 720.0);
uniform vec2 drift = vec2(0.0);
uniform float dark = 0.0;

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
	// Preenche a tela sem esticar, com folga para o deslocamento.
	float ratio = area.x / area.y * 9.0 / 16.0;
	vec2 uv = (UV - 0.5) * (ratio > 1.0 ? vec2(1.0, 1.0 / ratio) : vec2(ratio, 1.0)) * 0.96 + 0.5;
	float d = texture(depth_map, uv).r;
	uv += drift * vec2(0.034, 0.020) * (1.0 - d);
	vec3 c = texture(TEXTURE, uv).rgb;
	vec2 m = texture(depth_map, uv).rg;
	float beat = 0.6 * sin(TIME * 7.0 + uv.x * 30.0) + 0.4 * sin(TIME * 17.3 + uv.x * 11.0);
	c *= 1.0 + 0.16 * smoothstep(0.02, 0.5, m.g) * beat;
	vec2 q = vec2(uv.x * 5.0 - TIME * 0.035, uv.y * 11.0 + sin(TIME * 0.05 + uv.x * 4.0));
	float veil = vnoise(q) * 0.6 + vnoise(q * 2.3 + TIME * 0.04) * 0.4;
	float where = smoothstep(0.30, 0.70, m.r) * smoothstep(0.25, 0.75, uv.y);
	c = mix(c, c * 0.6 + vec3(0.135, 0.110, 0.145), smoothstep(0.42, 0.8, veil) * where * 0.55);
	// Bordas caindo no escuro, para a interface respirar.
	vec2 e = UV - 0.5;
	c *= 1.0 - 0.75 * smoothstep(0.18, 0.62, dot(e, e) * 1.35);
	COLOR = vec4(c * (1.0 - dark), 1.0);
}
