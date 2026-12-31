shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
// Boneco do mapa: luz em três degraus, como tinta, e um fio de contraluz.

uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 rim : source_color = vec4(0.7, 0.6, 0.95, 1.0);
uniform float ember = 0.0;      // 1: a peça brilha sozinha

void fragment() {
	ALBEDO = tint.rgb * (1.0 - ember);
	float edge = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	EMISSION = tint.rgb * mix(0.20, 1.0, ember) + rim.rgb * smoothstep(0.66, 0.8, edge) * smoothstep(0.55, 0.1, NORMAL.y) * 0.30 * (1.0 - ember);
}

void light() {
	float d = dot(NORMAL, LIGHT) * ATTENUATION;
	float step3 = 0.18 * smoothstep(-0.25, -0.2, d) + 0.42 * smoothstep(0.12, 0.18, d) + 0.4 * smoothstep(0.62, 0.68, d);
	DIFFUSE_LIGHT += step3 * LIGHT_COLOR * 0.62;
}
