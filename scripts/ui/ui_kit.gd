class_name UIKit
## Cores, letras, molduras e peças compartilhadas. A tela tem 1280x720 unidades.
## Cor com sentido: violeta = arcano, ciano = almas e vitória, vinho = sangue e perda, latão = destaque.

const BONE := Color("e2d5ba")
const MUTED := Color("ab9e8b")
const BRASS := Color("cfab72")
const BLOOD := Color("d2566a")
const ARCANE := Color("b49af0")
const SOUL := Color("93cdc6")
const INK := Color("1a1413")
const ART := "res://assets/art/"
const TITLE_FONT := preload("res://assets/fonts/PirataOne-Regular.ttf")

static var BODY_FONT := _plain_digits(preload("res://assets/fonts/IMFellEnglish-Regular.ttf"))
static var NOTE_FONT := _plain_digits(preload("res://assets/fonts/IMFellEnglish-Italic.ttf"))

## Tamanhos de texto: NOTE é o único em itálico; de TITLE para cima, letra gótica.
const NOTE := 0
const BODY := 1
const TITLE := 2
const SHOUT := 3
const SIZES: Array[int] = [20, 21, 42, 78]


## Na letra de texto o "1" antigo parece um "i". Em memória, refaço o índice de letras (cmap)
## sem os algarismos, e a letra de título assume os números. O arquivo da fonte fica intacto.
static func _plain_digits(source: FontFile) -> FontFile:
	var d := source.data.duplicate()
	var u16 := func(at: int) -> int: return d[at] << 8 | d[at + 1]
	var u32 := func(at: int) -> int: return d[at] << 24 | d[at + 1] << 16 | d[at + 2] << 8 | d[at + 3]
	var entry := 12
	while d.slice(entry, entry + 4).get_string_from_ascii() != "cmap":
		entry += 16
	var cmap: int = u32.call(entry + 8)
	var glyphs := {}
	for n in u16.call(cmap + 2):
		var sub: int = cmap + u32.call(cmap + 4 + n * 8 + 4)
		if u16.call(sub) != 4:
			continue
		var segs: int = u16.call(sub + 6) / 2
		for s in segs:
			var last: int = u16.call(sub + 14 + s * 2)
			var first: int = u16.call(sub + 16 + segs * 2 + s * 2)
			var delta: int = u16.call(sub + 16 + segs * 4 + s * 2)
			var range_at: int = sub + 16 + segs * 6 + s * 2
			var hop: int = u16.call(range_at)
			for code in range(first, last + 1):
				if code >= 48 and code <= 57 or code == 0xFFFF:
					continue
				var glyph := code
				if hop > 0:
					glyph = u16.call(range_at + hop + (code - first) * 2)
				if glyph > 0 or hop == 0:
					glyphs[code] = (glyph + delta) & 0xFFFF
	var codes := glyphs.keys()
	codes.sort()
	var table := StreamPeerBuffer.new()
	table.big_endian = true
	for v: int in [0, 1, 3, 10]:
		table.put_u16(v)
	table.put_u32(12)
	table.put_u16(12)
	table.put_u16(0)
	table.put_u32(16 + codes.size() * 12)
	table.put_u32(0)
	table.put_u32(codes.size())
	for code: int in codes:
		table.put_u32(code)
		table.put_u32(code)
		table.put_u32(glyphs[code])
	while d.size() % 4 > 0:
		d.append(0)
	var spot := StreamPeerBuffer.new()
	spot.big_endian = true
	spot.put_u32(d.size())
	spot.put_u32(table.data_array.size())
	for n in 8:
		d[entry + 8 + n] = spot.data_array[n]
	d.append_array(table.data_array)
	var font := FontFile.new()
	font.data = d
	font.fallbacks = [TITLE_FONT]
	return font

static func make_theme() -> Theme:
	var t := Theme.new()
	t.default_font = BODY_FONT
	t.default_font_size = SIZES[BODY]
	t.set_color("font_color", "Label", BONE)
	t.set_color("font_shadow_color", "Label", Color(0.02, 0.015, 0.03, 0.9))
	t.set_constant("shadow_offset_x", "Label", 1)
	t.set_constant("shadow_offset_y", "Label", 2)
	t.set_constant("line_spacing", "Label", 0)
	t.set_font("font", "Button", TITLE_FONT)
	t.set_font_size("font_size", "Button", 26)
	for pair: Array in [["normal", "botao"], ["hover", "botao_aceso"], ["pressed", "botao_preso"],
			["hover_pressed", "botao_preso"], ["disabled", "botao_apagado"]]:
		t.set_stylebox(pair[0], "Button", frame(pair[1], Vector2(60, 20), Vector2(26, 7)))
	var focus := frame("foco", Vector2(30, 20), Vector2(26, 7))
	focus.set_expand_margin_all(5)
	t.set_stylebox("focus", "Button", focus)
	t.set_color("font_color", "Button", BONE)
	t.set_color("font_hover_color", "Button", Color("fbf1dc"))
	t.set_color("font_focus_color", "Button", BONE)
	t.set_color("font_pressed_color", "Button", Color("fbf1dc"))
	t.set_color("font_hover_pressed_color", "Button", Color("fbf1dc"))
	t.set_color("font_disabled_color", "Button", Color("7d7480"))
	t.set_stylebox("panel", "TooltipPanel", frame("tarja", Vector2(20, 20), Vector2(18, 12)))
	var groove := StyleBoxFlat.new()
	groove.bg_color = Color(0.03, 0.025, 0.04, 0.7)
	groove.content_margin_left = 4
	groove.content_margin_right = 4
	t.set_stylebox("scroll", "VScrollBar", groove)
	for pair: Array in [["grabber", "5c5260"], ["grabber_highlight", "93839a"], ["grabber_pressed", "b49af0"]]:
		var grip := StyleBoxFlat.new()
		grip.bg_color = Color(str(pair[1]))
		t.set_stylebox(pair[0], "VScrollBar", grip)
	return t


## Moldura em nove partes: slice = borda que não estica, pad = respiro do conteúdo.
static func frame(id: String, slice: Vector2, pad: Vector2) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load(ART + "ui/%s.png" % id)
	s.texture_margin_left = slice.x
	s.texture_margin_right = slice.x
	s.texture_margin_top = slice.y
	s.texture_margin_bottom = slice.y
	s.content_margin_left = pad.x
	s.content_margin_right = pad.x
	s.content_margin_top = pad.y
	s.content_margin_bottom = pad.y
	return s


static func label(text: String, level := BODY, color := BONE, wrap_width := 0) -> Label:
	var l := Label.new()
	l.text = text
	style(l, level, color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap_width > 0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = wrap_width
	return l


static func style(l: Label, level: int, color: Color) -> void:
	l.add_theme_font_override("font", NOTE_FONT if level == NOTE else (BODY_FONT if level == BODY else TITLE_FONT))
	l.add_theme_font_size_override("font_size", SIZES[level])
	l.add_theme_color_override("font_color", color)
	if level == SHOUT:
		l.add_theme_constant_override("shadow_offset_x", 3)
		l.add_theme_constant_override("shadow_offset_y", 4)


## Texto escuro sobre papel, alinhado como em jornal.
static func print_label(text: String, width: int) -> Label:
	var l := label(text, BODY, INK, width)
	l.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	return l


static func button(text: String, on_press: Callable, width := 240) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 48)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func() -> void: Sfx.play("click"))
	b.pressed.connect(on_press)
	return b


static func image(path: String, box: Vector2, tint := Color.WHITE) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(ART + path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = box
	t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.self_modulate = tint
	return t


static func icon(id: String, side: float, tint := Color.WHITE) -> TextureRect:
	return image("icons/%s.webp" % id, Vector2(side, side), tint)


static func portrait(id: String, side: float) -> TextureRect:
	return image("portraits/%s.webp" % id, Vector2(side, side))


## O rosto de perto, para retratos pequenos.
static func face(id: String, side: float) -> TextureRect:
	return image("portraits/%s_rosto.webp" % id, Vector2(side, side))


## Painel nobre, com filete e estrelas. Precisa de pelo menos 80 de altura.
static func panel(width := 0) -> PanelContainer:
	return _box("painel", Vector2(36, 36), Vector2(30, 24), width)


## Tarja de tinta para blocos pequenos.
static func plate(width := 0) -> PanelContainer:
	return _box("tarja", Vector2(20, 20), Vector2(20, 13), width)


## Folha de jornal, para a história.
static func paper(width := 0) -> PanelContainer:
	return _box("jornal", Vector2(46, 46), Vector2(54, 44), width)


static func _box(id: String, slice: Vector2, pad: Vector2, width: int) -> PanelContainer:
	var box := PanelContainer.new()
	box.custom_minimum_size.x = width
	box.add_theme_stylebox_override("panel", frame(id, slice, pad))
	return box
