shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Peças planas da interface: ferro, couro, papel, tinta e carimbos.

uniform int kind = 0;
uniform vec2 size = vec2(192.0);
uniform float seed = 1.0;
uniform vec3 tint : source_color = vec3(0.45, 0.15, 0.2);
uniform sampler2D art : filter_linear;

const vec3 INK = vec3(0.035, 0.030, 0.042);
const vec3 PAPER = vec3(0.735, 0.655, 0.530);
const vec3 IRON = vec3(0.36, 0.32, 0.36);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7)) + seed) * 43758.5453);
}
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) {
	return vnoise(p) * 0.5 + vnoise(p * 2.1 + 7.0) * 0.28 + vnoise(p * 4.3 + 3.0) * 0.15 + vnoise(p * 9.0) * 0.07;
}
float astro(vec2 p, float r) {
	p = abs(p) / r;
	return pow(p.x, 0.52) + pow(p.y, 0.52) - 1.0;
}
float seg(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0));
}
float rect(vec2 p, vec2 b) {
	vec2 q = abs(p) - b;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0);
}
float coffin(vec2 p) {
	float x = abs(p.x);
	return max(max(abs(p.y) - 0.92, x - 0.58 + max(p.y + 0.38, 0.0) * 0.19), x - 0.58 + max(-0.38 - p.y, 0.0) * 0.42);
}
float eye(vec2 p) {
	return max(length(p - vec2(0.0, -0.75)), length(p - vec2(0.0, 0.75))) - 1.2;
}
float skull(vec2 p) {
	float x = abs(p.x);
	float d = min(length((p - vec2(0.0, -0.2)) * vec2(1.0, 1.08)) - 0.72, rect(p - vec2(0.0, 0.52), vec2(0.36, 0.32)) - 0.06);
	d = max(d, 0.23 - length((vec2(x, p.y) - vec2(0.3, -0.1)) * vec2(0.95, 1.0)));
	d = max(d, -(max(x * 1.6 + (0.18 - p.y) * 0.6 - 0.12, abs(p.y - 0.24) - 0.12)));
	d = max(d, 0.035 - max(abs(abs(x - 0.13) - 0.0), 0.62 - p.y));
	return d;
}
float drop(vec2 p, float w) {
	// Chama: base cheia, ponta torta.
	float t = (p.y + 0.95) / 1.85;
	if (t < 0.0 || t > 1.0) {
		return 1.0;
	}
	float lean = 0.24 * sin(t * 5.2) * (1.0 - t);
	return abs(p.x - lean) - w * 1.75 * pow(t, 1.15) * sqrt(1.0 - t);
}
float sigil(vec2 p) {
	float d = min(abs(length(p) - 0.52), min(max(abs(p.x), abs(p.y) - 0.95), max(abs(p.y), abs(p.x) - 0.78)));
	return min(d - 0.055, abs(length(p) - 0.2) - 0.035);
}

void fragment() {
	vec2 px = UV * size;
	vec2 c = px - size * 0.5;
	vec2 half_s = size * 0.5;
	float g1 = fbm(px / 34.0);
	float g2 = vnoise(px / 3.4);
	float g3 = vnoise(px / 1.6 + 30.0);
	vec2 wob = (vec2(vnoise(px / 15.0), vnoise(px / 15.0 + 70.0)) - 0.5) * 3.2 + (vec2(vnoise(px / 5.0), vnoise(px / 5.0 + 40.0)) - 0.5) * 1.6;
	vec2 w = c + wob;
	vec3 col = INK;
	float a = 0.0;

	if (kind == 0) {
		// Painel: couro sobre ferro, filete duplo e estrela em cada canto.
		float d = rect(w, half_s - 7.0);
		a = 0.955 * (1.0 - smoothstep(-0.5, 1.0, d));
		col = mix(vec3(0.050, 0.044, 0.058), vec3(0.092, 0.080, 0.098), g1) * (0.9 + 0.2 * g3);
		col *= 1.0 - 0.28 * smoothstep(0.52, 0.56, fbm(px / 60.0 + 9.0));
		if (d > -2.6) {
			col = IRON * (0.55 + 0.5 * g1) * step(0.34, g1 * 0.6 + g2 * 0.4);
		}
		float in_line = abs(d + 9.0) - 0.7;
		vec2 corner = half_s - 7.0 - abs(c);
		float star = astro(corner - 9.0, 17.0);
		if (in_line < 0.0 && g2 + g1 > 0.62 && min(corner.x, corner.y) > 8.0 && star > 0.25) {
			col = IRON * 0.62;
		}
		if (star < 0.16) {
			col = star < 0.0 ? (star < -0.55 ? INK : vec3(0.44, 0.37, 0.42) * (0.75 + 0.5 * g1)) : INK;
			a = max(a, 0.98);
		}
	} else if (kind >= 1 && kind <= 4) {
		// Botão: pincelada de tinta. 1 normal, 2 aceso, 3 apertado, 4 apagado.
		float ragged = (fbm(vec2(px.x / 9.0, px.y / 60.0)) - 0.5) * 7.0;
		float ends = (fbm(vec2(px.x / 90.0, px.y / 3.0)) - 0.5) * 34.0;
		float d = max(abs(c.y) - half_s.y + 9.0 + ragged, abs(c.x) - half_s.x + 15.0 + ends);
		float streak = fbm(vec2(px.x / 120.0, px.y / 2.6));
		vec3 body = kind == 1 ? vec3(0.135, 0.120, 0.145) : (kind == 2 ? vec3(0.36, 0.105, 0.155) : (kind == 3 ? vec3(0.24, 0.065, 0.105) : vec3(0.085, 0.078, 0.092)));
		col = body * (0.72 + 0.55 * streak) * (0.92 + 0.16 * g3);
		a = d < 0.0 ? (kind == 4 ? 0.75 : 0.97) : 0.0;
		if (d < 0.0 && d > -8.0 && streak < 0.40) {
			a *= 0.35;
		}
		float rule = abs(abs(c.y) - half_s.y + 13.0) - 0.7;
		if (kind != 4 && rule < 0.0 && abs(c.x) < half_s.x - 34.0 && g2 > 0.28) {
			col = kind == 1 ? IRON * 0.78 : vec3(0.68, 0.42, 0.44);
		}
	} else if (kind == 5) {
		// Foco: estrela em cada ponta e fio arcano.
		float s1 = min(astro(c - vec2(half_s.x - 13.0, 0.0), 13.0), astro(c + vec2(half_s.x - 13.0, 0.0), 13.0));
		float rule = abs(abs(w.y) - half_s.y + 5.0) - 1.0;
		vec3 v = vec3(0.60, 0.47, 0.95);
		if (rule < 0.0 && abs(c.x) < half_s.x - 26.0) {
			col = v * 0.9;
			a = 0.35 + 0.6 * step(0.3, g2);
		}
		if (s1 < 0.12) {
			col = s1 < 0.0 ? v : INK;
			a = 1.0;
		}
	} else if (kind == 6) {
		// Papel de jornal: fibras, manchas, borda rasgada.
		float torn = (fbm(px / 7.0) - 0.5) * 8.0 + (fbm(px / 40.0 + 5.0) - 0.5) * 8.0;
		float d = rect(c, half_s - 9.0) + torn;
		col = PAPER * (0.84 + 0.24 * g1) * (0.95 + 0.09 * g3);
		col = mix(col, vec3(0.42, 0.32, 0.23), 0.45 * smoothstep(-26.0, 0.0, d));
		col = mix(col, vec3(0.50, 0.40, 0.29), 0.35 * smoothstep(0.55, 0.68, fbm(px / 48.0 + 17.0)));
		a = d < 0.0 ? 1.0 : 0.0;
		float rule = rect(w, half_s - 26.0);
		if ((abs(rule) < 1.3 || abs(rule + 5.0) < 0.6) && g2 > 0.2) {
			col = mix(col, INK, 0.8);
		}
	} else if (kind == 7 || kind == 8 || kind == 9) {
		// Carta: 7 frente em papel, 8 verso em couro, 9 verso pequeno por naipe.
		float r = kind == 9 ? 5.0 : 12.0;
		float d = rect(c + wob * 0.6, half_s - 3.0 - r) - r;
		a = 1.0 - smoothstep(-0.6, 0.6, d);
		float k = kind == 9 ? 0.55 : 1.0;
		if (kind == 7) {
			col = PAPER * (0.84 + 0.26 * g1) * (0.95 + 0.09 * g3);
			col = mix(col, vec3(0.33, 0.25, 0.18), 0.75 * smoothstep(-15.0, 1.0, d + (g1 - 0.5) * 12.0));
			col = mix(col, vec3(0.50, 0.40, 0.29), 0.3 * smoothstep(0.55, 0.66, fbm(px / 40.0 + 17.0)));
			if (abs(d + 13.0) < 1.5 || abs(d + 18.0) < 0.7) {
				col = mix(INK, col, step(g2, 0.18));
			}
		} else {
			col = mix(tint * 0.20, tint * 0.42, g1) * (0.85 + 0.3 * g3);
			float net = min(abs(fract((c.x + c.y) / (30.0 * k)) - 0.5), abs(fract((c.x - c.y) / (30.0 * k)) - 0.5));
			if (net < 0.035 && g2 > 0.25) {
				col = tint * 0.62;
			}
			if (abs(d + 12.0 * k) < 1.6 * k + 0.4 || abs(d + 18.0 * k) < 0.8) {
				col = vec3(0.55, 0.47, 0.42) * (0.7 + 0.5 * g1);
			}
			if (d > -9.0 * k) {
				col = tint * 0.22;
			}
			float disc = length(c) - (kind == 9 ? 25.0 : 98.0);
			if (disc < 0.0) {
				col = INK * 1.3;
			}
			if (abs(disc) < 2.0 * k) {
				col = vec3(0.55, 0.47, 0.42) * (0.7 + 0.5 * g1);
			}
			if (kind == 8) {
				float s1 = astro(c, 92.0);
				if (s1 < 0.0) {
					col = vec3(0.52, 0.45, 0.42) * (0.65 + 0.6 * g1);
				}
				if (length(w) < 33.0) {
					col = INK;
				}
				float sg = sigil(w / 30.0);
				if (sg < 0.0) {
					col = vec3(0.60, 0.44, 0.98);
				}
			}
		}
		if (abs(d) < 1.6) {
			col = INK;
		}
	} else if (kind == 10) {
		// Lugar da carta na mesa: só um riscado de giz.
		float d = rect(w, half_s - 16.0);
		vec2 corner = half_s - 16.0 - abs(c);
		bool keep = max(corner.x, corner.y) < 1000.0 && (corner.x < 60.0 || corner.y < 60.0) && (corner.x > -4.0);
		if (abs(d) < 2.4 && keep && g2 > 0.3) {
			col = PAPER;
			a = 0.9;
		}
		if (astro(c, 26.0) < 0.0) {
			col = PAPER * 0.8;
			a = 0.55 * step(0.3, g2);
		}
	} else if (kind == 11) {
		// Selo do calibre.
		float d = length(w) - half_s.x + 6.0;
		a = 1.0 - smoothstep(-0.6, 0.6, d);
		col = d > -4.0 || abs(d + 8.0) < 0.9 ? INK : PAPER * (0.95 + 0.25 * g1);
	} else if (kind == 12) {
		// Traço de pincel entre etapas e sob títulos.
		float d = abs(w.y) - (half_s.y - 4.0) * (1.0 - pow(abs(c.x) / half_s.x, 2.0)) * (0.55 + 0.6 * fbm(vec2(px.x / 20.0, 2.0)));
		a = d < 0.0 ? 1.0 : 0.0;
		col = vec3(1.0);
	} else if (kind == 13) {
		// Tarja: tinta seca, sem filete, para blocos pequenos.
		float ragged = (fbm(px / 8.0) - 0.5) * 7.0 + (fbm(px / 30.0 + 4.0) - 0.5) * 6.0;
		float d = rect(c, half_s - 8.0) + ragged;
		col = mix(vec3(0.050, 0.044, 0.058), vec3(0.085, 0.074, 0.092), g1) * (0.9 + 0.2 * g3);
		a = d < 0.0 ? 0.93 : 0.0;
	} else if (kind == 14) {
		// Baforada de fumaça.
		float d = length(c) / half_s.x + (fbm(px / 26.0) - 0.5) * 1.1;
		a = smoothstep(0.85, 0.35, d) * (0.55 + 0.45 * fbm(px / 12.0));
		col = vec3(1.0);
	} else if (kind == 40) {
		// Letreiro: tipos de madeira gastos.
		vec4 t = texture(art, UV + wob * 0.35 / size);
		float body = t.a;
		float edge = texture(art, UV + (wob * 0.35 + vec2(-2.4, -2.4)) / size).a;
		float drop_s = max(texture(art, UV + (wob * 0.35 - vec2(4.0, 5.0)) / size).a, texture(art, UV + (wob * 0.35 - vec2(8.0, 10.0)) / size).a);
		float near = 0.0;
		for (int i = 0; i < 12; i++) {
			near = max(near, texture(art, UV + (wob + vec2(cos(float(i) * 0.5236), sin(float(i) * 0.5236)) * 5.0) / size).a);
		}
		float worn = smoothstep(0.60, 0.66, fbm(px / 13.0) * 0.6 + g2 * 0.36);
		vec3 face = mix(PAPER * 1.12, PAPER * 0.62, smoothstep(0.25, 0.8, UV.y + (g1 - 0.5) * 0.7)) * (0.9 + 0.2 * g3);
		col = INK;
		a = max(near, drop_s);
		if (drop_s > 0.5) {
			col = vec3(0.26, 0.075, 0.12) * (0.7 + 0.5 * g1);
		}
		if (near > 0.5) {
			col = INK;
		}
		if (body > 0.5) {
			col = mix(face, INK * 2.0, worn);
			if (edge < 0.5) {
				col = PAPER * 1.3;
			}
		}
	} else {
		// Carimbos: silhueta branca para tingir na tela.
		vec2 q = w / half_s * 1.12;
		float d = 1.0;
		if (kind == 20) {
			d = min(max(abs(q.x) - 0.36, abs(q.y - 0.42) - 0.46), max(length((q - vec2(0.0, -0.08)) * vec2(1.0, 0.44)) - 0.36, q.y - 0.02));
			d = min(d, rect(q - vec2(0.0, 0.92), vec2(0.44, 0.05)));
			d = max(d, 0.04 - abs(q.y - 0.0));
			d = max(d, 0.03 - abs(q.y - 0.74));
		} else if (kind == 21) {
			d = max(eye(q * 1.18), 0.34 - length(q));
			d = min(d, max(length(q) - 0.27, 0.055 - abs(q.x) + max(abs(q.y) - 0.2, 0.0)));
			for (int i = 0; i < 5; i++) {
				float x = (float(i) - 2.0) * 0.36;
				d = min(d, seg(q, vec2(x, -0.52 + x * x * 0.32), vec2(x * 1.35, -0.86 + x * x * 0.36)) - 0.04);
			}
		} else if (kind == 22) {
			d = max(coffin(q), -(abs(coffin(q) + 0.13) - 0.03) * -1.0 < 0.0 ? coffin(q) : 0.0);
			d = abs(coffin(q) + 0.15) < 0.035 ? 0.1 : coffin(q);
			float cr = min(rect(q - vec2(0.0, -0.05), vec2(0.06, 0.48)), rect(q - vec2(0.0, -0.25), vec2(0.24, 0.06)));
			d = max(d, -cr);
		} else if (kind == 23) {
			d = skull(q);
		} else if (kind == 24) {
			d = max(drop(q, 0.78), -drop((q - vec2(0.05, 0.42)) * 2.1, 0.7));
		} else if (kind == 25) {
			d = max(drop((q + vec2(0.0, 0.12)) * 1.12, 0.72), -drop((q - vec2(0.03, 0.36)) * 2.3, 0.7));
			d = min(d, min(seg(q, vec2(-0.75, 0.92), vec2(0.75, 0.66)), seg(q, vec2(-0.75, 0.66), vec2(0.75, 0.92))) - 0.085);
		} else if (kind == 26) {
			d = sigil(q);
		} else if (kind == 27) {
			d = astro(q, 1.0);
		}
		d += (g2 - 0.5) * 0.07;
		a = 1.0 - smoothstep(-0.015, 0.03, d);
		a *= 1.0 - 0.75 * smoothstep(0.62, 0.68, fbm(px / 12.0) * 0.7 + g3 * 0.3);
		col = vec3(1.0);
	}
	COLOR = vec4(col, a);
}
