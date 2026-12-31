shader_type canvas_item;
// Carta como placa em 3D: cada pixel da tela lança um raio contra o plano girado.

uniform vec2 canvas = vec2(92.0, 120.0);
uniform vec2 rot = vec2(0.0);          // x: inclina para cima/baixo, y: gira para os lados
uniform float glow = 0.0;
uniform float dim = 0.0;
uniform vec4 glow_color : source_color = vec4(1.0, 0.9, 0.55, 1.0);

const float EYE = 260.0;

void fragment() {
	vec2 s = (UV - 0.5) * canvas;
	float cx = cos(rot.x);
	float sx = sin(rot.x);
	float cy = cos(rot.y);
	float sy = sin(rot.y);
	vec3 right = vec3(cy, 0.0, -sy);
	vec3 down = vec3(sx * sy, cx, sx * cy);
	vec3 normal = cross(right, down);
	vec3 ray = vec3(s, EYE);
	float facing = dot(ray, normal);
	float t = EYE * normal.z / (abs(facing) < 0.001 ? 0.001 : facing);
	vec3 hit = vec3(0.0, 0.0, -EYE) + ray * t;
	vec2 uv = vec2(dot(hit, right), dot(hit, down)) / canvas + 0.5;

	vec4 c = vec4(0.0);
	if (uv.x >= 0.0 && uv.y >= 0.0 && uv.x <= 1.0 && uv.y <= 1.0 && t > 0.0) {
		c = texture(TEXTURE, uv);
	}
	if (c.a > 0.5) {
		// Brilho em faixas que corre pela carta conforme ela inclina.
		float band = uv.x + uv.y * 0.45 - 0.72 - rot.y * 1.6 + rot.x * 0.8;
		float shine = step(abs(band), 0.07) * 0.6 + step(abs(band + 0.14), 0.025) * 0.4;
		c.rgb += vec3(1.0, 0.85, 0.6) * shine * min(length(rot) * 1.1, 0.28);
		c.rgb *= 1.0 - clamp(abs(rot.y) * 0.45, 0.0, 0.6);
		c.rgb = mix(c.rgb, vec3(dot(c.rgb, vec3(0.3, 0.5, 0.2))) * 0.5, dim);
	} else if (glow > 0.0) {
		vec2 px = 1.6 / canvas;
		float near = texture(TEXTURE, uv + vec2(px.x, 0.0)).a + texture(TEXTURE, uv - vec2(px.x, 0.0)).a
			+ texture(TEXTURE, uv + vec2(0.0, px.y)).a + texture(TEXTURE, uv - vec2(0.0, px.y)).a;
		if (near > 0.5) {
			c = vec4(glow_color.rgb, glow);
		}
	}
	COLOR = c;
}
