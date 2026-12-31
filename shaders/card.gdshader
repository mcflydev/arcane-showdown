shader_type canvas_item;
// Carta como placa em 3D: cada ponto da tela lança um raio contra o plano girado.

uniform vec2 canvas = vec2(172.0, 224.0);   // área desenhada, com folga para a carta girar
uniform vec2 card = vec2(132.0, 184.0);
uniform vec2 rot = vec2(0.0);               // x: inclina para cima/baixo, y: gira para os lados
uniform float glow = 0.0;
uniform float dim = 0.0;
uniform vec4 glow_color : source_color = vec4(0.65, 0.52, 0.95, 1.0);

const float EYE = 520.0;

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
	vec2 p = vec2(dot(hit, right), dot(hit, down));
	vec2 uv = clamp(p / card + 0.5, 0.0, 1.0);

	vec4 c = texture(TEXTURE, uv);
	vec2 q = abs(p) - card * 0.5 + 7.0;
	float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - 7.0;
	float inside = t > 0.0 ? 1.0 - smoothstep(-0.8, 0.4, d) : 0.0;
	c.a *= inside;
	// Luz de vela que corre pelo papel conforme a carta inclina.
	float band = uv.x + uv.y * 0.45 - 0.72 - rot.y * 1.6 + rot.x * 0.8;
	c.rgb += vec3(0.9, 0.78, 0.62) * exp(-band * band * 40.0) * min(length(rot) * 0.6, 0.16);
	c.rgb *= 1.0 - clamp(abs(rot.y) * 0.45, 0.0, 0.6);
	c.rgb = mix(c.rgb, vec3(dot(c.rgb, vec3(0.3, 0.5, 0.2))) * 0.42, dim);
	float edge = glow * (smoothstep(-0.5, 0.5, d) * (1.0 - smoothstep(2.6, 3.6, d)) + 0.35 * exp(-max(d, 0.0) * 0.28) * step(0.0, d));
	COLOR = mix(c, vec4(glow_color.rgb, 1.0), clamp(edge, 0.0, 1.0) * (1.0 - c.a));
	COLOR.a = max(c.a, clamp(edge, 0.0, 1.0) * step(0.0, t));
}
