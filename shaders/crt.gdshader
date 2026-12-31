shader_type canvas_item;
// Tela de tubo: linhas de varredura por pixel de arte, brilho vazado e cantos escuros.

uniform sampler2D screen : hint_screen_texture, filter_linear;
uniform float rows = 360.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 from_center = uv - 0.5;
	float edge = dot(from_center, from_center);
	vec2 split = from_center * edge * 0.006;
	vec3 c = vec3(texture(screen, uv + split).r, texture(screen, uv).g, texture(screen, uv - split).b);

	// Só o que é claro vaza luz em volta.
	vec3 leak = vec3(0.0);
	vec2 step_px = vec2(1.0 / (rows * 1.78), 1.0 / rows) * 1.7;
	for (int i = 0; i < 8; i++) {
		float a = float(i) * 0.7854;
		vec3 s = texture(screen, uv + vec2(cos(a), sin(a)) * step_px * (1.0 + float(i & 1))).rgb;
		leak += max(s - 0.45, vec3(0.0));
	}
	c += leak * 0.085;

	float line = fract(uv.y * rows);
	c *= mix(1.0, 0.86, smoothstep(0.55, 0.95, line));
	c *= 1.04 - edge * 0.85;
	COLOR = vec4(c, 1.0);
}
