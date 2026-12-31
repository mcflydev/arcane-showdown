shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Tinta: transforma a escultura em ilustração. Sombras em preto, contorno irregular,
// arestas gastas e papel áspero. Todo desenho do jogo passa por aqui.

uniform sampler2D ga : filter_nearest;
uniform sampler2D gb : filter_nearest;
uniform vec2 size = vec2(1280.0);
uniform int mode = 0;       // 0 retrato, 1 xilogravura (carta), 2 objeto solto, 3 cenário
uniform vec3 accent : source_color = vec3(0.45, 0.3, 0.85);
uniform vec3 fog : source_color = vec3(0.42, 0.32, 0.43);
uniform vec3 moon = vec3(0.55, -0.5, 0.14);
uniform float seed = 1.0;
uniform vec4 rune_a = vec4(0.0);  // x, y, altura, giro (coordenadas de -1 a 1)
uniform vec4 lamp = vec4(0.0);    // clarão quente: x, y, raio, força
uniform vec4 rune_b = vec4(0.0);

const vec3 INK = vec3(0.035, 0.030, 0.042);
const vec3 PAPER = vec3(0.735, 0.655, 0.530);
const vec3 BASE[14] = vec3[](
	vec3(0.74, 0.67, 0.56), vec3(0.58, 0.44, 0.42), vec3(0.35, 0.26, 0.23), vec3(0.225, 0.205, 0.25),
	vec3(0.38, 0.13, 0.17), vec3(0.27, 0.29, 0.27), vec3(0.30, 0.215, 0.41), vec3(0.42, 0.41, 0.47),
	vec3(0.53, 0.43, 0.32), vec3(0.35, 0.54, 0.54), vec3(0.47, 0.50, 0.50), vec3(0.54, 0.50, 0.49),
	vec3(0.33, 0.26, 0.24), vec3(0.14, 0.125, 0.16));
const vec3 FIRES[5] = vec3[](vec3(0.78, 0.23, 0.29), vec3(0.89, 0.67, 0.38), vec3(0.50, 0.76, 0.74),
	vec3(0.50, 0.76, 0.74), vec3(0.57, 0.40, 0.98));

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
int mat_at(vec2 px) {
	return int(texture(ga, clamp(px / size, 0.0, 1.0)).r * 255.0 + 0.5);
}
float deep_at(vec2 px) {
	return texture(ga, clamp(px / size, 0.0, 1.0)).b;
}
float seg(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0));
}

// Coluna de sinais arcanos: haste e traços cruzados.
float runes(vec2 v, vec4 r) {
	if (r.z <= 0.0) {
		return 10.0;
	}
	vec2 q = v - r.xy;
	float c = cos(r.w);
	float s = sin(r.w);
	q = vec2(c * q.x - s * q.y, s * q.x + c * q.y);
	float u = r.z / 6.0;
	float d = seg(q, vec2(0.0, -r.z), vec2(0.0, r.z));
	for (int i = 0; i < 6; i++) {
		float y = -r.z + (float(i) + 0.5) * 2.0 * u;
		float k = hash(vec2(float(i), 3.0));
		vec2 a = vec2(-0.45 * u, y + (k - 0.5) * u);
		vec2 b = vec2(0.45 * u, y - (hash(vec2(float(i), 9.0)) - 0.5) * u);
		d = min(d, seg(q, a, b));
		if (k > 0.55) {
			d = min(d, seg(q, b, vec2(0.1 * u, y + 0.7 * u)));
		}
		if (i == 2) {
			d = min(d, abs(length(q - vec2(0.0, y)) - 0.55 * u));
		}
	}
	return d;
}

// Estrela de quatro pontas: a marca de Última Graça.
float astro(vec2 p, float r) {
	p = abs(p) / r;
	return pow(p.x, 0.52) + pow(p.y, 0.52) - 1.0;
}

// Fundo do medalhão: névoa, lua de sangue e cidade em silhueta.
vec3 medallion(vec2 v, vec2 px, float scale) {
	float mist = fbm(px * scale / 210.0 + seed) * 0.8 + fbm(px * scale / 60.0) * 0.35;
	vec3 c = mix(fog * 0.26, fog * 1.15, clamp(mist * 0.85 + v.y * 0.35 + v.x * 0.12 - 0.12, 0.0, 1.0));
	float md = length(v - moon.xy) - moon.z + (fbm(px * scale / 30.0) - 0.5) * 0.008;
	if (md < 0.0) {
		c = mix(vec3(0.60, 0.27, 0.32), vec3(0.42, 0.20, 0.26), smoothstep(0.42, 0.62, fbm(px * scale / 38.0 + 4.0)));
	}
	c += vec3(0.30, 0.12, 0.16) * 0.5 * exp(-max(md, 0.0) * 7.0) * step(0.0, md);
	for (int l = 0; l < 2; l++) {
		float cell = l == 0 ? 0.13 : 0.19;
		float x = v.x / cell + float(l) * 3.7 + seed;
		float id = floor(x);
		float f = abs(fract(x) - 0.5);
		float kind = hash(vec2(id, float(l)));
		float top = 0.42 - kind * (l == 0 ? 0.42 : 0.28);
		if (kind > 0.72) {
			top = mix(top - 0.22, top + 0.12, smoothstep(0.0, 0.3, f));
		} else if (kind > 0.35) {
			top += f * 0.22;
		}
		if (f < 0.42 && v.y > top + (fbm(px * scale / 9.0) - 0.5) * 0.02) {
			c = mix(c, l == 0 ? fog * 0.42 : fog * 0.17, 0.92);
		}
	}
	return c;
}

void fragment() {
	vec2 px = UV * size;
	float scale = 1280.0 / size.y;
	vec2 v = (px - size * 0.5) / (size.y * 0.5);
	float g1 = fbm(px * scale / 46.0);
	float g2 = vnoise(px * scale / 4.5);
	float g3 = vnoise(px * scale / 2.2 + 40.0);
	// Mão que treme: a borda nunca é perfeita.
	vec2 wob = (vec2(vnoise(px * scale / 26.0), vnoise(px * scale / 26.0 + 90.0)) - 0.5) * 7.0
		+ (vec2(vnoise(px * scale / 8.0), vnoise(px * scale / 8.0 + 50.0)) - 0.5) * 3.0;
	if (mode >= 3) {
		wob *= 0.45;
	}
	vec2 at = px + wob / scale;
	int m = mat_at(at);
	vec4 a = texture(ga, clamp(at / size, 0.0, 1.0));
	vec3 n = texture(gb, clamp(at / size, 0.0, 1.0)).rgb * 2.0 - 1.0;
	bool solid = m < 255;

	// Contornos.
	float press = 0.45 + 1.1 * vnoise(px * scale / 70.0 + 11.0);
	float outer = (mode >= 3 ? 1.6 : 4.6) * press / scale;
	float inner = (mode >= 3 ? 1.2 : 2.7) * press / scale;
	float line = 0.0;
	bool near_figure = false;
	float glow = 0.0;
	vec3 glow_c = vec3(0.0);
	float gap = mode == 3 ? 0.018 : 0.022;
	for (int i = 0; i < 12; i++) {
		vec2 dir = vec2(cos(float(i) * 0.5236), sin(float(i) * 0.5236));
		int mo = mat_at(at + dir * outer);
		if ((mo < 255) != solid) {
			line = 1.0;
			near_figure = true;
		}
		vec2 qi = at + dir * inner;
		int mi = mat_at(qi);
		if (solid && mi < 255) {
			vec3 ni = texture(gb, clamp(qi / size, 0.0, 1.0)).rgb * 2.0 - 1.0;
			if (mi != m || deep_at(qi) - a.b > gap || dot(ni, n) < 0.45) {
				line = 1.0;
			}
		}
		for (int k = 1; k <= 4; k++) {
			float r = float(k) * (mode == 3 ? 11.0 : 13.0) / scale;
			int mg = mat_at(at + dir * r);
			if (mg >= 20 && mg < 25) {
				float w = (1.0 - float(k) / 5.0) / 20.0;
				glow += w;
				glow_c += FIRES[mg - 20] * w;
			}
		}
	}

	vec3 c = INK;
	float alpha = solid || line > 0.0 ? 1.0 : 0.0;
	float light = a.g + (g1 - 0.5) * 0.34 + (g2 - 0.5) * 0.13 + (g3 - 0.5) * 0.06;
	float hatch = abs(fract((px.x * 0.62 + px.y + (g1 - 0.5) * 30.0) * scale / 8.5) - 0.5) * 2.0;

	if (mode == 1) {
		// Xilogravura de duas cores em papel velho.
		vec2 s = v - vec2(0.0, -0.02);
		float ang = atan(s.y, s.x);
		float ray = abs(fract(ang * 72.0 / 6.2832) - 0.5) * 2.0;
		float away = length(s);
		vec3 paper = PAPER * (0.80 + 0.34 * g1) * (0.95 + 0.10 * g2);
		paper *= 1.0 - 0.45 * smoothstep(0.75, 1.25, length(v * vec2(size.y / size.x, 1.0) * 0.95));
		float sky = step(ray + (g2 - 0.5) * 0.35, 0.10 + 0.75 * smoothstep(0.35, 1.15, away));
		c = mix(paper, INK * 1.4, sky);
		if (abs(away - 0.70) < 0.012) {
			c = INK;
		}
		if (near_figure && !solid) {
			c = paper * 1.05;
		}
		if (solid) {
			bool colored = m == 4 || m == 6 || m == 8 || m == 5 || m >= 20;
			float dark = (m == 3 || m == 13) ? 0.24 : (m == 2 || m == 12 ? 0.08 : 0.0);
			float t = light - dark;
			vec3 lit = colored ? mix(accent, paper, 0.12) * (0.85 + 0.3 * g1) : paper * 1.04;
			if (m >= 20 && m < 25) {
				t = 0.6 + a.g * 0.4;
				lit = mix(accent * 1.15, paper, step(0.86, a.g));
			}
			c = t > 0.50 ? lit : (t > 0.27 ? (hatch > smoothstep(0.24, 0.52, t) ? INK : lit) : INK);
			if (m == 15 || line > 0.0) {
				c = INK;
			}
		}
		c *= 0.93 + 0.12 * g3;
		alpha = 1.0;
	} else {
		if (solid && m >= 20) {
			vec3 f = FIRES[clamp(m - 20, 0, 4)];
			float vein = fbm(vec2(px.x * scale / 16.0, px.y * scale / 70.0));
			c = mode == 0 ? mix(f * 0.30, f, smoothstep(0.35, 0.95, a.g + (vein - 0.5) * 1.1)) : mix(f * 0.70, f * 1.08, smoothstep(0.3, 0.9, a.g + (vein - 0.5) * 0.7));
			if (mode == 3 && m == 21) {
				c = mix(vec3(0.62, 0.22, 0.11), vec3(0.98, 0.74, 0.40), smoothstep(0.35, 0.85, a.g + (vein - 0.5) * 0.6));
			}
			c = mix(c, vec3(1.0, 0.95, 0.9), 0.35 * smoothstep(0.8, 1.0, a.g));
		} else if (solid && m != 15) {
			vec3 b = BASE[clamp(m, 0, 13)];
			if (mode == 0) {
				// Luz de lua: quase tudo é preto, cor só onde ela bate.
				b = mix(vec3(dot(b, vec3(0.35, 0.45, 0.2))), b, 0.74) * ((m == 3 || m == 13) ? 0.62 : 0.80);
				b = mix(b, b * vec3(1.02, 0.90, 1.06), 0.7);
				light -= (m == 3 || m == 13 || m == 6 || m == 5 || m == 2 || m == 12) ? 0.10 : 0.03;
			}
			vec3 dark = mix(INK, b * vec3(0.42, 0.36, 0.48), 0.75);
			c = mix(INK, dark, smoothstep(0.20, 0.27, light));
			if (light > 0.13 && light < 0.24 && hatch > 0.72) {
				c = dark * 0.85;
			}
			c = mix(c, b * 0.70, smoothstep(0.40, 0.47, light));
			if (light > 0.33 && light < 0.44 && hatch > 0.66) {
				c = b * 0.62;
			}
			c = mix(c, b * 1.0, smoothstep(0.60, 0.68, light));
			c = mix(c, min(b * 1.38, vec3(0.86)), smoothstep(0.80, 0.86, light));
		}
		if (solid && mode < 3 && m < 15) {
			// Aresta gasta à esquerda, luz arcana à direita.
			float reach = 5.5 * press / scale;
			vec2 r1 = at + vec2(1.0, -0.45) * (reach * 1.5 + outer);
			vec2 l1 = at + vec2(-0.8, -0.75) * (reach * 0.55 + outer);
			bool open_r = mat_at(r1) == 255 || deep_at(r1) - a.b > 0.09;
			bool open_l = mat_at(l1) == 255 || deep_at(l1) - a.b > 0.05;
			if (open_l && g1 + g2 * 0.35 > 0.55) {
				c = mix(c, BASE[clamp(m, 0, 13)] * 0.7 + vec3(0.24, 0.20, 0.22), 0.8);
			}
			if (open_r && g1 + g2 * 0.3 > 0.52) {
				c = mix(c, accent * 0.9, 0.85);
			}
		}
		if (line > 0.0) {
			c = INK;
		}
		if (mode == 4 && solid) {
			c = mix(c, INK, 0.55 * smoothstep(0.1, 1.0, v.y * v.y + v.x * v.x * 0.18));
		}
		if (mode == 3) {
			// Ar pesado: quanto mais longe, mais névoa.
			float far = solid ? a.b : 1.0;
			float mist = smoothstep(0.24, 0.92, far);
			float low = smoothstep(-0.15, 0.75, v.y) * smoothstep(0.30, 0.6, far) * 0.35;
			vec3 air = fog * (0.62 + 0.55 * g1 * 0.9 + 0.12 * fbm(px * scale / 150.0));
			if (!solid) {
				float swirl = fbm(vec2(px.x * scale / 260.0, px.y * scale / 90.0) + (fbm(px * scale / 160.0) - 0.5) * 2.2);
				float up = smoothstep(0.35, -1.0, v.y);
				c = mix(fog * 1.05, fog * 0.16, clamp(up * 0.95 + (swirl - 0.5) * 0.9, 0.0, 1.0));
				float md = length(v - moon.xy) - moon.z + (g1 - 0.5) * 0.010;
				if (moon.z > 0.0) {
					if (md < 0.0) {
						c = mix(vec3(0.57, 0.30, 0.33), vec3(0.40, 0.20, 0.25), smoothstep(0.44, 0.60, fbm(px * scale / 52.0 + 4.0)));
						c = mix(c, fog * 0.4, smoothstep(0.60, 0.72, swirl) * 0.8);
					} else {
						c += vec3(0.22, 0.10, 0.13) * exp(-md * 5.0) * (0.7 + 0.5 * swirl);
					}
				}
			} else if (m < 20) {
				c = mix(c, air, clamp(mist + low, 0.0, 0.94));
			}
			alpha = 1.0;
		}
		if (solid && m < 15 && lamp.w > 0.0) {
			float reach = length((v - lamp.xy) * vec2(0.8, 1.0)) / lamp.z;
			float close = 1.0 - smoothstep(0.42, 0.62, a.b);
			c += close * c * vec3(0.95, 0.62, 0.36) * lamp.w * exp(-reach * reach * 1.6) + close * vec3(0.05, 0.028, 0.012) * lamp.w * exp(-reach * 2.0) * smoothstep(0.2, 0.7, light + 0.2);
		}
		c += glow_c * (mode == 3 ? 0.55 : 0.42) * (0.75 + 0.5 * g1) * (m >= 20 && m < 25 ? 0.0 : 1.0);

		float rd = min(runes(v + wob * 0.0006, rune_a), runes(v + wob * 0.0006, rune_b));
		if (solid && m < 15) {
			c += accent * 0.5 * exp(-rd * 60.0);
			if (rd < 0.0042 * press + 0.0015 && g2 > 0.22) {
				c = accent * 1.25 + 0.12;
			}
		}

		if (mode == 0) {
			float r = length(v);
			vec3 back = medallion(v, px, scale) * (0.86 + 0.28 * g1) * (0.94 + 0.12 * g3);
			back += glow_c * 0.35;
			bool lower = v.y > 0.34;
			bool in_disc = r < 0.925;
			vec3 paint = in_disc ? back : INK;
			alpha = in_disc ? 1.0 : 0.0;
			if ((solid || line > 0.0) && (in_disc || (!lower && !(m >= 20 && m < 25)))) {
				paint = c;
				alpha = 1.0;
			} else if (!in_disc && glow > 0.0 && !lower) {
				paint = glow_c / max(glow, 0.001) * 0.8;
				alpha = min(glow * 1.6, 0.6);
			}
			// Aro de ferro corroído e quatro estrelas, à frente só embaixo.
			float band = abs(r - 0.935) - 0.014;
			float star = 10.0;
			star = min(star, astro(v - vec2(0.0, 0.93), 0.085));
			star = min(star, astro(v - vec2(0.0, -0.93), 0.085));
			star = min(star, astro(v - vec2(0.93, 0.0), 0.085));
			star = min(star, astro(v - vec2(-0.93, 0.0), 0.085));
			bool over = lower || !(solid || line > 0.0) || (m >= 20 && m < 25);
			if (over && (band < 0.008 || star < 0.25)) {
				paint = INK;
				alpha = 1.0;
				if ((band < 0.0 && g1 * 0.7 + g2 * 0.4 > 0.42) || star < 0.0) {
					paint = mix(vec3(0.33, 0.27, 0.36), accent * 0.75, 0.35) * (0.75 + 0.5 * g1);
				}
				if (star < -0.42) {
					paint = INK;
				}
			}
			c = paint;
		} else if (mode == 2 && !solid && line == 0.0) {
			// Objeto solto: fio claro em volta para se ler no escuro.
			for (int i = 0; i < 12; i++) {
				vec2 dir = vec2(cos(float(i) * 0.5236), sin(float(i) * 0.5236));
				if (mat_at(at + dir * (outer + 16.0 / scale)) < 255) {
					alpha = 1.0;
					c = vec3(0.40, 0.35, 0.36) * (0.8 + 0.4 * g1);
				}
			}
			if (alpha == 0.0 && glow > 0.0) {
				c = glow_c / max(glow, 0.001) * 0.8;
				alpha = min(glow * 1.2, 0.5);
			}
		}
		c *= 0.95 + 0.10 * g3;
	}
	COLOR = vec4(clamp(c, 0.0, 1.0), alpha);
}
