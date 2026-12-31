extends SceneTree
## Desenha toda a arte do jogo em pixel art. Rodar ao mudar algum desenho:
## godot --headless --path . --script res://tools/make_art.gd

const Painter := preload("res://tools/pixel_painter.gd")
const ART := "res://assets/art/"
const SKULL := ".33333./3444443/3##4##3/3##4##3/34#4#43/.34443./.3#3#3."
var p := Painter.new()


func _init() -> void:
	_icons()
	_heroes()
	_enemies()
	_cards_lead()
	_cards_curse()
	_cards_shroud()
	_relics()
	_frames()
	_scenery()
	_logo()
	print("Arte pronta.")
	quit()


func _portrait(id: String, ramp: String, draw: Callable) -> void:
	p.begin(64, 64, hash(id))
	p.glow(32, 28, 40, ramp)
	draw.call()
	p.save(ART + "portraits/%s.png" % id)


func _heroes() -> void:
	_portrait("pistoleiro", "red", func() -> void:
		p.P([4, 66, 10, 52, 24, 45, 40, 45, 54, 52, 60, 66], "coat")
		p.PM([22, 44, 30, 58, 24, 66, 14, 66, 14, 50], "leather")
		p.E(32, 31, 12, 14, "skin")
		p.P([20, 22, 44, 22, 44, 28, 20, 28], "coat", -0.3, false)
		p.P([19, 32, 45, 32, 43, 43, 32, 55, 21, 43], "red")
		p.L(24, 38, 32, 41, 1, "red", -0.35, false)
		p.L(40, 38, 33, 46, 1, "red", -0.35, false)
		p.spark(27, 28, 3, "gold")
		p.spark(38, 28, 3, "red")
		p.L(41, 23, 44, 33, 1, "red", -0.4, false)
		p.E(32, 20, 29, 5, "leather", -0.18)
		p.P([18, 20, 21, 4, 27, 6, 32, 3, 37, 6, 43, 4, 46, 20], "leather", -0.05)
		p.P([19, 15, 45, 15, 46, 20, 18, 20], "gold", -0.1)
		p.bitmap(29, 14, "bone", SKULL)
		for x in [12, 18, 24]:
			p.P([x, 57 + (x - 12) / 3, x + 3, 57 + (x - 12) / 3, x + 3, 63 + (x - 12) / 3, x, 63 + (x - 12) / 3], "gold"))

	_portrait("elfo", "green", func() -> void:
		p.P([14, 22, 50, 22, 56, 66, 8, 66], "cloth")
		p.P([10, 66, 18, 54, 28, 49, 36, 49, 46, 54, 54, 66], "green", -0.15)
		p.P([28, 42, 36, 42, 37, 54, 32, 60, 27, 54], "elf", -0.15)
		p.PM([22, 27, 1, 14, 20, 38], "elf")
		p.L(8, 19, 19, 31, 1, "red", -0.2, false)
		p.L(56, 19, 45, 31, 1, "red", -0.2, false)
		p.P([20, 18, 32, 12, 44, 18, 43, 34, 32, 49, 21, 34], "elf", 0.1)
		p.PM([32, 12, 20, 18, 18, 44, 23, 40, 23, 27], "cloth", 0.1)
		p.PM([23, 28, 30, 31, 29, 34, 24, 33], "coat", -0.35, false)
		p.spark(27, 31, 2, "green")
		p.spark(37, 31, 2, "green")
		p.L(26, 35, 24, 41, 1, "green", -0.45, false)
		p.L(38, 35, 40, 43, 1, "green", -0.45, false)
		p.L(24, 41, 26, 45, 1, "green", -0.45, false)
		p.L(29, 42, 35, 42, 1, "red", -0.3, false)
		p.L(32, 34, 32, 38, 1, "elf", -0.3, false)
		p.LM(22, 18, 15, 3, 2, "wood")
		p.LM(27, 14, 25, 1, 2, "wood")
		p.LM(18, 10, 10, 9, 2, "wood")
		p.L(32, 13, 32, 3, 2, "wood")
		p.P([18, 15, 32, 11, 46, 15, 46, 19, 32, 15, 18, 19], "wood")
		p.E(32, 15, 3, 3, "red", 0.1))

	_portrait("esqueleto", "cyan", func() -> void:
		p.P([6, 66, 14, 50, 32, 45, 50, 50, 58, 66], "red", -0.12)
		p.PM([14, 50, 20, 48, 26, 66, 18, 66], "gold", -0.1)
		p.P([28, 42, 36, 42, 36, 50, 28, 50], "bone", -0.2)
		p.E(32, 27, 15, 14, "bone", 0.1)
		p.P([22, 35, 42, 35, 40, 46, 24, 46], "bone", 0.05)
		p.EM(25.5, 29, 5, 5, "coat", -0.4, false)
		p.spark(26, 29, 4, "cyan")
		p.spark(38, 29, 4, "cyan")
		p.P([32, 32, 29, 37, 35, 37], "coat", -0.4, false)
		for x in [25, 28, 31, 34, 37]:
			p.L(x, 40, x, 46, 1, "coat", -0.35, false)
		p.L(24, 41, 40, 41, 1, "coat", -0.35, false)
		p.L(40, 18, 37, 23, 1, "coat", -0.3, false)
		p.L(37, 23, 41, 26, 1, "coat", -0.3, false)
		p.E(32, 17, 22, 4, "coat", -0.05)
		p.P([20, 17, 21, 0, 43, 0, 44, 17], "coat", 0.05)
		p.P([20, 11, 44, 11, 44, 16, 20, 16], "red")
		p.L(40, 2, 48, -4, 2, "cloth"))

	_portrait("bruxo", "purple", func() -> void:
		p.P([4, 66, 14, 34, 22, 12, 32, 1, 42, 12, 50, 34, 60, 66], "purple", -0.18)
		p.E(32, 30, 13, 17, "coat", -0.4)
		p.P([22, 24, 32, 19, 42, 24, 41, 36, 32, 44, 23, 36], "skin", -0.2, false)
		p.P([23, 35, 32, 39, 41, 35, 40, 50, 32, 65, 24, 50], "cloth", 0.05)
		for x in [27, 32, 36]:
			p.L(x, 42, 32 + (x - 32) * 0.4, 58, 1, "cloth", -0.3, false)
		p.L(24, 27, 30, 30, 1, "coat", -0.4, false)
		p.L(40, 27, 34, 30, 1, "coat", -0.4, false)
		p.spark(27, 30, 3, "purple")
		p.spark(37, 30, 3, "purple")
		p.E(32, 24, 2.5, 3.5, "coat", -0.4, false)
		p.spark(32, 24, 2, "red")
		p.PM([32, 1, 22, 12, 14, 34, 18, 40, 23, 22, 32, 13], "purple", 0.0)
		p.EM(15, 53, 4, 4, "gold")
		p.EM(15, 53, 1.5, 1.5, "red")
		p.L(18, 55, 46, 55, 1, "gold", 0.1, false)
		p.bitmap(3, 6, "bone", "..3../.343./..3../..2.."))


func _enemies() -> void:
	_portrait("coveiro", "bone", func() -> void:
		p.L(52, 66, 53, 18, 3, "wood")
		p.P([46, 2, 60, 2, 60, 15, 53, 22, 46, 15], "steel")
		p.P([5, 66, 13, 50, 32, 45, 50, 50, 58, 66], "coat", 0.05)
		p.P([26, 48, 38, 48, 34, 66, 30, 66], "cloth", -0.3)
		p.P([21, 21, 43, 21, 42, 38, 36, 47, 28, 47, 22, 38], "elf", -0.05)
		p.P([19, 25, 45, 23, 45, 31, 19, 32], "cloth", 0.05)
		p.L(20, 29, 44, 27, 1, "cloth", -0.35, false)
		p.L(27, 31, 26, 40, 2, "red", -0.1, false)
		p.L(38, 30, 39, 37, 2, "red", -0.1, false)
		p.L(28, 42, 36, 41, 1, "coat", -0.35, false)
		p.E(32, 20, 25, 4, "coat", -0.12)
		p.P([20, 19, 22, 8, 32, 5, 42, 8, 44, 19], "coat", 0.0)
		p.grime(8, 50, 48, 14, "leather", 3, 0.05))

	_portrait("bandoleiro", "red", func() -> void:
		p.P([4, 66, 12, 50, 32, 44, 52, 50, 60, 66], "leather", -0.1)
		p.L(12, 51, 46, 66, 5, "wood")
		p.L(52, 51, 18, 66, 5, "wood")
		for i in 5:
			p.L(16 + i * 6, 51 + i * 2.7, 15 + i * 6, 55 + i * 2.7, 2, "gold", 0.1, false)
			p.L(48 - i * 6, 51 + i * 2.7, 49 - i * 6, 55 + i * 2.7, 2, "gold", 0.1, false)
		p.P([20, 20, 44, 20, 43, 37, 32, 48, 21, 37], "skin", -0.12)
		p.PM([23, 25, 30, 28, 24, 31], "coat", -0.4, false)
		p.spark(27, 28, 3, "red")
		p.spark(37, 28, 3, "red")
		p.spark(29, 22, 2, "red")
		p.spark(36, 23, 2, "red")
		p.P([23, 34, 41, 34, 39, 43, 32, 46, 25, 43], "coat", -0.4)
		for x in [24, 28, 32, 36]:
			p.P([x, 34, x + 4, 34, x + 2, 39], "bone", 0.15, false)
		for x in [26, 30, 34]:
			p.P([x, 45, x + 4, 45, x + 2, 40], "bone", 0.05, false)
		p.E(32, 18, 31, 5, "gold", -0.28)
		p.P([20, 18, 26, 2, 32, 0, 38, 2, 44, 18], "gold", -0.2)
		p.P([21, 13, 43, 13, 44, 17, 20, 17], "red"))

	_portrait("viuva", "purple", func() -> void:
		p.P([8, 66, 12, 24, 22, 6, 32, 2, 42, 6, 52, 24, 56, 66], "coat", -0.1)
		p.P([27, 42, 37, 42, 38, 54, 26, 54], "cloth", -0.2)
		p.P([10, 66, 20, 54, 32, 50, 44, 54, 54, 66], "purple", -0.25)
		p.P([20, 18, 32, 11, 44, 18, 42, 34, 32, 46, 22, 34], "cloth", 0.12)
		p.EM(26.5, 27, 4.5, 3.5, "coat", -0.4, false)
		p.spark(27, 27, 2, "cloth")
		p.spark(37, 27, 2, "cloth")
		p.L(26, 31, 25, 39, 1, "coat", -0.4, false)
		p.L(38, 31, 39, 40, 1, "coat", -0.4, false)
		p.P([29, 38, 32, 37, 35, 38, 32, 41], "red", 0.05, false)
		p.L(24, 51, 40, 51, 4, "gold", -0.1)
		p.L(38, 52, 46, 66, 4, "gold", -0.15)
		for y in range(16, 27, 2):
			for x in range(20 + (y / 2) % 2 * 2, 45, 4):
				p.put(x, y, p.INK)
		p.PM([32, 2, 20, 8, 14, 30, 12, 60, 18, 56, 21, 20, 32, 12], "coat", 0.0)
		p.E(24, 11, 5, 5, "red")
		p.E(24, 11, 2, 2, "red", 0.25, false)
		p.E(32, 7, 4, 4, "red", -0.1))

	_portrait("oco", "green", func() -> void:
		p.P([8, 66, 18, 52, 32, 47, 46, 52, 56, 66], "wood", -0.15)
		p.PM([22, 27, 1, 18, 21, 38], "wood", 0.05)
		p.P([20, 16, 32, 9, 44, 16, 43, 35, 32, 50, 21, 35], "wood", 0.18)
		for q: Array in [[24, 17, 26, 24], [30, 12, 29, 21], [36, 13, 37, 22], [41, 20, 39, 26], [24, 36, 28, 44], [40, 36, 36, 45]]:
			p.L(q[0], q[1], q[2], q[3], 1, "wood", -0.35, false)
		p.EM(26, 28, 4, 5.5, "coat", -0.45)
		p.E(32, 41, 3.5, 5, "coat", -0.45)
		p.spark(26, 30, 1, "green")
		p.spark(38, 30, 1, "green")
		p.LM(22, 16, 13, 8, 3, "wood")
		p.LM(13, 8, 9, -2, 2, "wood")
		p.LM(14, 9, 4, 9, 2, "wood")
		p.LM(26, 12, 23, 1, 2, "wood")
		p.EM(5, 8, 2, 2, "red")
		p.EM(23, 2, 2, 2, "red")
		p.EM(20, 50, 4, 2.5, "green", 0.1)
		p.E(43, 18, 3, 2, "green", 0.1))

	_portrait("xerife", "steel", func() -> void:
		p.P([4, 66, 12, 50, 32, 45, 52, 50, 60, 66], "steel", -0.22)
		p.P([26, 46, 38, 46, 34, 66, 30, 66], "cloth", 0.0)
		p.P([30, 48, 34, 48, 35, 62, 32, 66, 29, 62], "red", -0.1)
		p.P([20, 20, 44, 20, 43, 36, 37, 47, 27, 47, 21, 36], "cloth", 0.12)
		p.P([24, 28, 40, 28, 40, 30, 24, 30], "cloth", -0.2, false)
		p.P([26, 37, 38, 37, 37, 39, 27, 39], "cloth", -0.15, false)
		for y in range(24, 44, 4):
			p.L(22, y, 24, y + 1, 1, "red", -0.15, false)
			p.L(42, y, 40, y + 1, 1, "red", -0.15, false)
		p.E(32, 20, 28, 5, "coat", -0.05)
		p.P([19, 20, 21, 3, 32, 6, 43, 3, 45, 20], "coat", 0.08)
		p.P([19, 15, 45, 15, 45, 19, 19, 19], "leather")
		_star(32, 11, 6, "gold")
		_star(16, 57, 6, "gold"))

	_portrait("madre", "red", func() -> void:
		for i in 28:
			var a := i * TAU / 28.0
			p.L(32 + cos(a) * 24, 27 + sin(a) * 24, 32 + cos(a) * (30 if i % 2 == 0 else 27), 27 + sin(a) * (30 if i % 2 == 0 else 27), 1, "gold", 0.0, false)
		p.P([6, 66, 14, 30, 22, 8, 32, 3, 42, 8, 50, 30, 58, 66], "coat", -0.08)
		p.P([20, 14, 32, 8, 44, 14, 45, 38, 32, 54, 19, 38], "cloth", 0.08)
		p.P([23, 22, 32, 17, 41, 22, 40, 34, 32, 43, 24, 34], "skin", -0.05)
		p.P([24, 24, 30, 27, 30, 29, 24, 28], "coat", -0.4, false)
		p.P([40, 24, 34, 27, 34, 29, 40, 28], "coat", -0.4, false)
		p.L(27, 29, 26, 37, 2, "red", 0.0, false)
		p.L(37, 29, 38, 36, 2, "red", 0.0, false)
		p.P([26, 36, 38, 36, 38, 39, 26, 39], "bone", 0.2, false)
		p.L(26, 38, 38, 38, 1, "coat", -0.4, false)
		for x in [28, 31, 34, 37]:
			p.L(x, 35, x, 40, 1, "coat", -0.4, false)
		p.L(32, 51, 32, 66, 3, "gold")
		p.L(27, 57, 37, 57, 3, "gold"))

	_portrait("carrasco", "bone", func() -> void:
		p.L(54, 66, 50, 10, 3, "wood")
		p.P([48, 4, 60, 2, 63, 14, 59, 26, 50, 20], "steel", 0.05)
		p.L(61, 6, 60, 24, 2, "red", 0.0, false)
		p.P([2, 66, 10, 50, 32, 44, 50, 50, 56, 66], "cloth", -0.05)
		p.P([10, 52, 32, 47, 50, 52, 49, 57, 32, 52, 11, 57], "leather")
		p.P([19, 24, 45, 24, 47, 46, 40, 54, 24, 54, 17, 46], "coat", 0.04)
		p.E(32, 22, 14, 15, "coat", 0.08)
		p.P([20, 24, 44, 24, 44, 44, 20, 44], "coat", 0.06, false)
		p.P([22, 26, 42, 26, 41, 35, 34, 34, 32, 37, 30, 34, 23, 35], "bone", -0.05)
		p.P([24, 28, 30, 30, 29, 33, 25, 32], "coat", -0.45, false)
		p.P([40, 28, 34, 30, 35, 33, 39, 32], "coat", -0.45, false)
		p.spark(27, 31, 3, "red")
		p.spark(37, 31, 3, "red")
		for y in range(38, 52, 4):
			p.L(30, y, 34, y + 1, 1, "leather", 0.25, false)
		p.L(32, 37, 32, 53, 1, "coat", -0.35, false)
		p.L(18, 50, 46, 50, 3, "leather", 0.05)
		p.grime(16, 8, 32, 44, "cloth", 3, 0.05))
	_portrait("barao", "red", func() -> void:
		p.glow(32, 26, 44, "red", 3.6)
		p.P([4, 66, 12, 50, 32, 45, 52, 50, 60, 66], "coat", -0.08)
		p.PM([26, 46, 14, 50, 24, 62], "red", -0.1)
		p.P([27, 47, 37, 47, 34, 66, 30, 66], "cloth", 0.08)
		p.PM([32, 51, 25, 48, 25, 55], "gold")
		p.PM([22, 19, 10, 12, 7, -1, 14, 6, 26, 11], "bone", 0.05)
		p.P([20, 17, 32, 9, 44, 17, 43, 34, 32, 49, 21, 34], "red", 0.06)
		p.P([20, 18, 32, 9, 44, 18, 38, 18, 32, 25, 26, 18], "coat", -0.2)
		p.PM([22, 23, 30, 28, 29, 31, 23, 28], "coat", -0.4, false)
		p.spark(27, 28, 2, "gold")
		p.spark(37, 28, 2, "gold")
		p.P([22, 36, 27, 34, 32, 36, 37, 34, 42, 36, 37, 38, 32, 37, 27, 38], "coat", -0.3, false)
		p.P([26, 39, 38, 39, 32, 43], "bone", 0.2)
		p.P([30, 44, 34, 44, 32, 53], "coat", -0.2)
		p.L(32, 29, 32, 34, 1, "red", -0.3, false))


func _star(cx: float, cy: float, r: float, ramp: String) -> void:
	var pts := []
	for i in 10:
		var a := i * TAU / 10.0 - PI / 2.0
		var d := r if i % 2 == 0 else r * 0.45
		pts.append(cx + cos(a) * d)
		pts.append(cy + sin(a) * d)
	p.P(pts, ramp, 0.12)


func _card(id: String, ramp: String, draw: Callable) -> void:
	p.begin(64, 74, hash(id))
	p.rays(32, 36, ramp, 14)
	draw.call()
	p.save(ART + "cards/%s.png" % id)


func _bullet(x: float, y: float, r: float, tall: float, tip: String, shell: String) -> void:
	p.P([x - r, y + tall * 0.5, x - r, y + tall * 0.25, x - r * 0.75, y + tall * 0.1, x, y, x + r * 0.75, y + tall * 0.1, x + r, y + tall * 0.25, x + r, y + tall * 0.5], tip, 0.1)
	p.P([x - r, y + tall * 0.45, x + r, y + tall * 0.45, x + r, y + tall * 0.92, x - r, y + tall * 0.92], shell)
	p.P([x - r - 1, y + tall * 0.9, x + r + 1, y + tall * 0.9, x + r + 1, y + tall, x - r - 1, y + tall], shell, 0.1)


func _cards_lead() -> void:
	_card("revolver", "gold", func() -> void:
		p.P([40, 36, 51, 34, 57, 56, 54, 60, 45, 59], "wood", 0.05)
		p.P([6, 24, 36, 24, 36, 31, 6, 31], "steel", 0.05)
		p.P([10, 31, 32, 31, 32, 35, 10, 35], "steel", -0.12)
		p.P([32, 22, 50, 22, 54, 28, 52, 38, 36, 40, 32, 36], "steel", 0.0)
		p.E(37, 31, 7, 8, "steel", 0.08)
		p.L(33, 28, 41, 28, 1, "steel", -0.35, false)
		p.L(33, 33, 41, 33, 1, "steel", -0.35, false)
		p.L(50, 22, 56, 17, 3, "steel")
		p.L(33, 41, 36, 49, 2, "steel")
		p.L(36, 49, 43, 47, 2, "steel")
		p.L(39, 41, 38, 45, 2, "steel")
		p.P([7, 20, 10, 20, 10, 24, 7, 24], "steel")
		p.grime(7, 24, 44, 14, "gold", 1, 0.12)
		p.grime(7, 24, 44, 14, "red", 2, 0.05))
	_card("prata", "gold", func() -> void:
		_bullet(32, 8, 12, 58, "steel", "steel")
		p.L(26, 20, 23, 34, 2, "cloth", 0.5, false)
		p.L(21, 46, 43, 46, 1, "steel", -0.4, false)
		p.L(32, 48, 32, 58, 2, "gold", 0.2)
		p.L(28, 51, 36, 51, 2, "gold", 0.2)
		for q: Array in [[12, 18], [51, 26], [14, 52]]:
			p.bitmap(q[0], q[1], "cloth", "..4../..4../44444/..4../..4.."))
	_card("espingarda", "gold", func() -> void:
		p.P([8, 62, 3, 52, 20, 36, 28, 42], "wood", 0.05)
		p.L(22, 40, 58, 8, 5, "steel", -0.05)
		p.L(26, 44, 61, 13, 5, "steel", 0.05)
		p.P([28, 42, 36, 34, 41, 39, 32, 48], "wood", 0.1)
		p.L(24, 46, 28, 52, 2, "steel")
		_bullet(46, 46, 5, 22, "red", "gold")
		_bullet(14, 10, 5, 22, "red", "gold")
		p.bitmap(9, 53, "bone", SKULL))
	_card("costas", "gold", func() -> void:
		p.P([8, 76, 14, 44, 26, 36, 38, 36, 50, 44, 56, 76], "leather", -0.1)
		p.L(32, 40, 32, 74, 1, "leather", -0.35, false)
		p.P([25, 26, 39, 26, 39, 38, 25, 38], "skin", -0.2)
		p.E(32, 22, 24, 5, "coat", 0.05)
		p.P([21, 22, 23, 8, 41, 8, 43, 22], "coat", 0.1)
		p.E(35, 53, 5, 5, "red", -0.1)
		p.E(35, 53, 2.5, 2.5, "coat", -0.45, false)
		p.L(35, 57, 34, 70, 2, "red", 0.05, false)
		p.L(38, 56, 39, 64, 1, "red", 0.05, false)
		p.L(62, 30, 40, 50, 1, "gold", 0.5, false))
	_card("rifle", "gold", func() -> void:
		for i in 40:
			var a := i * TAU / 40.0
			p.L(32 + cos(a) * 21, 32 + sin(a) * 21, 32 + cos(a) * 22, 32 + sin(a) * 22, 1, "red", 0.1, false)
		for q: Array in [[32, 4, 32, 18], [32, 46, 32, 60], [4, 32, 18, 32], [46, 32, 60, 32]]:
			p.L(q[0], q[1], q[2], q[3], 1, "red", 0.1, false)
		p.P([3, 66, 2, 56, 22, 40, 27, 46], "wood")
		p.L(20, 45, 61, 11, 4, "steel", 0.0)
		p.L(24, 45, 42, 30, 5, "wood", 0.08)
		p.L(26, 32, 44, 18, 5, "steel", 0.08)
		p.E(45, 17, 3.5, 3.5, "cyan", 0.1)
		p.L(24, 48, 28, 54, 2, "steel"))
	_card("ultima", "red", func() -> void:
		p.glow(32, 36, 46, "red", 3.4)
		_bullet(32, 6, 14, 62, "red", "gold")
		p.E(32, 45, 8, 7, "bone", 0.12)
		p.P([28, 49, 36, 49, 35, 55, 29, 55], "bone", 0.05)
		p.E(29, 45, 2.2, 2.5, "coat", -0.45, false)
		p.E(35, 45, 2.2, 2.5, "coat", -0.45, false)
		p.L(31, 51, 31, 55, 1, "coat", -0.4, false)
		p.L(33, 51, 33, 55, 1, "coat", -0.4, false)
		p.L(26, 18, 24, 30, 2, "gold", 0.4, false)
		for q: Array in [[8, 30], [54, 18], [52, 56], [10, 60]]:
			p.spark(q[0], q[1], 3, "gold"))


func _cards_curse() -> void:
	_card("olhado", "green", func() -> void:
		for q: Array in [[18, 48, 12, 64], [28, 54, 27, 70], [38, 54, 40, 66], [47, 48, 54, 62]]:
			p.L(q[0], q[1], q[2], q[3], 2, "green", 0.15)
			p.E(q[2], q[3], 3, 3, "green", 0.2)
		p.P([2, 34, 16, 20, 32, 14, 48, 20, 62, 34, 48, 48, 32, 54, 16, 48], "bone", 0.12)
		for q: Array in [[6, 34, 18, 30], [8, 38, 19, 38], [58, 34, 46, 30], [56, 38, 46, 39]]:
			p.L(q[0], q[1], q[2], q[3], 1, "red", 0.0, false)
		p.E(32, 34, 14, 14, "green", 0.08)
		p.P([32, 21, 37, 34, 32, 47, 27, 34], "coat", -0.45)
		p.E(27, 28, 2.5, 2.5, "cloth", 0.5, false)
		p.L(4, 26, 24, 12, 3, "green", -0.2)
		p.L(60, 26, 40, 12, 3, "green", -0.2))
	_card("febre", "green", func() -> void:
		for i in 12:
			var a := i * TAU / 12.0
			p.P([32 + cos(a - 0.13) * 20, 28 + sin(a - 0.13) * 20, 32 + cos(a) * 29, 28 + sin(a) * 29, 32 + cos(a + 0.13) * 20, 28 + sin(a + 0.13) * 20], "gold", 0.05)
		p.E(32, 28, 18, 18, "gold", 0.05)
		p.EM(25, 25, 4.5, 5, "red", -0.35)
		p.P([32, 30, 29, 35, 35, 35], "red", -0.3)
		p.P([22, 38, 42, 38, 39, 43, 25, 43], "red", -0.3)
		for x in [26, 30, 34, 38]:
			p.L(x, 38, x, 42, 1, "gold", 0.2, false)
		p.P([-2, 76, -2, 60, 18, 54, 40, 62, 66, 56, 66, 76], "gold", -0.2)
		p.L(52, 66, 52, 50, 4, "green", 0.05)
		p.L(52, 60, 46, 57, 3, "green", 0.05)
		p.L(46, 57, 46, 52, 3, "green", 0.05)
		p.E(14, 66, 4, 3.5, "bone", 0.1))
	_card("sangue", "green", func() -> void:
		p.P([12, 8, 50, 5, 54, 64, 16, 69], "bone", 0.1)
		p.P([10, 5, 51, 3, 52, 10, 12, 12], "bone", -0.1)
		p.P([14, 64, 55, 60, 55, 67, 16, 72], "bone", -0.1)
		for q: Array in [[19, 20, 27, 18], [30, 19, 33, 23], [36, 18, 45, 19], [20, 28, 24, 32], [27, 28, 38, 27], [41, 27, 46, 31], [21, 38, 34, 37], [37, 36, 46, 39]]:
			p.L(q[0], q[1], q[2], q[3], 2, "red", 0.0, false)
		p.L(24, 38, 24, 50, 1, "red", 0.0, false)
		p.L(42, 38, 42, 47, 1, "red", 0.0, false)
		p.P([58, 14, 63, 12, 42, 52, 37, 57, 38, 50], "steel", 0.1)
		p.L(56, 20, 64, 24, 3, "gold")
		p.E(36, 60, 5, 2.5, "red", 0.0, false))
	_card("sanguessuga", "green", func() -> void:
		var last := Vector2(10, 62)
		for i in 12:
			var s := i / 11.0
			var at := Vector2(12 + 34 * s + sin(s * 7.0) * 9, 62 - 34 * s)
			p.E(at.x, at.y, 6 + s * 5, 6 + s * 4, "purple" if i % 2 == 0 else "red", -0.05)
			last = at
		p.E(last.x, last.y - 4, 14, 13, "red", 0.0)
		p.E(last.x, last.y - 4, 9, 8.5, "coat", -0.45)
		for i in 10:
			var a := i * TAU / 10.0
			var c := Vector2(last.x, last.y - 4)
			var d := Vector2.from_angle(a)
			var e := d.orthogonal() * 2.0
			var o := c + d * 9.0
			var t := c + d * 4.0
			p.P([o.x + e.x, o.y + e.y, o.x - e.x, o.y - e.y, t.x, t.y], "bone", 0.2, false)
		p.spark(18, 18, 6, "cyan")
		p.L(21, 20, 34, 24, 1, "cyan", 0.2, false))
	_card("coro", "green", func() -> void:
		p.L(0, 6, 64, 6, 6, "wood")
		for q: Array in [[13, 30], [32, 42], [51, 28]]:
			var x: int = q[0]
			var y: int = q[1]
			p.L(x, 8, x, y, 2, "gold", -0.05)
			p.E(x, y + 9, 9, 9, "bone", 0.08)
			p.P([x - 5, y + 14, x + 5, y + 14, x + 4, y + 21, x - 4, y + 21], "bone", 0.0)
			p.E(x - 3.5, y + 9, 2.5, 3, "coat", -0.45, false)
			p.E(x + 3.5, y + 9, 2.5, 3, "coat", -0.45, false)
			p.E(x, y + 17, 2, 3, "coat", -0.45, false)
			p.L(x - 7, y + 2, x + 7, y + 2, 3, "gold", -0.05)
			p.spark(x - 3, y + 9, 1, "green")
			p.spark(x + 4, y + 9, 1, "green"))
	_card("contrato", "red", func() -> void:
		p.glow(32, 62, 60, "red", 3.6)
		p.P([10, 10, 52, 6, 55, 58, 14, 62], "bone", 0.05)
		for y in [18, 23, 28]:
			p.L(18, y, 47, y - 2, 1, "bone", -0.35, false)
		p.E(33, 42, 10, 10, "red", 0.05)
		p.PM([26, 37, 20, 32, 20, 26, 29, 34], "red", 0.1)
		p.E(29, 41, 1.8, 1.8, "gold", 0.4, false)
		p.E(37, 41, 1.8, 1.8, "gold", 0.4, false)
		p.L(29, 47, 37, 47, 1, "coat", -0.4, false)
		for i in 9:
			var x := 4 + i * 7
			var t := 48 + (i * 5) % 12
			p.P([x - 5, 76, x - 3, t + 10, x, t, x + 4, t + 11, x + 5, 76], "red" if i % 2 == 0 else "gold", 0.1, false))


func _cards_shroud() -> void:
	_card("poncho", "purple", func() -> void:
		p.P([32, 28, 48, 36, 58, 70, 50, 64, 44, 72, 36, 65, 28, 72, 20, 64, 12, 70, 6, 70, 16, 36], "red", -0.05)
		p.P([14, 46, 50, 46, 52, 51, 12, 51], "gold", 0.0, false)
		for i in 8:
			p.P([14 + i * 5, 57, 17 + i * 5, 53, 19 + i * 5, 57], "cyan", 0.05, false)
		p.E(32, 26, 9, 10, "coat", -0.45)
		p.spark(28, 26, 3, "cyan")
		p.spark(36, 26, 3, "cyan")
		p.E(32, 17, 24, 4.5, "leather", 0.05)
		p.P([21, 17, 24, 3, 32, 6, 40, 3, 43, 17], "leather", 0.1)
		p.P([21, 12, 43, 12, 43, 16, 21, 16], "purple", 0.1))
	_card("caixao", "purple", func() -> void:
		p.P([22, 3, 42, 3, 53, 22, 45, 71, 19, 71, 11, 22], "steel", -0.05)
		p.P([24, 8, 40, 8, 48, 23, 41, 66, 23, 66, 16, 23], "steel", 0.08)
		p.L(32, 14, 32, 40, 4, "gold")
		p.L(25, 22, 39, 22, 4, "gold")
		for i in 9:
			p.E(8 + i * 6, 40 + i * 2, 3.2, 2.4, "steel", 0.15 if i % 2 == 0 else -0.1)
			p.E(56 - i * 6, 42 + i * 2, 3.2, 2.4, "steel", 0.15 if i % 2 == 0 else -0.1)
		p.P([27, 46, 37, 46, 37, 57, 27, 57], "gold", 0.05)
		p.E(32, 50, 2, 2, "coat", -0.45, false)
		p.L(32, 51, 32, 54, 1, "coat", -0.45, false))
	_card("viuva", "purple", func() -> void:
		p.P([10, 76, 14, 26, 24, 8, 32, 4, 40, 8, 50, 26, 54, 76], "coat", 0.0)
		p.P([23, 22, 32, 15, 41, 22, 39, 37, 32, 46, 25, 37], "cloth", 0.1)
		p.EM(28, 28, 3, 2.5, "coat", -0.45, false)
		p.L(27, 31, 27, 39, 1, "coat", -0.4, false)
		p.L(37, 31, 37, 37, 1, "coat", -0.4, false)
		p.P([29, 39, 35, 39, 32, 42], "red", 0.05, false)
		for side in [0, 1]:
			var f := 1.0 if side == 0 else -1.0
			var b := 0.0 if side == 0 else 64.0
			p.L(b + f * 2, 70, b + f * 18, 54, 4, "bone", 0.05)
			for i in 4:
				p.L(b + f * 18, 54, b + f * (28 + i * 3), 47 + i * 6, 2, "bone", 0.1)
		p.E(32, 60, 7, 7, "red", 0.05)
		p.E(32, 60, 3.5, 3.5, "red", 0.25)
		p.PM([25, 63, 18, 66, 24, 69], "green"))
	_card("veu", "purple", func() -> void:
		for i in 26:
			var s := i / 25.0
			var r := 3.0 + s * 9.0
			p.E(32 + sin(s * 9.0) * (6 + s * 14), 44 - s * 38, r, r * 0.6, "cloth", -0.12 + 0.12 * sin(i * 1.7), false)
		p.bitmap(38, 12, "bone", SKULL)
		p.bitmap(15, 22, "bone", SKULL)
		p.P([20, 46, 44, 46, 48, 54, 44, 68, 38, 72, 26, 72, 20, 68, 16, 54], "steel", 0.0)
		p.P([18, 42, 46, 42, 46, 47, 18, 47], "gold", 0.05)
		p.P([18, 55, 46, 55, 46, 58, 18, 58], "gold", -0.05, false)
		p.spark(32, 63, 3, "purple"))
	_card("rosario", "purple", func() -> void:
		for i in 19:
			var a := PI * 0.62 + i * TAU * 0.88 / 18.0
			var at := Vector2(32 + cos(a) * 22, 27 + sin(a) * 21)
			if i % 3 == 0:
				p.E(at.x, at.y, 3.5, 3.5, "red", 0.05)
			else:
				p.P([at.x - 3, at.y - 3, at.x + 3, at.y - 3, at.x + 2.5, at.y + 1, at.x + 1.5, at.y + 5, at.x, at.y + 2, at.x - 1.5, at.y + 5, at.x - 2.5, at.y + 1], "bone", 0.15)
		p.L(32, 46, 32, 72, 5, "gold", 0.05)
		p.L(24, 55, 40, 55, 5, "gold", 0.05)
		p.E(32, 55, 3, 3, "red", 0.15)
		p.spark(32, 27, 9, "purple"))
	_card("cova", "purple", func() -> void:
		p.P([16, 44, 16, 14, 22, 6, 32, 3, 42, 6, 48, 14, 48, 44], "steel", 0.0)
		p.bitmap(25, 14, "coat", "00..0.00./0.0.0.0.0/00..0.00./0.0.0.0../0.0.0.0..")
		p.L(40, 8, 36, 20, 1, "steel", -0.35, false)
		p.L(36, 20, 41, 28, 1, "steel", -0.35, false)
		p.P([-2, 76, -2, 46, 14, 41, 50, 41, 66, 46, 66, 76], "leather", -0.05)
		p.P([10, 72, 15, 48, 49, 48, 54, 72], "coat", -0.45)
		p.L(34, 74, 33, 52, 5, "elf", 0.05)
		for q: Array in [[26, 44], [30, 38], [35, 37], [40, 41]]:
			p.L(33, 51, q[0], q[1], 2.5, "elf", 0.1)
		p.L(56, 66, 58, 22, 3, "wood")
		p.P([53, 58, 62, 58, 61, 70, 57, 74, 53, 70], "steel", 0.05)
		p.grime(0, 44, 64, 30, "leather", 3, 0.04))


func _icon(id: String, size: int, draw: Callable) -> void:
	p.begin(size, size, 3)
	draw.call()
	p.save(ART + "icons/%s.png" % id)


func _icons() -> void:
	_icon("chumbo", 16, func() -> void: _bullet(8, 1, 3.5, 13.5, "gold", "leather"))
	_icon("praga", 16, func() -> void:
		p.P([1, 7, 5, 3, 11, 3, 15, 7, 11, 11, 5, 11], "green", 0.15)
		p.E(8, 7, 3, 3, "coat", -0.45, false)
		p.L(8, 5, 8, 9, 1, "green", 0.45, false)
		for x in [4, 8, 12]:
			p.L(x, 13, x, 14, 1, "green", 0.1, false))
	_icon("sudario", 16, func() -> void:
		p.P([5, 1, 11, 1, 14, 6, 11, 15, 5, 15, 2, 6], "purple", 0.1)
		p.L(8, 4, 8, 11, 1.4, "cloth", 0.4, false)
		p.L(6, 6, 10, 6, 1.4, "cloth", 0.4, false))
	_icon("caveira", 16, func() -> void:
		p.E(8, 6.5, 6.5, 5.6, "bone", 0.2)
		p.P([4.5, 10, 11.5, 10, 11, 14.5, 5, 14.5], "bone", 0.15)
		p.E(5.5, 7, 1.7, 1.9, "coat", -0.45, false)
		p.E(10.5, 7, 1.7, 1.9, "coat", -0.45, false)
		p.put(8, 9, p.INK)
		p.put(7, 10, p.INK)
		p.put(8, 10, p.INK)
		for x in [6, 8, 10]:
			p.put(x, 13, p.INK)
			p.put(x, 14, p.INK))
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


func _relics() -> void:
	_icon("dado", 28, func() -> void:
		p.P([14, 2, 26, 8, 14, 14, 2, 8], "bone", 0.25)
		p.P([2, 8, 14, 14, 14, 26, 2, 20], "bone", 0.05)
		p.P([26, 8, 14, 14, 14, 26, 26, 20], "bone", -0.15)
		p.E(14, 8, 2.5, 1.3, "red", -0.1, false)
		for q: Array in [[6, 14], [10, 20], [18, 17], [22, 15], [18, 22], [22, 20]]:
			p.E(q[0], q[1], 1.3, 1.6, "red", -0.1, false))
	_icon("ferradura", 28, func() -> void:
		for i in 22:
			var a := PI * 0.7 + i * PI * 1.6 / 21.0
			p.E(14 + cos(a) * 9, 13 + sin(a) * 10, 3.6, 3.6, "steel", 0.05, i in [0, 21])
		for i in 6:
			var a := PI * 0.8 + i * PI * 1.4 / 5.0
			p.put(int(14 + cos(a) * 9), int(13 + sin(a) * 10), p.INK)
		p.grime(2, 2, 24, 24, "red", 2, 0.08))
	_icon("frasco", 28, func() -> void:
		p.P([11, 7, 17, 7, 18, 12, 24, 20, 22, 26, 6, 26, 4, 20, 10, 12], "cyan", 0.0)
		p.P([10, 3, 18, 3, 18, 7, 10, 7], "wood", 0.1)
		p.L(9, 17, 8, 22, 1.5, "cloth", 0.5, false)
		p.spark(15, 20, 4, "cyan"))
	_icon("dente", 28, func() -> void:
		p.L(4, 2, 14, 9, 1.5, "gold")
		p.L(24, 2, 14, 9, 1.5, "gold")
		p.P([7, 8, 21, 8, 22, 15, 19, 26, 16, 19, 12, 19, 9, 26, 6, 15], "bone", 0.18)
		p.L(17, 12, 18, 17, 1, "red", 0.0, false))
	_icon("estrela", 28, func() -> void:
		_star(14, 14, 13, "gold")
		p.E(14, 14, 3, 3, "coat", -0.45)
		p.L(16, 16, 20, 20, 1, "coat", -0.4, false))
	_icon("vela", 28, func() -> void:
		p.P([9, 12, 19, 12, 20, 25, 8, 25], "coat", 0.15)
		p.L(10, 13, 10, 19, 2, "coat", 0.35, false)
		p.P([14, 1, 17, 6, 16, 10, 14, 12, 12, 10, 11, 6], "green", 0.3)
		p.E(14, 26, 9, 2, "gold", 0.0))
	_icon("mortalha", 28, func() -> void:
		p.P([5, 5, 14, 2, 23, 5, 25, 24, 20, 21, 16, 26, 11, 22, 6, 26, 3, 22], "cloth", 0.12)
		p.EM(11, 12, 2, 2.5, "purple", -0.25, false)
		p.E(14, 18, 2, 1.5, "purple", -0.25, false))


func _box(x: int, y: int, bw: int, bh: int, c: Color) -> void:
	for yy in range(y, y + bh):
		for xx in range(x, x + bw):
			p.put(xx, yy, c)


func _nine(id: String, fill: String, level: int, edge: String, lift: int) -> void:
	p.begin(24, 24)
	_box(1, 0, 22, 24, p.INK)
	_box(0, 1, 24, 22, p.INK)
	_box(1, 1, 22, 22, p.col(edge, 2 + lift))
	_box(1, 1, 22, 1, p.col(edge, 3 + lift))
	_box(1, 1, 1, 22, p.col(edge, 3 + lift))
	_box(1, 22, 22, 1, p.col(edge, 1 + lift))
	_box(22, 1, 1, 22, p.col(edge, 1 + lift))
	_box(2, 2, 20, 20, p.INK)
	_box(3, 3, 18, 18, p.col(fill, level))
	_box(3, 3, 18, 1, p.col(fill, level + 1))
	_box(3, 20, 18, 1, p.col(fill, maxi(level - 1, 0)))
	for q: Array in [[1, 1], [21, 1], [1, 21], [21, 21]]:
		_box(q[0], q[1], 2, 2, p.col(edge, 4))
	p.save(ART + "ui/%s.png" % id)


func _frames() -> void:
	_nine("panel", "night", 1, "leather", 0)
	_nine("button", "leather", 1, "gold", -1)
	_nine("button_hover", "leather", 2, "gold", 0)
	_nine("button_pressed", "red", 1, "gold", 0)
	_nine("button_disabled", "night", 1, "coat", 0)
	_nine("frame", "night", 0, "gold", -1)
	p.begin(24, 24)
	for i in 24:
		if i < 6 or i > 17:
			for q: Array in [[i, 0], [i, 23], [0, i], [23, i]]:
				p.put(q[0], q[1], p.col("gold", 4))
	p.save(ART + "ui/focus.png")

	# Cartas: papel velho por fora, filete do naipe, janela para a ilustração.
	for s: Array in [["chumbo", "gold"], ["praga", "green"], ["sudario", "purple"]]:
		p.begin(72, 100, 5)
		p.P([2, 0, 70, 0, 72, 2, 72, 98, 70, 100, 2, 100, 0, 98, 0, 2], "bone", 0.12, false)
		p.grime(0, 0, 72, 100, "bone", 1, 0.03)
		_box(3, 3, 66, 94, p.INK)
		_box(4, 4, 64, 92, p.col(s[1], 2))
		_box(4, 4, 64, 1, p.col(s[1], 3))
		_box(4, 4, 1, 92, p.col(s[1], 3))
		_box(5, 5, 62, 74, p.INK)
		_box(5, 80, 62, 15, p.col(s[1], 0))
		_box(5, 80, 62, 1, p.col(s[1], 1))
		for i in 72:
			p.put(i, 0, p.col("bone", 4) if i > 1 and i < 70 else Color.TRANSPARENT)
			p.put(i, 99, p.col("bone", 1) if i > 1 and i < 70 else Color.TRANSPARENT)
		p.save(ART + "ui/card_%s.png" % s[0])

	p.begin(72, 100, 5)
	p.P([2, 0, 70, 0, 72, 2, 72, 98, 70, 100, 2, 100, 0, 98, 0, 2], "bone", 0.05, false)
	_box(3, 3, 66, 94, p.INK)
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
	p.save(ART + "ui/card_back.png")

	for s: Array in [["chumbo", "gold"], ["praga", "green"], ["sudario", "purple"]]:
		p.begin(38, 54, 5)
		p.P([1, 0, 37, 0, 38, 1, 38, 53, 37, 54, 1, 54, 0, 53, 0, 1], "bone", 0.05, false)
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


func _scenery() -> void:
	# Lua que é quase uma caveira.
	p.begin(120, 120, 9)
	p.E(60, 60, 56, 56, "red", 0.12, false)
	for q: Array in [[41, 54, 13, 14], [80, 54, 13, 14], [60, 78, 5, 8]]:
		p.E(q[0], q[1], q[2], q[3], "red", -0.22, false)
	for q: Array in [[24, 74, 6, 5], [92, 82, 7, 5], [62, 20, 9, 5], [34, 28, 5, 4], [86, 28, 4, 3], [50, 98, 4, 3], [74, 100, 5, 3], [62, 97, 3, 4]]:
		p.E(q[0], q[1], q[2], q[3], "red", -0.12, false)
	p.save(ART + "scene/moon.png")

	# Mesas de pedra ao longe.
	p.begin(960, 130, 11)
	for m: Array in [[-20, 190, 46], [150, 120, 70], [330, 210, 34], [560, 130, 62], [690, 200, 40], [860, 140, 74]]:
		var x: int = m[0]
		var mw: int = m[1]
		var t: int = m[2]
		p.P([x, 130, x + 14, t + 18, x + 26, t + 14, x + 30, t, x + mw - 34, t + 2, x + mw - 26, t + 16, x + mw - 10, t + 22, x + mw, 130], "night", 0.12, false)
	p.save(ART + "scene/far.png")

	# Última Graça.
	p.begin(960, 190, 12)
	for b: Array in [[20, 70, 86, 0], [104, 92, 104, 1], [212, 60, 70, 0], [640, 84, 98, 1], [736, 64, 76, 0], [812, 100, 92, 1]]:
		_house(b[0], b[1], b[2], b[3])
	_church(300)
	_gallows(500)
	_tower(580)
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
	p.glow(100, 78, 105, "red", 2.4)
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
	p.glow(100, 50, 110, "purple", 2.0)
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
			var c := p.tone("bone", light, x, y, 0.8) if local < 0.62 else p.tone("red", 1.25 - local * 0.7, x, y, 0.9)
			if local < 0.12 or edge:
				c = p.col("bone", 4)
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
