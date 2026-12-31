extends SceneTree
## Desenha cenário, molduras e letreiro. Personagens, cartas e relíquias vêm de
## make_sculpts.gd, que deve rodar antes. Rodar ao mudar algum desenho:
## godot --headless --path . --script res://tools/make_art.gd

const Painter := preload("res://tools/pixel_painter.gd")
const ART := "res://assets/art/"
const SKULL := ".33333./3444443/3##4##3/3##4##3/34#4#43/.34443./.3#3#3."
var p := Painter.new()


func _init() -> void:
	_icons()
	_frames()
	_scenery()
	_logo()
	print("Arte pronta.")
	quit()


func _icon(id: String, size: int, draw: Callable) -> void:
	p.begin(size, size, 3)
	draw.call()
	p.save(ART + "icons/%s.png" % id)


func _icons() -> void:
	_icon("dano", 9, func() -> void: p.bitmap(1, 1, "bone", SKULL))
	_icon("cinza", 9, func() -> void: p.bitmap(1, 0, "red", "...4.../..34.../..344../.23443./.344443/.34443./..333.."))
	_icon("fogueira", 16, func() -> void:
		p.P([8, 0, 12, 6, 13, 11, 8, 14, 3, 11, 4, 6], "red", 0.1)
		p.P([8, 5, 10, 9, 8, 13, 6, 9], "gold", 0.3, false)
		p.L(2, 14, 14, 14, 2, "wood"))
	_icon("mercador", 16, func() -> void:
		p.E(8, 10, 6, 5, "leather", 0.1)
		p.P([5, 5, 7, 1, 9, 1, 11, 5], "leather", 0.1)
		p.bitmap(5, 7, "gold", "..4../.444./..4.."))


func _box(x: int, y: int, bw: int, bh: int, c: Color) -> void:
	for yy in range(y, y + bh):
		for xx in range(x, x + bw):
			p.put(xx, yy, c)


func _nine(id: String, fill: String, level: int, edge: String, lift: int, gem := "red") -> void:
	p.begin(24, 24)
	for y in 24:
		for x in 24:
			var side := mini(mini(x, 23 - x), mini(y, 23 - y))
			var corner := mini(x, 23 - x) + mini(y, 23 - y)
			var d := mini(side, corner - 4)
			if d < 0:
				continue
			var lit := x + y < 23
			if d == 0 or d == 3:
				p.put(x, y, p.INK)
			elif d == 1:
				p.put(x, y, p.col(edge, (4 if lit else 2) + lift))
			elif d == 2:
				p.put(x, y, p.col(edge, (2 if lit else 1) + lift))
			else:
				p.put(x, y, p.col(fill, level + (1 if y == 4 else 0)))
	for q: Array in [[4, 4], [18, 4], [4, 18], [18, 18]]:
		_box(q[0], q[1], 2, 2, p.col(gem, 3))
		p.put(q[0], q[1], p.col(gem, 4))
	p.save(ART + "ui/%s.png" % id)

func _frames() -> void:
	_nine("panel", "night", 1, "gold", -1)
	_nine("button", "leather", 1, "gold", -1)
	_nine("button_hover", "red", 1, "gold", 0, "gold")
	_nine("button_pressed", "red", 2, "gold", 0, "gold")
	_nine("button_disabled", "night", 1, "coat", 0, "coat")
	_nine("frame", "night", 0, "gold", -1)
	p.begin(24, 24)
	for i in 24:
		if i < 6 or i > 17:
			for q: Array in [[i, 0], [i, 23], [0, i], [23, i]]:
				p.put(q[0], q[1], p.col("gold", 4))
	p.save(ART + "ui/focus.png")

	# Cartas: metal dourado chanfrado por fora, filete do naipe, janela para a ilustração.
	for s: Array in [["chumbo", "gold"], ["praga", "green"], ["sudario", "purple"]]:
		p.begin(72, 100, 5)
		_plate()
		_box(4, 4, 64, 92, p.col(s[1], 2))
		_box(4, 4, 64, 1, p.col(s[1], 3))
		_box(4, 4, 1, 92, p.col(s[1], 3))
		_box(5, 5, 62, 74, p.INK)
		_box(5, 80, 62, 15, p.col(s[1], 0))
		_box(5, 80, 62, 1, p.col(s[1], 1))
		_corners()
		p.save(ART + "ui/card_%s.png" % s[0])

	p.begin(72, 100, 5)
	_plate()
	for y in range(4, 96):
		for x in range(4, 68):
			var d := (absi((x - 36) % 12) + absi((y - 50) % 12)) % 12
			p.put(x, y, p.col("red", 1 if d > 2 else 2) if d != 0 else p.col("gold", 1))
	p.E(36, 50, 23, 27, "red", -0.32)
	for i in 16:
		var a := i * TAU / 16.0
		p.L(36 + cos(a) * 25, 50 + sin(a) * 29, 36 + cos(a) * 28, 50 + sin(a) * 33, 1.5, "gold", 0.0, false)
	p.E(36, 46, 14, 13, "bone", 0.05)
	p.P([28, 54, 44, 54, 42, 65, 30, 65], "bone", 0.0)
	p.E(30.5, 47, 4, 4.5, "coat", -0.45)
	p.E(41.5, 47, 4, 4.5, "coat", -0.45)
	p.spark(31, 48, 2, "red")
	p.spark(42, 48, 2, "red")
	p.P([36, 51, 34, 55, 38, 55], "coat", -0.45, false)
	for x in [32, 36, 40]:
		p.L(x, 59, x, 65, 1, "coat", -0.4, false)
	p.PM([26, 40, 17, 35, 14, 24, 21, 30, 31, 34], "gold", -0.05)
	_corners()
	p.save(ART + "ui/card_back.png")

	for s: Array in [["chumbo", "gold"], ["praga", "green"], ["sudario", "purple"]]:
		p.begin(38, 54, 5)
		p.P([4, 0, 34, 0, 38, 4, 38, 50, 34, 54, 4, 54, 0, 50, 0, 4], "gold", 0.0, false)
		_box(2, 2, 34, 50, p.INK)
		for y in range(3, 51):
			for x in range(3, 35):
				p.put(x, y, p.col(s[1], 0 if (x + y) % 6 > 1 else 1))
		p.E(19, 27, 13, 14, s[1], -0.3)
		var icon := Image.load_from_file(ProjectSettings.globalize_path(ART + "icons/%s.png" % s[0]))
		p.img.blend_rect(icon, Rect2i(0, 0, 16, 16), Vector2i(11, 19))
		p.save(ART + "ui/mini_%s.png" % s[0])

	p.begin(16, 16)
	p.E(8, 8, 7, 7, "bone", 0.15)
	p.E(8, 8, 5.5, 5.5, "bone", 0.3, false)
	p.save(ART + "ui/badge.png")


## Chapa de ouro velho com cantos cortados.
func _plate() -> void:
	p.P([6, 0, 66, 0, 72, 6, 72, 94, 66, 100, 6, 100, 0, 94, 0, 6], "gold", 0.02, false)
	p.grime(0, 0, 72, 100, "gold", 0, 0.03)
	p.P([7, 2, 65, 2, 70, 7, 70, 93, 65, 98, 7, 98, 2, 93, 2, 7], "gold", -0.28, false)
	_box(3, 3, 66, 94, p.INK)


## Cantoneiras com pregos.
func _corners() -> void:
	for q: Array in [[1, 0, 0], [0, 1, 0], [0, 0, 1], [1, 1, 1]]:
		var fx: int = q[0]
		var fy: int = q[1]
		var pts := []
		for v: Array in [[6, 0], [16, 0], [16, 3], [12, 4], [4, 12], [3, 16], [0, 16], [0, 6]]:
			pts.append(72 - v[0] if fx else v[0])
			pts.append(100 - v[1] if fy else v[1])
		p.P(pts, "gold", 0.12, false)
		p.put(66 if fx else 5, 94 if fy else 5, p.INK)


func _scenery() -> void:
	# O sol que não nasce: eclipse com coroa de fogo e chifres.
	p.begin(180, 180, 9)
	for y in 180:
		for x in 180:
			var v := Vector2(x + 0.5 - 90, y + 0.5 - 90)
			var a := v.angle()
			var flare := 62.0 + 9.0 * absf(sin(a * 9.0)) + 7.0 * absf(sin(a * 5.0 + 1.0)) + 4.0 * sin(a * 23.0)
			var d := v.length()
			if d < 50.0:
				p.put(x, y, p.tone("night", 0.16 + 0.0022 * (v.x * 0.6 - v.y) * -1.0, x, y))
			elif d < 53.0:
				p.put(x, y, p.col("gold", 4))
			elif d < flare:
				var heat := 1.0 - (d - 53.0) / (flare - 53.0)
				p.put(x, y, p.tone("gold" if heat > 0.55 else "red", 0.35 + heat * 0.65, x, y, 1.0))
	# Caveira apagada no disco.
	for q: Array in [[74, 84, 11, 12], [106, 84, 11, 12], [90, 106, 4, 7]]:
		p.E(q[0], q[1], q[2], q[3], "coat", -0.45, false)
	for x in [78, 84, 90, 96, 102]:
		p.L(x, 120, x, 127, 2, "coat", -0.4, false)
	p.save(ART + "scene/sun.png")

	# Cânions ao longe, acesos pelo poente.
	p.begin(960, 130, 11)
	for m: Array in [[-20, 190, 46], [150, 120, 70], [330, 210, 34], [560, 130, 62], [690, 200, 40], [860, 140, 74]]:
		var x: int = m[0]
		var mw: int = m[1]
		var t: int = m[2]
		p.P([x, 130, x + 14, t + 18, x + 26, t + 14, x + 30, t, x + mw - 34, t + 2, x + mw - 26, t + 16, x + mw - 10, t + 22, x + mw, 130], "mesa", 0.0, false)
		for i in 4:
			p.L(x + 28 - i * 2, t + 12 + i * 13, x + mw - 30 + i * 3, t + 13 + i * 13, 1.5, "mesa", -0.32, false)
		p.L(x + 31, t + 1, x + mw - 35, t + 3, 1.5, "mesa", 0.45, false)
	p.save(ART + "scene/far.png")
	# Última Graça.
	p.begin(960, 190, 12)
	for b: Array in [[20, 70, 86, 0], [104, 92, 104, 1], [212, 60, 70, 0], [812, 100, 92, 1], [910, 60, 70, 0]]:
		_house(b[0], b[1], b[2], b[3])
	_church(300)
	_gallows(500)
	_tower(580)
	_train(636)
	_box(0, 178, 960, 12, p.col("night", 0))
	p.save(ART + "scene/town.png")

	# Primeiro plano: cruzes, cerca, árvore morta e cactos.
	p.begin(960, 130, 13)
	for x in 960:
		var g := 96 + int(5.0 * sin(x * 0.021) + 3.0 * sin(x * 0.057))
		for y in range(g, 130):
			p.put(x, y, p.INK if y > g + 1 or (x + y) % 3 else p.col("night", 3))
	for q: Array in [[60, 88, 26], [92, 92, 20], [240, 94, 24], [704, 92, 26], [742, 95, 18], [900, 90, 24]]:
		p.L(q[0], q[1] + 12, q[0] + 2, q[1] - q[2], 4, "night", -0.1, false)
		p.L(q[0] - 8, q[1] - q[2] * 0.6, q[0] + 11, q[1] - q[2] * 0.6 + 1, 4, "night", -0.1, false)
	_branch(Vector2(160, 104), -PI / 2 - 0.1, 30, 7)
	_branch(Vector2(812, 104), -PI / 2 + 0.15, 28, 6)
	for x: int in [330, 640]:
		p.L(x, 104, x, 58, 8, "night", 0.0, false)
		p.L(x, 88, x - 13, 84, 6, "night", 0.0, false)
		p.L(x - 13, 84, x - 13, 70, 6, "night", 0.0, false)
		p.L(x, 80, x + 12, 77, 6, "night", 0.0, false)
		p.L(x + 12, 77, x + 12, 62, 6, "night", 0.0, false)
	p.save(ART + "scene/near.png")

	_table()
	_scene_fire()
	_scene_merchant()

	# Chama de vela em 4 quadros.
	p.begin(48, 20)
	for i in 4:
		var lean: float = [0.0, 1.0, 0.0, -1.0][i]
		var tall: float = [1.0, 3.0, 0.0, 2.0][i]
		var x := i * 12 + 6
		p.P([x + lean, tall, x + 4, 11, x + 3, 17, x, 19, x - 3, 17, x - 4, 11], "red", 0.25, false)
		p.P([x + lean * 0.5, tall + 6, x + 2.5, 13, x, 18, x - 2.5, 13], "gold", 0.35, false)
	p.save(ART + "scene/flame.png")

	# Halo de luz pontilhado.
	p.begin(160, 160)
	for y in 160:
		for x in 160:
			var d := Vector2(x - 80, y - 80).length() / 80.0
			var v := floorf((1.0 - d) * 6.0 + p.dith(x, y)) / 6.0
			if v > 0.0:
				p.put(x, y, Color(1.0, 0.55, 0.22, v * v * 0.5))
	p.save(ART + "scene/light.png")


func _house(x: int, hw: int, hh: int, sign_board: int) -> void:
	var y := 180 - hh
	p.P([x, 180, x, y, x + hw, y, x + hw, 180], "night", -0.05, false)
	p.P([x - 4, y + 6, x - 4, y, x + hw * 0.3, y, x + hw * 0.36, y - 10, x + hw * 0.64, y - 10, x + hw * 0.7, y, x + hw + 4, y, x + hw + 4, y + 6], "night", 0.08, false)
	for yy in range(y + 10, 178, 5):
		p.L(x + 1, yy, x + hw - 1, yy, 1, "night", -0.3, false)
	if sign_board:
		p.P([x + hw * 0.2, y + 12, x + hw * 0.8, y + 12, x + hw * 0.8, y + 23, x + hw * 0.2, y + 23], "wood", -0.2)
		p.bitmap(x + hw / 2 - 3, y + 14, "bone", SKULL)
	for i in 3:
		var wx := x + 9 + i * (hw - 26) / 2
		var lit := (x + i * 7) % 3 != 0
		p.P([wx, y + 32, wx + 9, y + 32, wx + 9, y + 46, wx, y + 46], "gold" if lit else "night", 0.05 if lit else -0.4)
		p.L(wx + 4.5, y + 32, wx + 4.5, y + 46, 1, "night", -0.4, false)
		p.L(wx, y + 39, wx + 9, y + 39, 1, "night", -0.4, false)
	p.P([x + hw / 2.0 - 7, 180, x + hw / 2.0 - 7, 154, x + hw / 2.0 + 7, 154, x + hw / 2.0 + 7, 180], "red", -0.1)


func _church(x: int) -> void:
	p.P([x, 180, x, 104, x + 34, 80, x + 68, 104, x + 68, 180], "night", 0.0, false)
	p.P([x + 20, 110, x + 20, 48, x + 48, 48, x + 48, 110], "night", 0.05, false)
	p.P([x + 16, 50, x + 34, 14, x + 52, 50], "night", 0.12, false)
	p.L(x + 34, 18, x + 34, 1, 2.5, "bone", -0.25, false)
	p.L(x + 29, 12, x + 40, 9, 2.5, "bone", -0.25, false)
	p.E(x + 34, 64, 8, 10, "gold", -0.05)
	p.E(x + 34, 64, 5, 6, "night", -0.3, false)
	for wx: int in [x + 10, x + 50]:
		p.P([wx, 142, wx, 124, wx + 4, 118, wx + 8, 124, wx + 8, 142], "red", 0.1)
	p.P([x + 25, 180, x + 25, 146, x + 34, 136, x + 43, 146, x + 43, 180], "red", -0.12)


func _gallows(x: int) -> void:
	p.L(x, 180, x, 78, 6, "wood", -0.25, false)
	p.L(x - 3, 81, x + 46, 81, 5, "wood", -0.22, false)
	p.L(x + 2, 100, x + 20, 83, 3, "wood", -0.25, false)
	p.L(x + 38, 83, x + 38, 108, 1.5, "bone", -0.2, false)
	for i in 14:
		var a := i * TAU / 14.0
		p.E(x + 38 + cos(a) * 5, 115 + sin(a) * 7, 1, 1, "bone", -0.15, false)
	p.L(x - 14, 172, x + 60, 172, 7, "wood", -0.25, false)


func _tower(x: int) -> void:
	for q: Array in [[4, 0], [38, 34]]:
		p.L(x + q[0], 180, x + 10 + q[1] * 0.6, 112, 3, "wood", -0.28, false)
	p.L(x + 6, 160, x + 36, 130, 2, "wood", -0.28, false)
	p.L(x + 36, 160, x + 8, 130, 2, "wood", -0.28, false)
	p.P([x, 112, x + 2, 78, x + 40, 78, x + 42, 112], "wood", -0.18, false)
	p.L(x + 1, 88, x + 41, 88, 1, "steel", -0.2, false)
	p.L(x + 1, 102, x + 41, 102, 1, "steel", -0.2, false)
	p.P([x - 4, 80, x + 21, 60, x + 46, 80], "night", 0.12, false)


## Locomotiva do Barão: caldeira acesa, cara de demônio e fumaça com brasa.
func _train(x: int) -> void:
	for i in 16:
		var s := i / 15.0
		p.E(x + 34 - s * 70 + sin(i * 1.9) * 7, 92 - s * 72 + cos(i * 2.7) * 4, 6 + s * 17, 4 + s * 8, "night" if i > 1 else "red", -0.08 + 0.05 * sin(i * 2.3), false)
	p.P([x + 100, 166, x + 100, 104, x + 94, 98, x + 160, 98, x + 154, 104, x + 154, 166], "night", 0.1)
	p.P([x + 110, 112, x + 144, 112, x + 144, 132, x + 110, 132], "gold", 0.05)
	p.L(x + 127, 112, x + 127, 132, 2, "night", -0.2, false)
	p.P([x + 20, 160, x + 20, 122, x + 100, 122, x + 100, 160], "steel", -0.2)
	for i in 3:
		p.L(x + 44 + i * 18, 122, x + 44 + i * 18, 160, 3, "gold", -0.15, false)
	p.P([x + 28, 122, x + 24, 96, x + 44, 96, x + 40, 122], "steel", -0.22)
	p.L(x + 23, 96, x + 45, 96, 4, "gold", -0.1)
	p.E(x + 74, 119, 8, 7, "gold", -0.1)
	p.E(x + 20, 141, 14, 20, "steel", -0.12)
	p.P([x + 12, 128, x + 2, 118, x - 1, 104, x + 9, 112, x + 20, 122], "bone", -0.1)
	p.E(x + 14, 136, 3.5, 3, "red", 0.35)
	p.E(x + 24, 136, 3.5, 3, "red", 0.35)
	p.P([x + 9, 145, x + 30, 145, x + 27, 156, x + 12, 156], "red", 0.3)
	for i in 4:
		p.P([x + 9 + i * 5.3, 145, x + 14 + i * 5.3, 145, x + 11.6 + i * 5.3, 151], "steel", 0.2, false)
	p.P([x - 8, 178, x + 10, 160, x + 34, 160, x + 34, 178], "gold", -0.2)
	for wx: int in [x + 50, x + 78, x + 114, x + 142]:
		p.E(wx, 167, 11, 11, "night", 0.05)
		p.E(wx, 167, 8, 8, "red", -0.15, false)
		p.E(wx, 167, 3, 3, "gold", 0.0)
	p.L(x + 50, 167, x + 142, 167, 2, "gold", 0.0)
	for i in 10:
		p.spark(x + 30 - i * 4 + (i * 7) % 11, 88 - i * 8, 1, "gold")


func _branch(at: Vector2, angle: float, reach: float, wide: float) -> void:
	if reach < 5.0:
		return
	var tip := at + Vector2.from_angle(angle) * reach
	p.L(at.x, at.y, tip.x, tip.y, wide, "night", -0.1, false)
	_branch(tip, angle - p.rng.randf_range(0.35, 0.75), reach * 0.68, wide * 0.62)
	_branch(tip, angle + p.rng.randf_range(0.3, 0.8), reach * 0.72, wide * 0.62)


## Tampo da mesa, visto de cima em leve perspectiva.
func _table() -> void:
	p.begin(960, 230, 21)
	for y in 230:
		var depth := y / 230.0
		for x in 960:
			var u := (x - 480.0) / (0.72 + depth * 0.5)
			var plank := floori(u / 74.0)
			var seam := absf(fposmod(u, 74.0) - 37.0) > 36.0
			var grain := sin(u * 0.55 + sin(y * 0.09 + plank * 2.1) * 2.2) * 0.07 + sin(u * 0.17 + plank) * 0.05
			var light := 0.36 + grain + 0.03 * (plank % 3) - absf(x - 480.0) / 480.0 * 0.22 - absf(depth - 0.35) * 0.2
			p.put(x, y, p.INK if seam else p.tone("wood", light, x, y, 0.8))
	_box(0, 0, 960, 1, p.INK)
	_box(0, 1, 960, 2, p.col("wood", 3))
	_box(0, 3, 960, 1, p.col("wood", 1))
	# Manchas de sangue e marcas de faca.
	for q: Array in [[250, 60, 26, 9], [276, 68, 9, 4], [716, 118, 20, 8], [600, 30, 10, 3]]:
		for y in range(q[1] - q[3], q[1] + q[3]):
			for x in range(q[0] - q[2], q[0] + q[2]):
				if Vector2((x - q[0]) / float(q[2]), (y - q[1]) / float(q[3])).length() + p.dith(x, y) * 0.35 < 0.85:
					p.put(x, y, p.col("red", 0 if (x + y) % 2 else 1))
	for q: Array in [[330, 20, 352, 34], [640, 60, 625, 82], [480, 16, 486, 30]]:
		p.L(q[0], q[1], q[2], q[3], 1, "wood", -0.45, false)
	for i in 40:
		var a := i * TAU / 40.0
		var b := (i + 1) * TAU / 40.0
		for r: Array in [[92.0, 30.0], [84.0, 27.0]]:
			p.L(480 + cos(a) * r[0], 96 + sin(a) * r[1], 480 + cos(b) * r[0], 96 + sin(b) * r[1], 1.6, "red", -0.05 + 0.2 * sin(i * 1.7), false)
	for i in 5:
		var a := i * TAU / 5.0 - PI / 2.0
		var b := (i + 2) * TAU / 5.0 - PI / 2.0
		p.L(480 + cos(a) * 84, 96 + sin(a) * 27, 480 + cos(b) * 84, 96 + sin(b) * 27, 1.4, "red", 0.0, false)
	_box(0, 1, 960, 3, p.col("gold", 2))
	_box(0, 1, 960, 1, p.col("gold", 4))
	_box(0, 4, 960, 1, p.INK)
	for x in range(20, 960, 40):
		p.E(x, 6, 3, 3, "gold", 0.05)
	p.save(ART + "scene/table.png")

	p.begin(26, 40, 4)
	p.E(13, 35, 12, 4, "gold", -0.1)
	p.P([8, 12, 18, 11, 19, 34, 7, 34], "bone", 0.12)
	p.L(8, 13, 7, 24, 3, "bone", 0.25, false)
	p.L(17, 14, 18, 20, 2, "bone", 0.0, false)
	p.L(13, 8, 13, 12, 1, "coat", -0.4, false)
	p.save(ART + "scene/candle.png")


func _scene_fire() -> void:
	p.begin(200, 110, 31)
	p.glow(100, 84, 125, "mesa", 2.4)
	for q: Array in [[18, 96, 1.4], [178, 98, 1.75]]:
		_branch(Vector2(q[0], q[1]), -q[2], 24, 6)
	p.P([-2, 112, -2, 94, 60, 88, 140, 88, 202, 95, 202, 112], "leather", -0.22, false)
	p.P([26, 98, 30, 76, 38, 68, 48, 70, 54, 98], "coat", 0.05)
	p.E(40, 66, 7, 7, "bone", 0.1)
	p.E(40, 60, 13, 3, "leather", 0.0)
	p.P([33, 60, 35, 51, 45, 51, 47, 60], "leather", 0.05)
	p.spark(42, 66, 2, "cyan")
	p.L(80, 98, 122, 90, 6, "wood", 0.0)
	p.L(80, 90, 122, 98, 6, "wood", 0.05)
	p.P([100, 38, 112, 60, 117, 78, 108, 92, 92, 92, 83, 78, 90, 62], "red", 0.12)
	p.P([101, 56, 109, 74, 104, 90, 95, 90, 91, 76], "gold", 0.12, false)
	p.P([100, 72, 104, 82, 100, 89, 96, 82], "gold", 0.4, false)
	p.E(160, 94, 7, 6, "bone", 0.05)
	p.E(158, 94, 1.8, 2, "coat", -0.45, false)
	p.E(163, 94, 1.8, 2, "coat", -0.45, false)
	_box(0, 0, 200, 1, p.INK)
	p.save(ART + "scene/campfire.png")


func _scene_merchant() -> void:
	p.begin(200, 110, 32)
	p.glow(100, 80, 120, "mesa", 2.6)
	p.P([-2, 112, -2, 96, 90, 91, 202, 97, 202, 112], "leather", -0.25, false)
	p.P([40, 84, 44, 34, 60, 20, 100, 16, 140, 20, 156, 34, 160, 84], "cloth", -0.12)
	for x in [66, 100, 134]:
		p.L(x, 19, x, 80, 1, "cloth", -0.35, false)
	p.P([70, 82, 74, 40, 100, 32, 126, 40, 130, 82], "coat", -0.4)
	p.P([34, 80, 166, 80, 162, 94, 38, 94], "wood", 0.05)
	p.L(38, 87, 163, 87, 1, "wood", -0.35, false)
	for x in [54, 146]:
		p.E(x, 94, 13, 13, "wood", 0.05)
		p.E(x, 94, 9, 9, "coat", -0.45)
		for i in 4:
			var a := i * PI / 4.0
			p.L(x - cos(a) * 9, 94 - sin(a) * 9, x + cos(a) * 9, 94 + sin(a) * 9, 2, "wood", 0.0, false)
		p.E(x, 94, 3, 3, "gold")
	p.P([82, 80, 86, 62, 100, 56, 114, 62, 118, 80], "purple", -0.1)
	p.E(100, 54, 9, 10, "skin", -0.15)
	p.P([93, 58, 107, 58, 104, 63, 96, 63], "coat", -0.45, false)
	for x in [94, 97, 100, 103]:
		p.L(x + 1, 58, x + 1, 62, 1.6, "gold", 0.35, false)
	p.spark(96, 52, 2, "gold")
	p.spark(104, 52, 2, "gold")
	p.E(100, 46, 16, 3, "coat", 0.05)
	p.P([90, 46, 92, 34, 108, 34, 110, 46], "coat", 0.1)
	for q: Array in [[52, 50, "cyan"], [148, 48, "green"], [60, 66, "red"], [140, 66, "cyan"]]:
		p.L(q[0], q[1] - 18, q[0], q[1] - 6, 1, "gold", -0.1, false)
		p.E(q[0], q[1], 5, 6, q[2], 0.1)
		p.spark(q[0], q[1], 2, q[2])
	p.save(ART + "scene/merchant.png")


# --- Letreiro ---

func _logo() -> void:
	var glyphs := {
		"A": [16, [[5, 0, 9, 0, 5, 20, 1, 20], [6, 0, 10, 0, 15, 20, 11, 20], [4, 11, 12, 11, 12, 14, 4, 14], [0, 18, 7, 18, 7, 20, 0, 20], [9, 18, 16, 18, 16, 20, 9, 20]]],
		"R": [16, [[2, 0, 6, 0, 6, 20, 2, 20], [0, 0, 11, 0, 14, 3, 14, 8, 11, 11, 5, 11, 5, 8, 10, 8, 10, 3, 0, 3], [6, 10, 10, 10, 15, 20, 11, 20], [0, 18, 8, 18, 8, 20, 0, 20], [10, 18, 16, 18, 16, 20, 10, 20]]],
		"C": [15, [[4, 0, 11, 0, 14, 3, 14, 7, 10, 7, 10, 3, 5, 3, 5, 17, 10, 17, 10, 13, 14, 13, 14, 17, 11, 20, 4, 20, 1, 17, 1, 3]]],
		"N": [17, [[2, 0, 6, 0, 6, 20, 2, 20], [11, 0, 15, 0, 15, 20, 11, 20], [2, 0, 7, 0, 15, 20, 10, 20], [0, 0, 7, 0, 7, 2, 0, 2], [0, 18, 8, 18, 8, 20, 0, 20], [9, 0, 17, 0, 17, 2, 9, 2]]],
		"E": [14, [[2, 0, 6, 0, 6, 20, 2, 20], [0, 0, 13, 0, 13, 6, 10, 6, 10, 3, 0, 3], [5, 8, 10, 8, 10, 12, 5, 12], [0, 17, 10, 17, 10, 14, 13, 14, 13, 20, 0, 20]]],
		"S": [15, [[4, 0, 10, 0, 13, 0, 13, 6, 10, 6, 10, 3, 5, 3, 5, 7, 11, 8, 14, 11, 14, 17, 11, 20, 4, 20, 1, 20, 1, 13, 4, 13, 4, 17, 10, 17, 10, 12, 4, 11, 1, 8, 1, 3]]],
		"H": [17, [[2, 0, 6, 0, 6, 20, 2, 20], [11, 0, 15, 0, 15, 20, 11, 20], [5, 8, 12, 8, 12, 12, 5, 12], [0, 0, 8, 0, 8, 2, 0, 2], [0, 18, 8, 18, 8, 20, 0, 20], [9, 0, 17, 0, 17, 2, 9, 2], [9, 18, 17, 18, 17, 20, 9, 20]]],
		"O": [16, [[4, 0, 12, 0, 15, 3, 15, 10, 11, 10, 11, 3, 5, 3, 5, 10, 1, 10, 1, 3], [1, 10, 5, 10, 5, 17, 11, 17, 11, 10, 15, 10, 15, 17, 12, 20, 4, 20, 1, 17]]],
		"W": [22, [[1, 0, 5, 0, 9, 20, 5, 20], [9, 4, 13, 4, 9, 20, 5, 20], [9, 4, 13, 4, 17, 20, 13, 20], [17, 0, 21, 0, 17, 20, 13, 20], [0, 0, 7, 0, 7, 2, 0, 2], [15, 0, 22, 0, 22, 2, 15, 2]]],
		"D": [16, [[2, 0, 6, 0, 6, 20, 2, 20], [0, 0, 11, 0, 15, 4, 15, 16, 11, 20, 0, 20, 0, 17, 9, 17, 11, 15, 11, 5, 9, 3, 0, 3]]],
	}
	p.begin(330, 104, 77)
	for row: Array in [["ARCANE", 2, 1.95], ["SHOWDOWN", 50, 2.2]]:
		var word: String = row[0]
		var k: float = row[2]
		var total := 0.0
		for ch in word:
			total += (float(glyphs[ch][0]) + 1.5) * k
		var x := (330.0 - total) / 2.0
		for ch in word:
			for poly: Array in glyphs[ch][1]:
				_logo_poly(poly, x, row[1], k)
			x += (float(glyphs[ch][0]) + 1.5) * k
	# Extrusão para baixo e contorno: dá o volume de placa de madeira.
	var flat: Image = p.img.duplicate()
	p.begin(330, 104, 78)
	for d in range(5, -1, -1):
		for y in 104:
			for x in 330:
				if y >= d and flat.get_pixel(x, y - d).a > 0.0:
					if d == 5 or d == 0:
						for q: Array in [[-1, 0], [1, 0], [0, -1], [0, 1]]:
							if d == 5 or p.img.get_pixel(clampi(x + q[0], 0, 329), clampi(y + q[1], 0, 103)).a == 0.0:
								p.put(x + q[0], y + q[1], p.INK)
					p.put(x, y, p.col("red", 0 if d > 3 else 1))
	for y in 104:
		for x in 330:
			if flat.get_pixel(x, y).a == 0.0:
				continue
			var local := (y - (2 if y < 48 else 50)) / 44.0
			var edge := y == 0 or flat.get_pixel(x, y - 1).a == 0.0
			var light := 1.0 - local * 0.75
			var c := p.tone("gold", light + 0.08, x, y, 0.8) if local < 0.62 else p.tone("red", 1.25 - local * 0.7, x, y, 0.9)
			if local < 0.12 or edge:
				c = p.col("gold", 4)
			p.put(x, y, c)
	# Furos de bala.
	for q: Array in [[92, 20], [214, 70], [262, 24]]:
		if flat.get_pixel(q[0], q[1]).a > 0.0:
			p.E(q[0], q[1], 3, 3, "coat", -0.45)
			p.L(q[0] + 3, q[1] + 2, q[0] + 7, q[1] + 6, 1, "coat", -0.4, false)
			p.L(q[0] - 3, q[1] - 1, q[0] - 7, q[1] - 4, 1, "coat", -0.4, false)
	p.save(ART + "ui/logo.png")


func _logo_poly(poly: Array, x: float, y: float, k: float) -> void:
	var pts := []
	for i in range(0, poly.size(), 2):
		pts.append(x + float(poly[i]) * k)
		pts.append(y + float(poly[i + 1]) * k)
	p.P(pts, "bone", 0.0, false)
