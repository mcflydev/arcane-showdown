extends SceneTree
## Produz as ilustrações do jogo: esculpe em 3D (sculpt_*.txt) e passa a tinta (ink.gdshader).
## Precisa de placa de vídeo, então roda sem --headless:
## godot --path . --script res://tools/paint_art.gd [-- só estes ids]

const ART := "res://assets/art/"
const TILE := 512
const VIOLET := Color("7a52d6")
const CYAN := Color("6fa9a6")
const WINE := Color("9a3346")
const BRASS := Color("a5814f")

## número da escultura, luz de contorno, névoa, lua (x, y, raio), runas
const PORTRAITS := {
	"elfo": [2, CYAN, Color("4d5c66"), Vector3(-0.62, -0.42, 0.13), Vector4(0.14, 0.16, 0.13, 0.1)],
	"esqueleto": [3, CYAN, Color("5a5468"), Vector3(0.62, -0.38, 0.15), Vector4(0.12, -0.30, 0.10, 0.15)],
	"bruxo": [4, VIOLET, Color("62486f"), Vector3(-0.60, -0.45, 0.12), Vector4(-0.50, 0.66, 0.13, 0.0)],
	"coveiro": [5, BRASS, Color("5f5560"), Vector3(-0.62, -0.36, 0.13), Vector4(0.08, 0.22, 0.09, 0.0)],
	"bandoleiro": [6, WINE, Color("6a4a55"), Vector3(0.60, -0.42, 0.15), Vector4(-0.55, 0.66, 0.11, 0.2)],
	"viuva": [7, VIOLET, Color("5e4a6c"), Vector3(0.64, -0.40, 0.14), Vector4(0, 0, 0, 0)],
	"oco": [8, CYAN, Color("4c5a5e"), Vector3(-0.66, -0.30, 0.12), Vector4(0.02, -0.30, 0.10, 0.05)],
	"xerife": [9, WINE, Color("5c5564"), Vector3(0.62, -0.42, 0.15), Vector4(0, 0, 0, 0)],
	"madre": [10, WINE, Color("66475a"), Vector3(0.0, -0.45, 0.30), Vector4(-0.42, 0.62, 0.14, 0.1)],
	"carrasco": [11, WINE, Color("5d5260"), Vector3(-0.62, -0.38, 0.14), Vector4(0.06, -0.26, 0.08, 0.0)],
	"barao": [12, WINE, Color("74414f"), Vector3(0.0, -0.40, 0.34), Vector4(-0.52, 0.64, 0.12, 0.0)],
}
const SUIT_INKS: Array[Color] = [Color("b06f10"), Color("b3173c"), Color("5a2fc0")]
const CARDS := {
	"revolver": [21, 0], "prata": [22, 0], "espingarda": [23, 0], "costas": [24, 0], "rifle": [25, 0], "ultima": [26, 0],
	"gatling": [71, 0], "dinamite": [72, 0], "prego": [73, 0], "espora": [74, 0],
	"olhado": [27, 1], "febre": [28, 1], "sangue": [29, 1], "sanguessuga": [30, 1], "coro": [31, 1], "contrato": [32, 1],
	"cascavel": [75, 1], "boneca": [76, 1], "corvo": [77, 1], "caldeirao": [78, 1],
	"poncho": [33, 2], "caixao": [34, 2], "viuva": [35, 2], "veu": [36, 2], "rosario": [37, 2], "cova": [38, 2],
	"coroa": [79, 2], "ampulheta": [80, 2], "mariposa": [81, 2], "corrente": [82, 2],
}
const CARD := Vector2i(288, 400)
## nome: [peça em trim.gdshader, tamanho, tinta]
const TRIMS := {
	"painel": [0, Vector2i(192, 192)], "tarja": [13, Vector2i(160, 96)], "jornal": [6, Vector2i(420, 300)],
	"botao": [1, Vector2i(360, 56)], "botao_aceso": [2, Vector2i(360, 56)],
	"botao_preso": [3, Vector2i(360, 56)], "botao_apagado": [4, Vector2i(360, 56)],
	"foco": [5, Vector2i(200, 60)], "vaga": [10, Vector2i(288, 400)], "traco": [12, Vector2i(512, 18)],
	"verso": [8, Vector2i(288, 400), Color("5b3f7a")], "fumaca": [14, Vector2i(128, 128)],
	"mini_chumbo": [9, Vector2i(92, 128), Color("f5a524")], "mini_praga": [9, Vector2i(92, 128), Color("ea2c58")],
	"mini_sudario": [9, Vector2i(92, 128), Color("8a55ff")],
}
const STAMPS := {"chumbo": 20, "praga": 21, "sudario": 22, "caveira": 23, "cinza": 24, "fogueira": 25, "mira": 26, "astro": 27}
const RELICS := {"dado": 41, "ferradura": 42, "frasco": 43, "dente": 44, "estrela": 45, "vela": 46, "mortalha": 47,
	"luva": 55, "relogio": 56, "pena": 57, "anel": 58, "chave": 59, "bolsa": 60, "coracao": 61,
	"uisque": 62, "agua": 63, "polvora": 64, "espelho": 65, "manga": 66, "sal": 67, "obolo": 68, "forja": 69}
## Enfeites soltos do mapa, esculpidos com as peças dos cenários.
const PROPS := {"arvore": 81, "tumulos": 82, "casa": 83, "igreja": 84, "cranio": 85}

## número, névoa, lua (x, y, raio), direção da luz
const SCENES := {
	"rua": [61, Color("77596f"), Vector3(-0.30, -0.42, 0.20), Vector3(-0.35, 0.75, 0.45)],
	"cemiterio": [62, Color("5c5d74"), Vector3(0.55, -0.55, 0.17), Vector3(0.5, 0.8, 0.4)],
	"mina": [63, Color("40565c"), Vector3(0, 0, 0), Vector3(-0.5, 0.7, 0.6), 0.75, Vector4(-0.45, -0.25, 1.1, 0.7)],
	"floresta": [64, Color("4f6168"), Vector3(-0.45, -0.50, 0.16), Vector3(-0.5, 0.8, 0.3)],
	"fogueira": [65, Color("5b5064"), Vector3(0.80, -0.62, 0.13), Vector3(0.35, 0.45, 0.65), 0.3, Vector4(0.0, 0.42, 0.9, 1.0)],
	"igreja": [66, Color("574569"), Vector3(0, 0, 0), Vector3(0.1, 0.8, 0.5), 0.7, Vector4(-1.1, 0.45, 0.8, 0.9)],
	"forca": [67, Color("7a5566"), Vector3(0.05, -0.30, 0.30), Vector3(-0.5, 0.7, 0.5)],
	"saloon": [68, Color("4d3c50"), Vector3(0, 0, 0), Vector3(0.1, 0.8, 0.55), 0.55, Vector4(0.0, -0.1, 1.0, 0.9)],
	"mesa": [69, Color("5b4a5c"), Vector3(0, 0, 0), Vector3(-0.5, 0.75, -0.25)],
	"mercador": [70, Color("6f5670"), Vector3(-0.55, -0.45, 0.17), Vector3(-0.4, 0.7, 0.6), 0.3, Vector4(0.0, 0.1, 0.8, 0.8)],
	"trilha": [71, Color("6a5266"), Vector3(0, 0, 0), Vector3(-0.55, 0.75, 0.35), 0.35, Vector4(0.0, 0.0, 1.6, 0.8)],
}

var view := SubViewport.new()
var rect := ColorRect.new()
var only: PackedStringArray
var ink: Shader
var parts := {}


func _initialize() -> void:
	only = OS.get_cmdline_user_args()
	ink = load("res://tools/ink.gdshader")
	for id: String in ["lib", "figures", "scenes", "out"]:
		parts[id] = FileAccess.get_file_as_string("res://tools/sculpt_%s.txt" % id)
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	view.transparent_bg = true
	view.add_child(rect)
	root.add_child(view)
	_run()


func _run() -> void:
	await process_frame
	for id: String in ["pistoleiro"] + PORTRAITS.keys():
		if _wanted(id) and _original(id):
			continue
		if _wanted(id):
			var spec: Array = PORTRAITS[id]
			var img := await _figure(spec[0], Vector2i(1280, 1280), 2.75, Vector2(0.0, -0.13), 1.2,
				{"mode": 0, "accent": spec[1], "fog": spec[2], "moon": spec[3], "rune_a": spec[4], "seed": float(spec[0])},
				{"key_dir": Vector3(-0.95, 0.5, 0.42), "shade_floor": 0.22, "fill": 0.10})
			_save(img, "portraits/" + id, Vector2i(640, 640))
	if _wanted("ui"):
		await _trims()
	for id: String in CARDS:
		if _wanted("c_" + id):
			var img := await _figure(CARDS[id][0], Vector2i(832, 992), 2.75, Vector2.ZERO, 0.6,
				{"mode": 1, "accent": SUIT_INKS[CARDS[id][1]], "seed": float(CARDS[id][0])})
			img.resize(472, 562, Image.INTERPOLATE_LANCZOS)
			for bonus in 3:
				_save(await _card(id, bonus, ImageTexture.create_from_image(img)), "cards/%s_%d" % [id, bonus], CARD)
	for id: String in RELICS:
		if _wanted("r_" + id):
			var img := await _figure(RELICS[id], Vector2i(640, 640), 2.15, Vector2.ZERO, -1.0,
				{"mode": 2, "accent": VIOLET, "seed": float(RELICS[id])})
			_save(img, "icons/" + id, Vector2i(160, 160))
	for id: String in PROPS:
		if _wanted("p_" + id):
			var img := await _figure(PROPS[id], Vector2i(640, 640), 2.3, Vector2.ZERO, -3.0,
				{"mode": 2, "accent": WINE, "seed": float(PROPS[id])}, {}, "scenes")
			_save(img, "map/" + id, Vector2i(256, 256))
	if _wanted("r_tambor"):
		var drum := await _figure(48, Vector2i(1024, 1024), 2.15, Vector2.ZERO, 0.0, {"mode": 2, "accent": Color("4a4450"), "seed": 5.0})
		_save(drum, "ui/tambor", Vector2i(320, 320))
	for id: String in SCENES:
		if _wanted("s_" + id):
			await _scene(id)
	print("Arte pronta.")
	quit()


func _wanted(id: String) -> bool:
	return only.is_empty() or only.has(id)


func _save(img: Image, path: String, to: Vector2i) -> void:
	img.fix_alpha_edges()
	img.resize(to.x, to.y, Image.INTERPOLATE_LANCZOS)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ART + path).get_base_dir())
	img.save_webp(ART + path + ".webp", true, 0.94)


func _figure(who: int, size: Vector2i, half: float, center: Vector2, low: float, look: Dictionary, light := {}, from := "figures") -> Image:
	var code: String = (parts["lib"] + parts[from] + parts["out"]).replace("//DEFINE", "#define WHO %d" % who)
	var maps := await _sculpt(code, size, ({"half_h": half, "center": center, "low": low} as Dictionary).merged(light))
	return await _ink(maps, size, look)


## Retrato vindo de uma ilustração pronta, tools/original/<id>.webp, .png ou .jpg:
## quadrada, com aro redondo e fundo preto. O preto fora do aro vira transparência.
func _original(id: String) -> bool:
	var path := ""
	for ext: String in ["webp", "png", "jpg"]:
		if FileAccess.file_exists("res://tools/original/%s.%s" % [id, ext]):
			path = ProjectSettings.globalize_path("res://tools/original/%s.%s" % [id, ext])
	if path == "":
		return false
	var img := Image.load_from_file(path)
	img.convert(Image.FORMAT_RGBA8)
	img.resize(1254, 1254, Image.INTERPOLATE_LANCZOS)
	_close_up(img, id)
	var outside := _outside(img)
	for y in img.get_height():
		for x in img.get_width():
			if Vector2(x - 625, y - 629).length() < 580.0:
				continue
			var c := img.get_pixel(x, y)
			var ink := smoothstep(0.05, 0.20, maxf(c.r, maxf(c.g, c.b)))
			c.a = lerpf(1.0, ink, smoothstep(0.3, 0.7, outside.get_pixel(x, y).r))
			img.set_pixel(x, y, c)
	_save(img, "portraits/" + id, Vector2i(640, 640))
	return true


## Marca o preto de fora: entra pelas bordas e para no contorno do desenho, sem passar
## por frestas pequenas. Assim as roupas escuras que saem do aro continuam inteiras.
func _outside(img: Image) -> Image:
	const N := 418
	const GAP := 2
	var small := img.duplicate() as Image
	small.resize(N, N, Image.INTERPOLATE_LANCZOS)
	var wall := PackedByteArray()
	wall.resize(N * N)
	for y in N:
		for x in N:
			var c := small.get_pixel(x, y)
			var inside := Vector2(x - N * 0.4985, y - N * 0.5016).length() < N * 0.467
			if inside or maxf(c.r, maxf(c.g, c.b)) > 0.075:
				for v in range(maxi(y - GAP, 0), mini(y + GAP, N - 1) + 1):
					for u in range(maxi(x - GAP, 0), mini(x + GAP, N - 1) + 1):
						wall[v * N + u] = 1
	var open: Array[int] = []
	for n in N:
		open.append_array([n, n * N, n * N + N - 1])
	var seen := PackedByteArray()
	seen.resize(N * N)
	while not open.is_empty():
		var at: int = open.pop_back()
		if seen[at] or wall[at]:
			continue
		seen[at] = 1
		var x := at % N
		if x > 0:
			open.append(at - 1)
		if x < N - 1:
			open.append(at + 1)
		if at >= N:
			open.append(at - N)
		if at < N * (N - 1):
			open.append(at + N)
	var mask := Image.create_empty(N, N, false, Image.FORMAT_RGBA8)
	mask.fill(Color.BLACK)
	for at in N * N:
		if seen[at]:
			mask.fill_rect(Rect2i(at % N - GAP, at / N - GAP, GAP * 2 + 1, GAP * 2 + 1), Color.WHITE)
	mask.resize(N / 2, N / 2, Image.INTERPOLATE_BILINEAR)
	mask.resize(img.get_width(), img.get_height(), Image.INTERPOLATE_CUBIC)
	return mask


## Centro do rosto em cada ilustração de 1254 px.
const FACES := {
	"pistoleiro": Vector2(711, 440), "elfo": Vector2(715, 430), "esqueleto": Vector2(690, 470),
	"bruxo": Vector2(690, 410), "coveiro": Vector2(740, 410), "bandoleiro": Vector2(750, 450),
	"viuva": Vector2(680, 420), "oco": Vector2(750, 440), "xerife": Vector2(700, 430),
	"madre": Vector2(690, 360), "carrasco": Vector2(690, 340), "barao": Vector2(670, 340),
}


## Versão de perto, para os tamanhos pequenos: o rosto mais claro dentro do mesmo aro.
func _close_up(img: Image, id: String) -> void:
	const SIDE := 400
	const RIM := 0.93
	var middle := Vector2(627, 627)
	var face: Vector2 = FACES[id]
	var reach := minf(340.0, 566.0 - face.distance_to(middle))
	# A cor do aro vem do trecho limpo do original, no alto à direita.
	var metal := Color.BLACK
	for n in 200:
		var spot := img.get_pixelv(Vector2i(middle + Vector2.from_angle(-1.2 + n * 0.004) * (572.0 + n % 14)))
		metal += spot / 200.0
	metal = metal * (0.42 / maxf(metal.get_luminance(), 0.05))
	metal = metal.lerp(Color.from_hsv(metal.h, metal.s * 0.6, 0.42), 0.6)
	var wear := FastNoiseLite.new()
	wear.frequency = 0.09
	var out := Image.create_empty(SIDE, SIDE, false, Image.FORMAT_RGBA8)
	for y in SIDE:
		for x in SIDE:
			var at := (Vector2(x, y) + Vector2(0.5, 0.5)) / SIDE * 2.0 - Vector2.ONE
			var far := at.length()
			var c := Color.BLACK
			if far > 1.0:
				continue
			if far < RIM:
				c = img.get_pixelv(Vector2i(face + at / RIM * reach))
				c = Color(pow(c.r, 0.76), pow(c.g, 0.76), pow(c.b, 0.76)) * 1.12
				c = c.lerp(Color.BLACK, smoothstep(RIM - 0.05, RIM, far))
			else:
				var body := smoothstep(RIM, RIM + 0.012, far) * (1.0 - smoothstep(0.972, 0.985, far))
				c = metal * body * (0.45 if wear.get_noise_2d(x, y) > 0.22 else 1.0)
			c = c.clamp()
			c.a = 1.0 - smoothstep(0.985, 1.0, far)
			out.set_pixel(x, y, c)
	_save(out, "portraits/%s_rosto" % id, Vector2i(320, 320))

## Peças da interface, carimbos e letreiro.
func _trims() -> void:
	for id: String in STAMPS:
		_save(await _trim(STAMPS[id], Vector2i(256, 256), {"seed": float(STAMPS[id])}), "icons/" + id, Vector2i(128, 128))
	for id: String in TRIMS:
		var spec: Array = TRIMS[id]
		var look := {"seed": float(spec[0]) + 2.0}
		if spec.size() > 2:
			look["tint"] = spec[2]
		var img := await _trim(spec[0], spec[1], look)
		if id.begins_with("mini_"):
			var stamp := await _trim(STAMPS[id.trim_prefix("mini_")], Vector2i(128, 128), {"seed": 3.0})
			stamp.resize(68, 68, Image.INTERPOLATE_LANCZOS)
			_tint(stamp, Color("fff1d0"))
			img.blend_rect(stamp, Rect2i(0, 0, 68, 68), Vector2i(12, 30))
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ART + "ui"))
		img.save_png(ART + "ui/%s.png" % id)
	var type := Control.new()
	_write(type, "Arcane", 250, Rect2(10, -12, 1080, 280), Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	_write(type, "Showdown", 250, Rect2(90, 178, 1080, 280), Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	var words := await _stage(type, Vector2i(1100, 470))
	var logo := await _trim(40, Vector2i(1100, 470), {"art": ImageTexture.create_from_image(words), "seed": 4.0})
	_save(logo, "ui/letreiro", Vector2i(1100, 470))


func _tint(img: Image, color: Color) -> void:
	for y in img.get_height():
		for x in img.get_width():
			img.set_pixel(x, y, Color(color, img.get_pixel(x, y).a))


func _trim(kind: int, size: Vector2i, look: Dictionary) -> Image:
	var mat := ShaderMaterial.new()
	mat.shader = load("res://tools/trim.gdshader")
	mat.set_shader_parameter("kind", kind)
	mat.set_shader_parameter("size", Vector2(size))
	for key: String in look:
		mat.set_shader_parameter(key, look[key])
	rect.material = mat
	var img := await _shoot(size)
	img.convert(Image.FORMAT_RGBA8)
	return img


## Fotografa uma composição de nós comuns.
func _stage(node: Control, size: Vector2i) -> Image:
	rect.visible = false
	view.add_child(node)
	var img := await _shoot(size)
	img.convert(Image.FORMAT_RGBA8)
	view.remove_child(node)
	node.free()
	rect.visible = true
	return img


func _write(into: Control, text: String, size: int, box: Rect2, color: Color, side := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	var font := FontFile.new()
	font.load_dynamic_font("res://assets/fonts/PirataOne-Regular.ttf")
	while font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > box.size.x:
		size -= 1
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = side
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.position = box.position
	l.size = box.size
	into.add_child(l)


func _place(into: Control, img: Image, box: Rect2, color := Color.WHITE) -> void:
	var t := TextureRect.new()
	img.generate_mipmaps()
	t.texture = ImageTexture.create_from_image(img)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.position = box.position
	t.size = box.size
	t.modulate = color
	into.add_child(t)


## Carta pronta. O naipe aparece quatro vezes: cor da moldura, selo grande, faixa e nome escrito.
func _card(id: String, bonus: int, art: Texture2D) -> Image:
	var suit: int = CARDS[id][1]
	var suit_id: String = ["chumbo", "praga", "sudario"][suit]
	var tint: Color = SUIT_INKS[suit]
	var dark := Color("16110f")
	var pale := Color("fff1d0")
	var paper := await _trim(7, CARD, {"seed": float(CARDS[id][0])})
	var badge := await _trim(11, Vector2i(64, 64), {"seed": 2.0})
	var stamp := await _trim(STAMPS[suit_id], Vector2i(256, 256), {"seed": 3.0})
	var skull := await _trim(STAMPS["caveira"], Vector2i(128, 128), {"seed": 3.0})
	var page := Control.new()
	_place(page, paper, Rect2(Vector2.ZERO, CARD))
	# A tinta do naipe molha o papel sem apagar a textura.
	var wash := paper.duplicate() as Image
	for y in wash.get_height():
		for x in wash.get_width():
			var c := wash.get_pixel(x, y)
			wash.set_pixel(x, y, Color(tint * (0.45 + 0.85 * c.get_luminance()), c.a))
	_place(page, wash, Rect2(Vector2.ZERO, CARD))
	_block(page, Rect2(22, 22, 244, 270), dark)
	_place(page, art.get_image(), Rect2(27, 27, 234, 260))
	_block(page, Rect2(14, 292, 260, 46), dark)
	_block(page, Rect2(14, 338, 260, 46), Color("d8c49a"))
	_place(page, badge, Rect2(6, 6, 74, 74))
	_write(page, str(CardDB.val(id, "cal") + bonus), 54, Rect2(6, 4, 74, 74), Color("b3173c") if bonus > 0 else dark)
	# Selo do naipe: disco cheio, bem maior que o do calibre.
	_disc(page, Vector2(228, 60), 50, dark)
	_disc(page, Vector2(228, 60), 45, pale)
	_disc(page, Vector2(228, 60), 41, tint)
	_place(page, stamp, Rect2(195, 27, 66, 66), pale)
	_write(page, CardDB.title(id), 32, Rect2(20, 294, 248, 42), pale)
	_write(page, CardDB.SUIT_NAMES[suit], 33, Rect2(24, 340, 130, 42), tint.darkened(0.38 if suit == 0 else 0.1), HORIZONTAL_ALIGNMENT_LEFT)
	var dmg := CardDB.val(id, "dmg")
	for i in dmg:
		_place(page, skull.duplicate() as Image, Rect2(268 - (dmg - i) * 34, 345, 32, 32), Color("8a1230"))
	return await _stage(page, CARD)


func _block(into: Control, box: Rect2, color: Color) -> void:
	var r := ColorRect.new()
	r.color = color
	r.position = box.position
	r.size = box.size
	into.add_child(r)


func _disc(into: Control, at: Vector2, radius: float, color: Color) -> void:
	var p := Panel.new()
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(int(radius))
	s.corner_detail = 24
	p.add_theme_stylebox_override("panel", s)
	p.position = at - Vector2(radius, radius)
	p.size = Vector2(radius, radius) * 2
	into.add_child(p)


## Cenário: a pintura e um mapa com profundidade (R) e luzes acesas (G).
func _scene(id: String) -> void:
	var spec: Array = SCENES[id]
	var size := Vector2i(2560, 1440)
	var code: String = (parts["lib"] + parts["scenes"] + parts["out"]).replace("//DEFINE", "#define WHO %d" % spec[0])
	var maps := await _sculpt(code, size, {"key_dir": spec[3], "shade_floor": spec[4] if spec.size() > 4 else 0.18})
	var img := await _ink(maps, size, {"mode": 4 if id == "mesa" else 3, "accent": VIOLET, "fog": spec[1],
		"moon": spec[2], "seed": float(spec[0]), "lamp": spec[5] if spec.size() > 5 else Vector4.ZERO})
	if id == "mesa":
		_save(img, "scene/mesa", Vector2i(1920, 1080))
		return
	img.resize(1920, 1080, Image.INTERPOLATE_LANCZOS)
	img.convert(Image.FORMAT_RGB8)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ART + "scene"))
	img.save_webp(ART + "scene/%s.webp" % id, true, 0.93)
	var map := maps[0].get_image()
	map.resize(640, 360, Image.INTERPOLATE_NEAREST)
	for y in 360:
		for x in 640:
			var c := map.get_pixel(x, y)
			var fire := c.r8 >= 20 and c.r8 < 25
			map.set_pixel(x, y, Color(c.b, 1.0 if fire else 0.0, 0.0))
	map.resize(160, 90, Image.INTERPOLATE_LANCZOS)
	map.resize(480, 270, Image.INTERPOLATE_CUBIC)
	map.save_png(ART + "scene/%s_mapa.png" % id)


## Escultura em ladrilhos, para não prender a placa de vídeo num quadro só.
func _sculpt(code: String, size: Vector2i, values: Dictionary) -> Array[ImageTexture]:
	var sh := Shader.new()
	sh.code = code
	var mat := ShaderMaterial.new()
	mat.shader = sh
	for key: String in values:
		mat.set_shader_parameter(key, values[key])
	mat.set_shader_parameter("aspect", float(size.x) / size.y)
	rect.material = mat
	var out: Array[ImageTexture] = []
	for layer in 2:
		mat.set_shader_parameter("layer", layer)
		var whole := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGB8)
		for y in range(0, size.y, TILE):
			for x in range(0, size.x, TILE):
				var part := Vector2i(mini(TILE, size.x - x), mini(TILE, size.y - y))
				mat.set_shader_parameter("tile", Vector4(float(x) / size.x, float(y) / size.y,
					float(part.x) / size.x, float(part.y) / size.y))
				var shot := await _shoot(part)
				shot.convert(Image.FORMAT_RGB8)
				whole.blit_rect(shot, Rect2i(Vector2i.ZERO, part), Vector2i(x, y))
		out.append(ImageTexture.create_from_image(whole))
	return out


func _ink(maps: Array[ImageTexture], size: Vector2i, look: Dictionary) -> Image:
	var mat := ShaderMaterial.new()
	mat.shader = ink
	mat.set_shader_parameter("ga", maps[0])
	mat.set_shader_parameter("gb", maps[1])
	mat.set_shader_parameter("size", Vector2(size))
	for key: String in look:
		mat.set_shader_parameter(key, look[key])
	rect.material = mat
	var img := await _shoot(size)
	img.convert(Image.FORMAT_RGBA8)
	return img


func _shoot(size: Vector2i) -> Image:
	view.size = size
	rect.size = size
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	await process_frame
	await RenderingServer.frame_post_draw
	return view.get_texture().get_image()
