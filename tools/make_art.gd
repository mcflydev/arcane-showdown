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


## Retrato pequeno (duelo e caminho) e versão com o dobro de detalhe (escolha e finais).
func _portrait(id: String, ramp: String, draw: Callable) -> void:
	for k in [1, 2]:
		p.begin(64, 64, hash(id), k)
		draw.call()
		p.rim(ramp)
		var figure := p.img
		p.begin(64, 64, hash(id), k)
		p.dusk(ramp)
		p.img.blend_rect(figure, Rect2i(Vector2i.ZERO, figure.get_size()), Vector2i.ZERO)
		p.save(ART + "portraits/%s%s.png" % [id, "_big" if k == 2 else ""])


## Chapéu de aba larga, com as pontas viradas para cima.
func _hat(ramp: String, band: String, b := 0.0) -> void:
	p.P([19, 20, 20, 6, 26, 2, 32, 5, 38, 2, 44, 6, 45, 20], ramp, b + 0.05)
	p.L(32, 6, 32, 13, 1, ramp, b - 0.3, false)
	p.P([19, 15, 45, 15, 46, 20, 18, 20], band, -0.05)
	p.P([1, 11, 8, 17, 20, 19, 44, 19, 56, 17, 63, 11, 58, 22, 45, 26, 19, 26, 6, 22], ramp, b - 0.03)
	p.L(7, 18, 21, 21, 1, ramp, b + 0.3, false)


## Gola alta de sobretudo.
func _collar(ramp: String, b := 0.0) -> void:
	p.PM([3, 66, 7, 49, 18, 38, 27, 53, 25, 66], ramp, b)
	p.LM(18, 39, 26, 53, 1.5, "gold", 0.05, false)


## Rachaduras em brasa: a marca de quem já vendeu a alma.
func _cracks(ramp: String, lines: Array) -> void:
	for q: Array in lines:
		p.L(q[0], q[1], q[2], q[3], 1.2, ramp, 0.25, false)


func _heroes() -> void:
	_portrait("pistoleiro", "red", func() -> void:
		p.P([4, 66, 10, 50, 24, 45, 40, 45, 54, 50, 60, 66], "coat")
		p.P([24, 48, 40, 48, 36, 66, 28, 66], "cloth", -0.2)
		_collar("leather", -0.05)
		p.E(32, 31, 12, 14, "skin")
		p.P([20, 24, 44, 24, 44, 29, 20, 29], "coat", -0.3, false)
		p.P([19, 33, 32, 31, 45, 33, 43, 44, 32, 57, 21, 44], "red", -0.02)
		p.L(23, 38, 32, 42, 1, "red", -0.35, false)
		p.L(41, 38, 33, 48, 1, "red", -0.35, false)
		p.L(25, 45, 31, 51, 1, "red", -0.3, false)
		p.spark(27, 30, 2, "gold")
		p.spark(38, 30, 4, "red")
		_cracks("gold", [[39, 26, 42, 31], [41, 29, 44, 27]])
		_hat("leather", "gold", -0.08)
		p.bitmap(29, 14, "bone", SKULL)
		# Ombreira de latão e revólver erguido.
		p.E(9, 56, 10, 9, "gold", -0.18)
		p.E(9, 56, 5, 4.5, "leather", -0.1)
		p.spark(9, 56, 3, "red")
		p.P([51, 28, 56, 28, 56, 50, 51, 50], "steel", 0.08)
		p.P([48, 47, 58, 47, 58, 58, 48, 58], "steel", -0.05)
		p.P([49, 57, 58, 57, 62, 66, 52, 66], "wood")
		p.L(52, 31, 52, 45, 1, "gold", 0.1, false)
		p.spark(53, 26, 3, "gold"))

	_portrait("elfo", "green", func() -> void:
		p.P([13, 24, 51, 24, 58, 66, 6, 66], "cloth", 0.05)
		for x in [12, 17, 47, 52]:
			p.L(x, 38, x - (32 - x) * 0.12, 66, 1, "cloth", -0.3, false)
		p.P([10, 66, 18, 54, 28, 49, 36, 49, 46, 54, 54, 66], "green", -0.2)
		p.PM([14, 66, 18, 53, 27, 50, 30, 66], "leather", -0.05)
		p.P([28, 42, 36, 42, 37, 54, 32, 61, 27, 54], "elf", -0.15)
		p.PM([22, 28, 0, 25, 8, 31, 20, 40], "elf")
		p.LM(6, 27, 19, 33, 1, "red", -0.2, false)
		p.P([20, 21, 32, 18, 44, 21, 43, 36, 32, 51, 21, 36], "elf", 0.1)
		p.PM([26, 22, 19, 24, 17, 48, 22, 44, 23, 30], "cloth", 0.1)
		p.PM([23, 29, 30, 32, 29, 35, 24, 34], "coat", -0.35, false)
		p.spark(27, 32, 3, "green")
		p.spark(37, 32, 3, "green")
		_cracks("green", [[25, 37, 24, 43], [39, 36, 40, 44], [40, 41, 37, 45], [30, 53, 32, 58], [34, 52, 33, 56]])
		p.L(29, 43, 35, 43, 1.4, "red", -0.15, false)
		p.L(32, 35, 32, 40, 1, "elf", -0.3, false)
		p.LM(20, 10, 10, 1, 2.5, "wood")
		p.LM(14, 5, 6, 7, 2, "wood")
		p.LM(17, 8, 17, -1, 2, "wood")
		_hat("coat", "green", 0.02)
		p.E(32, 17, 3, 3, "gold", 0.1)
		p.spark(32, 17, 2, "green"))

	_portrait("esqueleto", "cyan", func() -> void:
		# Fogo-fátuo saindo dos ombros.
		p.PM([4, 54, 1, 38, 7, 43, 9, 30, 14, 41, 18, 35, 20, 54], "cyan", -0.02, false)
		p.PM([7, 54, 7, 45, 10, 40, 13, 46, 17, 43, 17, 54], "cyan", 0.35, false)
		p.P([4, 66, 12, 50, 32, 45, 52, 50, 60, 66], "coat", -0.02)
		_collar("coat", 0.08)
		p.P([24, 48, 40, 48, 38, 60, 32, 66, 26, 60], "red", -0.05)
		p.L(27, 53, 37, 55, 1, "red", -0.35, false)
		p.E(32, 29, 14.5, 13, "bone", 0.1)
		p.P([22, 36, 42, 36, 40, 48, 24, 48], "bone", 0.03)
		p.EM(25.5, 31, 5, 5, "coat", -0.45, false)
		p.spark(26, 31, 5, "cyan")
		p.spark(38, 31, 5, "cyan")
		p.P([32, 34, 29, 39, 35, 39], "coat", -0.45, false)
		for x in [25, 28, 31, 34, 37]:
			p.L(x, 42, x, 48, 1, "coat", -0.35, false)
		p.L(24, 43, 40, 43, 1, "coat", -0.35, false)
		p.P([35, 41, 38, 41, 38, 44, 35, 44], "gold", 0.2, false)
		_cracks("cyan", [[41, 25, 38, 28], [43, 33, 41, 38]])
		_hat("coat", "red", 0.02)
		p.L(42, 16, 51, 3, 2, "cloth")
		p.EM(8, 58, 6, 5, "gold", -0.15))

	_portrait("bruxo", "purple", func() -> void:
		p.P([3, 66, 12, 46, 22, 38, 42, 38, 52, 46, 61, 66], "purple", -0.2)
		_collar("purple", -0.1)
		p.E(32, 32, 13, 14, "coat", -0.4)
		p.P([22, 25, 42, 25, 41, 38, 32, 45, 23, 38], "skin", -0.2, false)
		p.P([22, 36, 32, 40, 42, 36, 41, 51, 32, 66, 23, 51], "cloth", 0.05)
		for x in [26, 29, 35, 38]:
			p.L(x, 43, 32 + (x - 32) * 0.4, 60, 1, "cloth", -0.3, false)
		p.L(23, 28, 30, 31, 1.4, "coat", -0.4, false)
		p.L(41, 28, 34, 31, 1.4, "coat", -0.4, false)
		p.spark(27, 32, 3, "purple")
		p.spark(37, 32, 3, "purple")
		_cracks("purple", [[24, 34, 26, 38], [40, 33, 39, 38]])
		# Chifres de carneiro saindo por baixo da aba.
		p.PM([18, 22, 6, 24, 2, 33, 6, 42, 12, 40, 9, 34, 11, 29, 19, 28], "bone", -0.12)
		for q: Array in [[6, 27, 11, 30], [3, 33, 9, 34], [6, 40, 10, 36]]:
			p.LM(q[0], q[1], q[2], q[3], 1, "bone", -0.4, false)
		p.E(32, 21, 26, 4.5, "coat", -0.02)
		p.P([20, 20, 22, 4, 42, 4, 44, 20], "coat", 0.04)
		p.P([20, 13, 44, 13, 44, 18, 20, 18], "purple", 0.08)
		p.E(32, 15.5, 3.5, 3, "gold", 0.1)
		p.spark(32, 15, 2, "red")
		p.EM(14, 55, 4, 4, "gold")
		p.EM(14, 55, 1.5, 1.5, "red")
		p.L(18, 57, 46, 57, 1, "gold", 0.1, false))


func _enemies() -> void:
	_portrait("coveiro", "gold", func() -> void:
		p.L(53, 66, 54, 20, 3, "wood")
		p.P([47, 3, 61, 3, 61, 16, 54, 23, 47, 16], "steel")
		p.P([5, 66, 13, 50, 32, 45, 50, 50, 58, 66], "coat", 0.02)
		_collar("coat", 0.1)
		p.P([26, 48, 38, 48, 34, 66, 30, 66], "cloth", -0.3)
		p.P([21, 22, 43, 22, 42, 39, 36, 49, 28, 49, 22, 39], "elf", -0.08)
		p.P([19, 27, 45, 25, 45, 33, 19, 34], "cloth", 0.05)
		p.L(20, 31, 44, 29, 1, "cloth", -0.35, false)
		p.L(27, 33, 26, 42, 2, "red", -0.05, false)
		p.L(38, 32, 39, 39, 2, "red", -0.05, false)
		p.L(28, 44, 36, 43, 1.4, "coat", -0.35, false)
		_hat("coat", "leather", 0.0)
		p.L(9, 43, 9, 48, 1.5, "gold")
		p.P([4, 48, 14, 48, 15, 61, 3, 61], "gold", -0.15)
		p.P([6, 51, 12, 51, 12, 59, 6, 59], "gold", 0.35, false)
		p.spark(9, 55, 5, "gold"))

	_portrait("bandoleiro", "red", func() -> void:
		p.P([4, 66, 12, 50, 32, 44, 52, 50, 60, 66], "leather", -0.1)
		_collar("leather", 0.02)
		p.L(12, 53, 46, 68, 5, "wood")
		p.L(52, 53, 18, 68, 5, "wood")
		for i in 5:
			p.L(16 + i * 6, 53 + i * 2.7, 15 + i * 6, 57 + i * 2.7, 2, "gold", 0.1, false)
			p.L(48 - i * 6, 53 + i * 2.7, 49 - i * 6, 57 + i * 2.7, 2, "gold", 0.1, false)
		p.P([20, 22, 44, 22, 43, 38, 32, 50, 21, 38], "skin", -0.14)
		p.PM([22, 26, 30, 29, 24, 33], "coat", -0.4, false)
		p.spark(27, 30, 3, "red")
		p.spark(37, 30, 3, "red")
		# Mandíbula de ferro com brasa por dentro.
		p.P([20, 35, 44, 35, 43, 45, 37, 52, 27, 52, 21, 45], "steel", -0.05)
		p.P([24, 38, 40, 38, 38, 47, 26, 47], "red", 0.3, false)
		for x in [25, 29, 33, 37]:
			p.P([x, 37, x + 3.4, 37, x + 1.7, 43], "steel", 0.3, false)
		for x in [27, 31, 35]:
			p.P([x, 48, x + 3.4, 48, x + 1.7, 42], "steel", 0.15, false)
		p.PM([20, 34, 23, 34, 23, 37, 20, 37], "gold", 0.1, false)
		_cracks("gold", [[25, 24, 28, 27], [39, 25, 41, 29]])
		_hat("gold", "red", -0.3))

	_portrait("viuva", "purple", func() -> void:
		p.P([8, 66, 11, 26, 20, 12, 44, 12, 53, 26, 56, 66], "coat", -0.1)
		p.P([27, 42, 37, 42, 38, 54, 26, 54], "cloth", -0.2)
		p.P([10, 66, 20, 54, 32, 50, 44, 54, 54, 66], "purple", -0.25)
		p.P([20, 22, 32, 17, 44, 22, 42, 36, 32, 49, 22, 36], "cloth", 0.12)
		p.EM(26.5, 30, 4.8, 3.8, "coat", -0.45, false)
		p.spark(27, 30, 3, "red")
		p.spark(37, 30, 3, "red")
		p.L(26, 34, 25, 42, 1.2, "coat", -0.4, false)
		p.L(38, 34, 39, 43, 1.2, "coat", -0.4, false)
		p.P([28, 41, 32, 39.5, 36, 41, 32, 44.5], "red", 0.05, false)
		p.L(24, 53, 40, 53, 4, "gold", -0.1)
		p.L(38, 54, 46, 68, 4, "gold", -0.15)
		p.PM([22, 16, 14, 26, 11, 62, 18, 58, 20, 28], "coat", 0.05)
		# Chapéu de luto com rosas.
		p.E(32, 17, 28, 5.5, "coat", 0.02)
		p.P([22, 16, 24, 5, 40, 5, 42, 16], "coat", 0.08)
		p.P([22, 11, 42, 11, 42, 15, 22, 15], "purple", 0.05)
		for q: Array in [[20, 13, 5], [28, 11, 4], [15, 17, 3.5]]:
			p.E(q[0], q[1], q[2], q[2], "red", 0.02)
			p.E(q[0], q[1], q[2] * 0.4, q[2] * 0.4, "red", 0.3, false)
		for y in range(23, 28, 2):
			for x in range(20 + (y / 2) % 2 * 2, 45, 4):
				p.dot(x, y, p.INK))

	_portrait("oco", "green", func() -> void:
		p.P([8, 66, 18, 52, 32, 47, 46, 52, 56, 66], "wood", -0.15)
		p.PM([22, 29, 1, 20, 21, 40], "wood", 0.05)
		p.P([20, 17, 32, 11, 44, 17, 43, 37, 32, 53, 21, 37], "wood", 0.14)
		for q: Array in [[24, 18, 26, 25], [30, 13, 29, 22], [36, 14, 37, 23], [41, 21, 39, 27], [24, 38, 28, 47], [40, 38, 36, 48]]:
			p.L(q[0], q[1], q[2], q[3], 1, "wood", -0.35, false)
		p.EM(26, 30, 4.5, 5.5, "coat", -0.45)
		p.E(32, 44, 4, 5.5, "coat", -0.45)
		p.spark(26, 31, 4, "gold")
		p.spark(38, 31, 4, "gold")
		p.spark(32, 45, 4, "red")
		_cracks("gold", [[32, 22, 31, 28], [31, 28, 33, 33], [23, 60, 28, 54], [28, 54, 32, 62], [42, 62, 38, 55]])
		p.LM(22, 18, 13, 9, 3, "wood")
		p.LM(13, 9, 9, -2, 2, "wood")
		p.LM(14, 10, 3, 10, 2, "wood")
		p.LM(26, 14, 23, 1, 2, "wood")
		p.EM(4, 9, 2.4, 2.4, "red", 0.1)
		p.EM(23, 2, 2.4, 2.4, "red", 0.1)
		p.EM(20, 52, 4, 2.5, "green", 0.1))

	_portrait("xerife", "steel", func() -> void:
		p.P([4, 66, 12, 50, 32, 45, 52, 50, 60, 66], "steel", -0.22)
		_collar("coat", 0.12)
		p.P([26, 48, 38, 48, 34, 66, 30, 66], "cloth", 0.0)
		p.P([30, 50, 34, 50, 35, 63, 32, 67, 29, 63], "red", -0.1)
		p.P([20, 22, 44, 22, 43, 38, 37, 49, 27, 49, 21, 38], "cloth", 0.1)
		p.L(21, 31, 43, 29, 1, "cloth", -0.35, false)
		p.L(22, 40, 41, 37, 1, "cloth", -0.35, false)
		p.L(24, 45, 40, 43, 1, "cloth", -0.35, false)
		# Sem rosto: só uma fenda acesa.
		p.P([24, 32, 32, 34, 40, 32, 39, 35, 32, 37, 25, 35], "coat", -0.45, false)
		_cracks("red", [[26, 34, 32, 35.5], [32, 35.5, 38, 34]])
		p.spark(32, 35, 3, "red")
		_hat("coat", "leather", 0.06)
		_star(32, 13, 7, "gold")
		_star(14, 57, 7, "gold")
		p.spark(14, 57, 2, "red"))

	_portrait("madre", "red", func() -> void:
		# Asas de latão e auréola partida.
		for i in 6:
			p.LM(16, 46 - i * 2, 1 + i * 1.5, 48 - i * 8, 3.4 - i * 0.2, "gold" if i % 2 == 0 else "steel", -0.15)
		for i in 26:
			if i % 9 < 7:
				var a := i * TAU / 26.0
				p.E(32 + cos(a) * 19, 20 + sin(a) * 18, 1.6, 1.6, "gold", 0.25, false)
		p.P([8, 66, 16, 32, 23, 11, 32, 6, 41, 11, 48, 32, 56, 66], "coat", -0.05)
		p.P([21, 17, 32, 11, 43, 17, 44, 40, 32, 56, 20, 40], "cloth", 0.08)
		p.P([23, 24, 32, 19, 41, 24, 40, 36, 32, 46, 24, 36], "skin", -0.05)
		p.PM([24, 26, 30, 29, 30, 32, 24, 31], "coat", -0.4, false)
		p.spark(27, 30, 2, "red")
		p.spark(37, 30, 2, "red")
		p.LM(27, 32, 26, 40, 1.6, "red", 0.1, false)
		p.P([26, 38, 38, 38, 37, 42, 27, 42], "coat", -0.4, false)
		for x in [27, 30, 33, 36]:
			p.P([x, 38, x + 2.4, 38, x + 1.2, 41], "bone", 0.25, false)
		p.L(32, 53, 32, 68, 3, "gold")
		p.L(27, 59, 37, 59, 3, "gold")
		p.spark(32, 59, 2, "red"))

	_portrait("carrasco", "bone", func() -> void:
		p.L(55, 66, 52, 12, 3, "wood")
		p.P([49, 5, 61, 2, 64, 14, 60, 28, 51, 21], "steel", 0.05)
		_cracks("red", [[60, 6, 61, 14], [61, 14, 58, 25]])
		p.P([2, 66, 9, 50, 32, 44, 51, 50, 57, 66], "coat", 0.02)
		p.PM([4, 60, 9, 48, 20, 46, 24, 58], "steel", -0.1)
		p.EM(13, 53, 2, 2, "gold", 0.1)
		p.P([19, 24, 45, 24, 47, 46, 40, 56, 24, 56, 17, 46], "coat", 0.04)
		p.E(32, 22, 14, 15, "coat", 0.08)
		# Máscara de ferro com fornalha na boca.
		p.P([21, 23, 43, 23, 43, 42, 38, 51, 26, 51, 21, 42], "steel", 0.0)
		p.L(32, 23, 32, 36, 1, "steel", -0.35, false)
		p.PM([23, 28, 30, 30, 29, 33, 24, 32], "coat", -0.45, false)
		p.spark(27, 31, 3, "red")
		p.spark(37, 31, 3, "red")
		p.P([25, 38, 39, 38, 37, 48, 27, 48], "red", 0.3, false)
		for x in [27, 30, 34, 37]:
			p.L(x, 37, x, 49, 1.6, "steel", -0.3, false)
		p.EM(23.5, 25.5, 1, 1, "gold", 0.2, false)
		p.PM([20, 14, 12, 10, 9, 0, 16, 5, 25, 9], "bone", -0.1))

	_portrait("barao", "red", func() -> void:
		p.PM([2, 60, 0, 34, 6, 42, 7, 24, 13, 36, 17, 24, 22, 44], "red", 0.1, false)
		p.PM([5, 60, 5, 46, 9, 38, 12, 46, 17, 38, 20, 52], "gold", 0.15, false)
		p.P([4, 66, 12, 50, 32, 45, 52, 50, 60, 66], "coat", -0.08)
		_collar("red", -0.12)
		p.P([27, 49, 37, 49, 34, 66, 30, 66], "cloth", 0.08)
		p.PM([32, 53, 25, 50, 25, 57], "gold")
		p.PM([22, 20, 10, 14, 5, -1, 14, 7, 27, 11], "coat", 0.1)
		p.PM([10, 14, 5, -1, 11, 5, 15, 13], "gold", 0.05, false)
		p.P([20, 18, 32, 10, 44, 18, 43, 35, 32, 51, 21, 35], "red", 0.04)
		p.P([20, 19, 32, 10, 44, 19, 38, 19, 32, 26, 26, 19], "coat", -0.2)
		p.PM([22, 24, 30, 29, 29, 32, 23, 29], "coat", -0.4, false)
		p.spark(27, 30, 3, "gold")
		p.spark(37, 30, 3, "gold")
		p.P([22, 37, 27, 35, 32, 37, 37, 35, 42, 37, 37, 39, 32, 38, 27, 39], "coat", -0.3, false)
		p.P([25, 40, 39, 40, 32, 45], "bone", 0.2)
		p.L(29, 41, 29, 43, 1, "coat", -0.4, false)
		p.L(35, 41, 35, 43, 1, "coat", -0.4, false)
		p.P([30, 46, 34, 46, 32, 55], "coat", -0.2)
		_cracks("gold", [[24, 33, 26, 37], [40, 32, 38, 36], [32, 28, 31, 33]]))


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
	draw.call()
	p.rim(ramp)
	var figure := p.img
	p.begin(64, 74, hash(id))
	p.rays(32, 36, ramp, 14)
	p.halo(32, 36, 27, ramp)
	p.img.blend_rect(figure, Rect2i(Vector2i.ZERO, figure.get_size()), Vector2i.ZERO)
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
