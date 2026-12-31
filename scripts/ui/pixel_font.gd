class_name PixelFont
## Fonte pixelada própria, com acentos do português. Altura de linha: 12 px.
## Formato: caractere, linha inicial (0 = topo da maiúscula, 6 = base) e desenho.

const SIZE := 12
const ASCENT := 10
const GLYPHS := """A 0 .##./#..#/#..#/####/#..#/#..#/#..#
B 0 ###./#..#/#..#/###./#..#/#..#/###.
C 0 .##./#..#/#.../#.../#.../#..#/.##.
D 0 ###./#..#/#..#/#..#/#..#/#..#/###.
E 0 ####/#.../#.../###./#.../#.../####
F 0 ####/#.../#.../###./#.../#.../#...
G 0 .##./#..#/#.../#.##/#..#/#..#/.###
H 0 #..#/#..#/#..#/####/#..#/#..#/#..#
I 0 ###/.#./.#./.#./.#./.#./###
J 0 ..##/...#/...#/...#/...#/#..#/.##.
K 0 #..#/#..#/#.#./##../#.#./#..#/#..#
L 0 #.../#.../#.../#.../#.../#.../####
M 0 #...#/##.##/#.#.#/#.#.#/#...#/#...#/#...#
N 0 #..#/##.#/##.#/#.##/#.##/#..#/#..#
O 0 .##./#..#/#..#/#..#/#..#/#..#/.##.
P 0 ###./#..#/#..#/###./#.../#.../#...
Q 0 .##./#..#/#..#/#..#/#..#/#.#./.#.#
R 0 ###./#..#/#..#/###./#.#./#..#/#..#
S 0 .###/#.../#.../.##./...#/...#/###.
T 0 #####/..#../..#../..#../..#../..#../..#..
U 0 #..#/#..#/#..#/#..#/#..#/#..#/.##.
V 0 #...#/#...#/#...#/#...#/.#.#./.#.#./..#..
W 0 #...#/#...#/#...#/#.#.#/#.#.#/##.##/#...#
X 0 #..#/#..#/.##./.##./.##./#..#/#..#
Y 0 #...#/#...#/.#.#./..#../..#../..#../..#..
Z 0 ####/...#/..#./.##./.#../#.../####
a 2 .##./...#/.###/#..#/.###
b 0 #.../#.../###./#..#/#..#/#..#/###.
c 2 .##./#..#/#.../#..#/.##.
d 0 ...#/...#/.###/#..#/#..#/#..#/.###
e 2 .##./#..#/####/#.../.###
f 0 .##/#../###/#../#../#../#..
g 2 .###/#..#/#..#/#..#/.###/...#/###.
h 0 #.../#.../###./#..#/#..#/#..#/#..#
i 0 #/./#/#/#/#/#
j 0 .#/../.#/.#/.#/.#/.#/.#/#.
k 0 #.../#.../#..#/#.#./##../#.#./#..#
l 0 #./#./#./#./#./#./.#
m 2 ####./#.#.#/#.#.#/#.#.#/#.#.#
n 2 ###./#..#/#..#/#..#/#..#
o 2 .##./#..#/#..#/#..#/.##.
p 2 ###./#..#/#..#/#..#/###./#.../#...
q 2 .###/#..#/#..#/#..#/.###/...#/...#
r 2 #.#/##./#../#../#..
s 2 .###/#.../.##./...#/###.
t 0 .#./.#./###/.#./.#./.#./..#
u 2 #..#/#..#/#..#/#..#/.###
v 2 #...#/#...#/.#.#./.#.#./..#..
w 2 #...#/#.#.#/#.#.#/#.#.#/.#.#.
x 2 #..#/#..#/.##./#..#/#..#
y 2 #..#/#..#/#..#/#..#/.###/...#/###.
z 2 ####/..#./.#../#.../####
0 0 .##./#..#/#.##/##.#/#..#/#..#/.##.
1 0 .#./##./.#./.#./.#./.#./###
2 0 .##./#..#/...#/..#./.#../#.../####
3 0 ###./...#/...#/.##./...#/...#/###.
4 0 ..#./.##./#.#./#.#./####/..#./..#.
5 0 ####/#.../###./...#/...#/#..#/.##.
6 0 .##./#.../#.../###./#..#/#..#/.##.
7 0 ####/...#/...#/..#./..#./.#../.#..
8 0 .##./#..#/#..#/.##./#..#/#..#/.##.
9 0 .##./#..#/#..#/.###/...#/...#/.##.
. 6 #
, 5 .#/.#/#.
: 3 #/./#
; 3 .#/../.#/.#/#.
! 0 #/#/#/#/#/./#
? 0 .##./#..#/...#/..#./.#../..../.#..
- 4 ###
+ 2 ..#../..#../#####/..#../..#..
/ 0 ...#/...#/..#./..#./.#../.#../#...
( 0 .#/#./#./#./#./#./.#
) 0 #./.#/.#/.#/.#/.#/#.
% 0 #..#/...#/..#./.##./.#../#.../#..#
' 0 #/#
" 0 #.#/#.#
“ 0 .#.#/#.#./#.#.
” 0 #.#./#.#./.#.#
ı 2 #/#/#/#/#"""
const MARKS := {"´": "..#/.#.", "`": "#../.#.", "^": ".#./#.#", "~": ".#.#/#.#."}
const ACCENTED := "áa´ àa` âa^ ãa~ ée´ êe^ íı´ óo´ ôo^ õo~ úu´ ÁA´ ÀA` ÂA^ ÃA~ ÉE´ ÊE^ ÍI´ ÓO´ ÔO^ ÕO~ ÚU´"

static var _font: FontFile
static var _cells := {}


static func font() -> FontFile:
	if _font == null:
		_build()
	return _font


## Carimba um texto curto numa imagem (número do calibre nas cartas).
static func stamp(img: Image, text: String, at: Vector2i, color: Color) -> void:
	font()
	for ch in text:
		var cell: Dictionary = _cells[ch]
		for q: Vector2i in cell["dots"]:
			var spot := at + q
			if Rect2i(Vector2i.ZERO, img.get_size()).has_point(spot):
				img.set_pixelv(spot, color)
		at.x += int(cell["w"]) + 1


static func _build() -> void:
	for line in GLYPHS.split("\n"):
		var ch := line[0]
		var parts := line.substr(2).split(" ")
		_cells[ch] = _cell(parts[1], int(parts[0]))
	for rule in ACCENTED.split(" "):
		var base: Dictionary = _cells[rule[1]]
		var mark := _cell(MARKS[rule[2]], -1 if rule[0] == rule[0].to_lower() else -3)
		var w := maxi(base["w"], mark["w"])
		var dots: Array = []
		for q: Vector2i in base["dots"]:
			dots.append(q + Vector2i((w - int(base["w"])) / 2, 0))
		for q: Vector2i in mark["dots"]:
			dots.append(q + Vector2i((w - int(mark["w"]) + 1) / 2, 0))
		_cells[rule[0]] = {"w": w, "dots": dots}
	for pair: Array in [["ç", "c"], ["Ç", "C"]]:
		var dots: Array = (_cells[pair[1]]["dots"] as Array).duplicate()
		dots.append_array([Vector2i(2, 7), Vector2i(1, 8)])
		_cells[pair[0]] = {"w": 4, "dots": dots}
	_cells[" "] = {"w": 2, "dots": []}

	var sheet := Image.create_empty(512, 64, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(1, 1, 1, 0))
	_font = FontFile.new()
	_font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	_font.hinting = TextServer.HINTING_NONE
	_font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	_font.allow_system_fallback = false
	_font.fixed_size = SIZE
	_font.fixed_size_scale_mode = TextServer.FIXED_SIZE_SCALE_INTEGER_ONLY
	var key := Vector2i(SIZE, 0)
	var pen := Vector2i(1, 1)
	var spots := {}
	for ch: String in _cells:
		var w: int = _cells[ch]["w"]
		if pen.x + w + 2 > 512:
			pen = Vector2i(1, pen.y + SIZE + 2)
		for q: Vector2i in _cells[ch]["dots"]:
			sheet.set_pixelv(pen + q + Vector2i(0, 3), Color.WHITE)
		spots[ch] = pen
		pen.x += w + 2
	_font.set_texture_image(0, key, 0, sheet)
	_font.set_cache_ascent(0, SIZE, ASCENT)
	_font.set_cache_descent(0, SIZE, SIZE - ASCENT)
	for ch: String in _cells:
		var code := ch.unicode_at(0)
		var w: int = _cells[ch]["w"]
		_font.set_glyph_advance(0, SIZE, code, Vector2(w + 1, 0))
		_font.set_glyph_offset(0, key, code, Vector2(0, -ASCENT))
		_font.set_glyph_size(0, key, code, Vector2(w, SIZE))
		_font.set_glyph_uv_rect(0, key, code, Rect2(Vector2(spots[ch]), Vector2(w, SIZE)))
		_font.set_glyph_texture_idx(0, key, code, 0)


static func _cell(rows: String, top: int) -> Dictionary:
	var dots: Array = []
	var w := 0
	var y := top
	for row in rows.split("/"):
		w = maxi(w, row.length())
		for x in row.length():
			if row[x] == "#":
				dots.append(Vector2i(x, y))
		y += 1
	return {"w": w, "dots": dots}
