extends SceneTree
## Transforma o emblema em vetor (tools/original/icone.svg) no ícone da janela, no ícone
## do executável e na imagem de abertura. Rodar com:
## godot --headless --path . --script res://tools/make_icon.gd

const ART := "res://assets/art/"
const SIZES := [16, 24, 32, 48, 64, 128, 256]


func _init() -> void:
	var svg := FileAccess.get_file_as_string("res://tools/original/icone.svg")
	_draw(svg, 256).save_png(ART + "icon.png")
	_draw(svg, 420).save_png(ART + "abertura.png")
	# Nos tamanhos pequenos o aro some e a caveira ocupa o quadro todo.
	var close := svg.replace('viewBox="0 0 256 256"', 'viewBox="8 26 240 206"')
	var from := close.find('<g id="aro">')
	close = close.erase(from, close.find("</g>", from) + 4 - from)
	var pictures: Array[PackedByteArray] = []
	for side: int in SIZES:
		var img := _draw(close if side <= 32 else svg, side)
		pictures.append(img.save_png_to_buffer() if side == 256 else _bitmap(img))
	var ico := StreamPeerBuffer.new()
	for v: int in [0, 1, SIZES.size()]:
		ico.put_u16(v)
	var at := 6 + 16 * SIZES.size()
	for n in SIZES.size():
		ico.put_u8(SIZES[n] % 256)
		ico.put_u8(SIZES[n] % 256)
		ico.put_u16(0)
		ico.put_u16(1)
		ico.put_u16(32)
		ico.put_u32(pictures[n].size())
		ico.put_u32(at)
		at += pictures[n].size()
	for picture in pictures:
		ico.put_data(picture)
	var file := FileAccess.open(ART + "icon.ico", FileAccess.WRITE)
	file.store_buffer(ico.data_array)
	file.close()
	print("Ícone pronto.")
	quit()


## Formato clássico dos ícones pequenos: pixels BGRA de baixo para cima e máscara vazia.
func _bitmap(img: Image) -> PackedByteArray:
	var side := img.get_width()
	var out := StreamPeerBuffer.new()
	out.put_u32(40)
	out.put_32(side)
	out.put_32(side * 2)
	out.put_u16(1)
	out.put_u16(32)
	for n in 6:
		out.put_u32(0)
	for y in range(side - 1, -1, -1):
		for x in side:
			var c := img.get_pixel(x, y)
			for v: int in [c.b8, c.g8, c.r8, c.a8]:
				out.put_u8(v)
	var mask := PackedByteArray()
	mask.resize(ceili(side / 32.0) * 4 * side)
	out.put_data(mask)
	return out.data_array


## Desenha grande e reduz, para as bordas ficarem lisas.
func _draw(svg: String, side: int) -> Image:
	var img := Image.new()
	img.load_svg_from_string(svg, 4.0)
	var top := maxi(img.get_width(), img.get_height())
	var square := Image.create_empty(top, top, false, Image.FORMAT_RGBA8)
	square.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), (Vector2i(top, top) - img.get_size()) / 2)
	square.resize(side, side, Image.INTERPOLATE_LANCZOS)
	return square
