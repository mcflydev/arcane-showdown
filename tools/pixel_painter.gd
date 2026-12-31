extends RefCounted
## Pinta pixel art de verdade: grade fixa, rampas de cor limitadas, luz vinda do
## alto à esquerda, pontilhado (dithering) entre tons e contorno escuro.

const INK := Color("0b070c")
const RAMPS := {
	"bone": ["3b2b2b", "6e5546", "a88c68", "d8c294", "f6ecc8"],
	"skin": ["3a1f1c", "6b3a2b", "9c5f42", "c98f63", "e8bd8a"],
	"leather": ["1d1114", "3a2019", "5e3420", "8a5228", "b97f3e"],
	"coat": ["0e0a10", "1c1620", "2e2632", "463c4a", "655a66"],
	"red": ["2b0a12", "5c1018", "96201e", "c93a26", "f0743a"],
	"green": ["10201a", "1f3d24", "3f6b2c", "74a03a", "b9d65a"],
	"purple": ["1a1030", "35205a", "5c3a8c", "8d63c0", "c9a4ee"],
	"steel": ["17161f", "2f3140", "555b6b", "8a93a0", "cbd3d6"],
	"gold": ["3a1d10", "74401a", "b5772a", "e6b442", "ffe78a"],
	"cyan": ["0c2230", "14505f", "1f8f93", "5ed6c4", "d4fff0"],
	"elf": ["24302c", "47594a", "74876b", "a5b592", "d8dfbc"],
	"cloth": ["3c3848", "6a6470", "9c9590", "cdc4b0", "f2ead2"],
	"wood": ["1c0f12", "3a2018", "5a3420", "7c4c2a", "a3703c"],
	"night": ["0b070c", "1d0f14", "36191b", "572a23", "86442c"],
	"mesa": ["4a1c22", "762d26", "a5452a", "cf6b33", "f2a552"],
}
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

var img: Image
var w := 0
var h := 0
var k := 1  # pixels reais por unidade de desenho
var rng := RandomNumberGenerator.new()


func begin(width: int, height: int, seed_value := 7, detail := 1) -> void:
	k = detail
	w = width
	h = height
	img = Image.create_empty(w * k, h * k, false, Image.FORMAT_RGBA8)
	rng.seed = seed_value


func save(path: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	img.save_png(ProjectSettings.globalize_path(path))


func col(ramp: String, level: int) -> Color:
	return Color(RAMPS[ramp][clampi(level, 0, 4)])


func dith(x: int, y: int) -> float:
	return (BAYER[(y & 3) * 4 + (x & 3)] + 0.5) / 16.0 - 0.5


func put(x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < w * k and y < h * k:
		img.set_pixel(x, y, c)


## Um ponto do desenho, do tamanho que a escala pedir.
func dot(x: int, y: int, c: Color) -> void:
	for yy in k:
		for xx in k:
			put(x * k + xx, y * k + yy, c)


## Fundo de retrato: pôr do sol na cor do personagem, anel de eclipse e mesas ao longe.
func dusk(ramp: String) -> void:
	for y in h * k:
		for x in w * k:
			var v := float(y) / (h * k)
			var lv := 0.1 + 2.7 * v * v + 0.25 * sin(v * 40.0 + sin(x * 0.05 / k) * 2.0) + dith(x, y) * 0.9
			put(x, y, col(ramp, clampi(roundi(lv), 0, 3)))
	halo(32, 24, 25, ramp)
	for x in w * k:
		var u := float(x) / k
		var top := 58.0 - 9.0 * float(u < 12.0) - 5.0 * float(u > 5.0 and u < 9.0) - 12.0 * float(u > 53.0)
		for y in range(int(top * k), h * k):
			put(x, y, INK if (x + y) % 2 else col(ramp, 0))


## Anel de fogo do eclipse.
func halo(cx: float, cy: float, r: float, ramp: String) -> void:
	for y in h * k:
		for x in w * k:
			var d := (Vector2(x + 0.5, y + 0.5) / k - Vector2(cx, cy)).length() - r
			if absf(d) < 0.7:
				put(x, y, col(ramp, 4))
			elif absf(d) < 5.0 and absf(d) / 5.0 + dith(x, y) * 0.9 < 0.5:
				put(x, y, col(ramp, 3))


## Contraluz: ouro do sol à direita e a cor da maldição à esquerda, só na silhueta.
func rim(ramp: String) -> void:
	var src: Image = img.duplicate()
	var solid := func(x: int, y: int) -> bool:
		return x < 0 or x >= w * k or y >= h * k or (y >= 0 and src.get_pixel(x, y).a > 0.0)
	for y in h * k:
		for x in w * k:
			var c := src.get_pixel(x, y)
			if c.a == 0.0 or c.is_equal_approx(INK):
				continue
			if not solid.call(x + 2, y) or not solid.call(x + 1, y - 2):
				put(x, y, col("gold", 4 if dith(x, y) > -0.2 else 3))
			elif not solid.call(x - 2, y):
				put(x, y, col(ramp, 3))


## Escolhe o tom da rampa para uma luz de 0 a 1.
func tone(ramp: String, light: float, x: int, y: int, grain := 0.7) -> Color:
	return col(ramp, roundi(light * 5.0 - 0.5 + dith(x, y) * grain))


## Polígono. pts = [x0, y0, x1, y1, ...]. b = brilho extra.
func P(pts: Array, ramp: String, b := 0.0, outline := true) -> void:
	var poly := PackedVector2Array()
	var lo := Vector2(INF, INF)
	var hi := -lo
	for i in range(0, pts.size(), 2):
		var v := Vector2(pts[i], pts[i + 1]) * k
		poly.append(v)
		lo = lo.min(v)
		hi = hi.max(v)
	var c := (lo + hi) / 2.0
	var half := ((hi - lo) / 2.0).max(Vector2.ONE)
	var grain := 0.75 if minf(half.x, half.y) > 4.0 else 0.3
	_fill(lo, hi, func(q: Vector2) -> bool: return Geometry2D.is_point_in_polygon(q, poly),
		func(q: Vector2) -> float:
			var n := (q - c) / half
			return 0.5 - 0.2 * n.x - 0.26 * n.y + b, ramp, grain, outline)


func PM(pts: Array, ramp: String, b := 0.0, outline := true) -> void:
	P(pts, ramp, b, outline)
	var flip := []
	for i in range(0, pts.size(), 2):
		flip.append(w - float(pts[i]))
		flip.append(pts[i + 1])
	P(flip, ramp, b - 0.08, outline)


## Elipse com volume de esfera.
func E(cx: float, cy: float, rx: float, ry: float, ramp: String, b := 0.0, outline := true) -> void:
	var c := Vector2(cx, cy) * k
	var r := Vector2(rx, ry) * k
	var sun := Vector3(-0.5, -0.65, 0.6).normalized()
	_fill(c - r, c + r, func(q: Vector2) -> bool: return ((q - c) / r).length_squared() <= 1.0,
		func(q: Vector2) -> float:
			var n := (q - c) / r
			var z := sqrt(maxf(0.0, 1.0 - n.length_squared()))
			return 0.4 + 0.5 * Vector3(n.x, n.y, z).dot(sun) + b,
		ramp, 0.75 if minf(rx, ry) > 4.0 else 0.3, outline)


func EM(cx: float, cy: float, rx: float, ry: float, ramp: String, b := 0.0, outline := true) -> void:
	E(cx, cy, rx, ry, ramp, b, outline)
	E(w - cx, cy, rx, ry, ramp, b - 0.08, outline)


## Traço com espessura.
func L(x0: float, y0: float, x1: float, y1: float, wide: float, ramp: String, b := 0.0, outline := true) -> void:
	wide *= k
	var a := Vector2(x0, y0) * k
	var z := Vector2(x1, y1) * k
	var side := (z - a).orthogonal().normalized() * wide / 2.0
	var cap := Vector2(wide, wide) / 2.0
	_fill(a.min(z) - cap, a.max(z) + cap,
		func(q: Vector2) -> bool: return q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, z)) <= wide / 2.0,
		func(q: Vector2) -> float:
			var near := Geometry2D.get_closest_point_to_segment(q, a, z)
			return 0.5 - (q - near).dot(Vector2(0.6, 0.8)) / maxf(side.length(), 0.5) * 0.3 + b,
		ramp, 0.3, outline)


func LM(x0: float, y0: float, x1: float, y1: float, wide: float, ramp: String, b := 0.0, outline := true) -> void:
	L(x0, y0, x1, y1, wide, ramp, b, outline)
	L(w - x0, y0, w - x1, y1, wide, ramp, b, outline)


func _fill(lo: Vector2, hi: Vector2, inside: Callable, light: Callable, ramp: String, grain: float, outline: bool) -> void:
	var x0 := floori(lo.x) - 1
	var y0 := floori(lo.y) - 1
	var mw := ceili(hi.x) + 2 - x0
	var mh := ceili(hi.y) + 2 - y0
	var mask := PackedByteArray()
	mask.resize(mw * mh)
	for y in mh:
		for x in mw:
			if inside.call(Vector2(x0 + x + 0.5, y0 + y + 0.5)):
				mask[y * mw + x] = 1
	for y in mh:
		for x in mw:
			var i := y * mw + x
			if mask[i] == 1:
				put(x0 + x, y0 + y, tone(ramp, light.call(Vector2(x0 + x + 0.5, y0 + y + 0.5)), x0 + x, y0 + y, grain))
			elif outline and ((x > 0 and mask[i - 1] == 1) or (x < mw - 1 and mask[i + 1] == 1) \
					or (y > 0 and mask[i - mw] == 1) or (y < mh - 1 and mask[i + mw] == 1)):
				put(x0 + x, y0 + y, INK)


## Fundo com clarão pontilhado.
func glow(cx: float, cy: float, r: float, ramp: String, top := 2.6) -> void:
	for y in h:
		for x in w:
			var d := Vector2(x - cx, y - cy).length() / r
			var lv := top * (1.0 - d) + dith(x, y) * 0.9
			put(x, y, INK if lv < -0.4 else col(ramp, clampi(roundi(lv), 0, 4)))


## Raios saindo do centro, para o fundo das cartas.
func rays(cx: float, cy: float, ramp: String, count: int) -> void:
	for y in h:
		for x in w:
			var v := Vector2(x + 0.5 - cx, y + 0.5 - cy)
			var stripe := 0.55 if fposmod(v.angle() / TAU * count, 1.0) < 0.5 else 0.0
			var lv := 1.75 - v.length() / 26.0 + stripe + dith(x, y) * 0.8
			put(x, y, INK if lv < -0.4 else col(ramp, clampi(roundi(lv), 0, 3)))


## Olho ou brasa: miolo claro com halo pontilhado.
func spark(cx: int, cy: int, r: int, ramp: String) -> void:
	cx *= k
	cy *= k
	r *= k
	for y in range(cy - r, cy + r + 1):
		for x in range(cx - r, cx + r + 1):
			var d := Vector2(x - cx, y - cy).length() / r
			if d <= 1.0 and d + dith(x, y) * 0.7 < 0.62:
				put(x, y, col(ramp, 4 if d < 0.25 else (3 if d < 0.5 else 2)))
	put(cx, cy, col(ramp, 4))


## Mapa manual: '#'=tinta, '0'..'4'=tom da rampa, '.'=vazio.
func bitmap(x: int, y: int, ramp: String, rows: String) -> void:
	var line := y
	for row in rows.split("/"):
		for i in row.length():
			var ch := row[i]
			if ch == "#":
				dot(x + i, line, INK)
			elif ch != ".":
				dot(x + i, line, col(ramp, int(ch)))
		line += 1


## Sujeira: pontos soltos só sobre o que já está pintado.
func grime(x: int, y: int, gw: int, gh: int, ramp: String, level: int, density: float) -> void:
	for yy in range(y, y + gh):
		for xx in range(x, x + gw):
			if rng.randf() < density and xx < w and yy < h and img.get_pixel(xx, yy).a > 0.0:
				put(xx, yy, col(ramp, level))
