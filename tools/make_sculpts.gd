extends SceneTree
## Esculpe personagens, cartas e ícones em 3D e converte em pixel art.
## Precisa de placa de vídeo (sem --headless):
## godot --path . --windowed --script res://tools/make_sculpts.gd [-- só estes ids]

const Painter := preload("res://tools/pixel_painter.gd")
const ART := "res://assets/art/"
const SS := 4
const MATS: Array[String] = ["bone", "skin", "leather", "coat", "red", "green", "purple", "steel", "gold",
	"cyan", "elf", "cloth", "wood", "night"]
const FIRES := {20: "red", 21: "gold", 22: "cyan", 23: "green", 24: "purple"}
const PORTRAITS := {
	"pistoleiro": [1, "red"], "elfo": [2, "green"], "esqueleto": [3, "cyan"], "bruxo": [4, "purple"],
	"coveiro": [5, "gold"], "bandoleiro": [6, "red"], "viuva": [7, "purple"], "oco": [8, "green"],
	"xerife": [9, "steel"], "madre": [10, "red"], "carrasco": [11, "gold"], "barao": [12, "red"],
}
const CARDS := {
	"revolver": [21, "gold"], "prata": [22, "gold"], "espingarda": [23, "gold"], "costas": [24, "gold"],
	"rifle": [25, "gold"], "ultima": [26, "gold"], "olhado": [27, "green"], "febre": [28, "green"],
	"sangue": [29, "green"], "sanguessuga": [30, "green"], "coro": [31, "green"], "contrato": [32, "green"],
	"poncho": [33, "purple"], "caixao": [34, "purple"], "viuva": [35, "purple"], "veu": [36, "purple"],
	"rosario": [37, "purple"], "cova": [38, "purple"],
}
const RELICS := {"dado": 41, "ferradura": 42, "frasco": 43, "dente": 44, "estrela": 45, "vela": 46, "mortalha": 47}
const SMALL := {"chumbo": [51, 1.75], "praga": [52, 1.75], "sudario": [53, 1.8], "caveira": [54, 1.12]}

var p := Painter.new()
var view := SubViewport.new()
var rect := ColorRect.new()
var mat := ShaderMaterial.new()
var source := ""
var only: PackedStringArray


func _initialize() -> void:
	only = OS.get_cmdline_user_args()
	source = FileAccess.get_file_as_string("res://tools/sculpt_lib.txt") + FileAccess.get_file_as_string("res://tools/sculpt_figures.txt")
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	rect.material = mat
	view.add_child(rect)
	root.add_child(view)
	_run()


func _run() -> void:
	await process_frame
	for id: String in PORTRAITS:
		if _skip(id):
			continue
		_choose(PORTRAITS[id][0], 2.3, Vector2(0.0, -0.3), 1.4)
		for k in [1, 2]:
			var figure := await _render(64, 64, k, PORTRAITS[id][1])
			p.begin(64, 64, hash(id), k)
			p.dusk(PORTRAITS[id][1])
			_finish(figure, PORTRAITS[id][1])
			p.save(ART + "portraits/%s%s.png" % [id, "_big" if k == 2 else ""])
	for id: String in CARDS:
		if _skip(id):
			continue
		_choose(CARDS[id][0], 2.5, Vector2.ZERO, 0.6)
		var figure := await _render(64, 74, 1, CARDS[id][1])
		p.begin(64, 74, hash(id))
		p.rays(32, 36, CARDS[id][1], 14)
		p.halo(32, 36, 26, CARDS[id][1])
		_finish(figure, CARDS[id][1])
		p.save(ART + "cards/%s.png" % id)
	for id: String in RELICS:
		if _skip(id):
			continue
		_choose(RELICS[id], 1.95, Vector2.ZERO, -1.0)
		await _icon(id, 32)
	for id: String in SMALL:
		if _skip(id):
			continue
		_choose(SMALL[id][0], SMALL[id][1], Vector2.ZERO, 0.0)
		await _icon(id, 16)
	print("Esculturas prontas.")
	quit()


func _skip(id: String) -> bool:
	return not only.is_empty() and not only.has(id)


func _icon(id: String, size: int) -> void:
	var figure := await _render(size, size, 1, "")
	p.begin(size, size)
	p.img.blend_rect(figure, Rect2i(0, 0, size, size), Vector2i.ZERO)
	p.save(ART + "icons/%s.png" % id)


func _choose(who: int, half: float, center: Vector2, low: float) -> void:
	var sh := Shader.new()
	sh.code = source.replace("//DEFINE", "#define WHO %d" % who)
	mat.shader = sh
	mat.set_shader_parameter("half_h", half)
	mat.set_shader_parameter("center", center)
	mat.set_shader_parameter("low", low)


## Figura sobre o fundo, com fagulhas na frente.
func _finish(figure: Image, ramp: String) -> void:
	p.img.blend_rect(figure, Rect2i(Vector2i.ZERO, figure.get_size()), Vector2i.ZERO)
	for i in 14:
		var x := p.rng.randi_range(1, p.w - 2)
		var y := p.rng.randi_range(2, p.h - 3)
		p.dot(x, y, p.col("gold" if i % 3 else ramp, 4 if i % 2 else 3))


## Reduz a imagem grande: material da maioria, luz média, contornos e brilho.
func _render(w: int, h: int, k: int, rim: String) -> Image:
	var ow := w * k
	var oh := h * k
	view.size = Vector2i(ow, oh) * SS
	rect.size = view.size
	mat.set_shader_parameter("aspect", float(w) / h)
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	await process_frame
	await RenderingServer.frame_post_draw
	var shot := view.get_texture().get_image()
	shot.convert(Image.FORMAT_RGB8)
	var raw := shot.get_data()
	var code := PackedInt32Array()
	var light := PackedFloat32Array()
	var depth := PackedFloat32Array()
	code.resize(ow * oh)
	light.resize(ow * oh)
	depth.resize(ow * oh)
	for y in oh:
		for x in ow:
			var votes := {}
			var sum := {}
			var far := {}
			var empty := 0
			for sy in SS:
				for sx in SS:
					var i := ((y * SS + sy) * ow * SS + x * SS + sx) * 3
					var c := raw[i]
					if c == 255:
						empty += 1
						continue
					# Brasas e contraluz pesam mais: são finos e não podem sumir.
					var weight := 3 if (c & 31) >= 20 else (2 if c >= 32 else 1)
					votes[c] = int(votes.get(c, 0)) + weight
					sum[c] = float(sum.get(c, 0.0)) + raw[i + 1] / 255.0 * weight
					far[c] = float(far.get(c, 0.0)) + raw[i + 2] / 255.0 * 9.0 * weight
			var at := y * ow + x
			if empty * 2 > SS * SS:
				code[at] = -1
				depth[at] = 99.0
				continue
			var best := -1
			for c: int in votes:
				if best < 0 or votes[c] > votes[best]:
					best = c
			code[at] = best
			light[at] = sum[best] / votes[best]
			depth[at] = far[best] / votes[best]

	var img := Image.create_empty(ow, oh, false, Image.FORMAT_RGBA8)
	var small := mini(w, h) <= 16
	for y in oh:
		for x in ow:
			var at := y * ow + x
			var c := code[at]
			var nearest := 99.0
			for q: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
				var nx := x + q.x
				var ny := y + q.y
				if nx >= 0 and ny >= 0 and nx < ow and ny < oh:
					nearest = minf(nearest, depth[ny * ow + nx])
			if c < 0:
				if nearest < 90.0:
					img.set_pixel(x, y, Painter.INK)
				continue
			var m := c & 31
			var flag := c >> 5
			if FIRES.has(m):
				img.set_pixel(x, y, p.col(FIRES[m], 4 if light[at] > 0.55 else 3))
				continue
			if m == 15:
				img.set_pixel(x, y, Painter.INK)
				continue
			var lv := roundi(light[at] * 5.2 - 0.6 + p.dith(x, y) * 0.35)
			var ramp := MATS[m]
			if depth[at] - nearest > (0.5 if small else 0.28):
				lv -= 2
				flag = 0
			if flag == 1 and not small:
				ramp = "gold"
				lv = 4 if light[at] > 0.3 else 3
			elif flag == 2 and rim != "":
				ramp = rim
				lv = 3
			img.set_pixel(x, y, Painter.INK if lv < 0 else p.col(ramp, lv))
	if w > 32:
		_bloom(img, code, ow, oh, k)
	return img


## Luz das brasas derramada em volta, pontilhada.
func _bloom(img: Image, code: PackedInt32Array, ow: int, oh: int, k: int) -> void:
	var r := 3 * k + 1
	for y in oh:
		for x in ow:
			var here := code[y * ow + x]
			if here >= 0 and FIRES.has(here & 31):
				continue
			var best := 99.0
			var fire := 0
			for dy in range(-r, r + 1):
				for dx in range(-r, r + 1):
					var nx := x + dx
					var ny := y + dy
					if nx < 0 or ny < 0 or nx >= ow or ny >= oh:
						continue
					var c := code[ny * ow + nx]
					if c >= 0 and FIRES.has(c & 31):
						var d := sqrt(dx * dx + dy * dy) / r
						if d < best:
							best = d
							fire = c & 31
			if best <= 1.0 and best + p.dith(x, y) * 0.8 < 0.45:
				var glow := p.col(FIRES[fire], 2)
				var old := img.get_pixel(x, y)
				img.set_pixel(x, y, Color(maxf(old.r, glow.r), maxf(old.g, glow.g), maxf(old.b, glow.b), 1.0))
