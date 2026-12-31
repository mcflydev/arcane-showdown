class_name CardArt
## Monta a imagem de cada carta uma vez e guarda: moldura + ilustração + calibre + caveiras.

const SIZE := Vector2i(72, 100)
const MINI := Vector2i(38, 54)
const PAD := 10
const SUIT_FILES: Array[String] = ["chumbo", "praga", "sudario"]

static var _cache := {}


static func face(id: String, bonus := 0) -> Texture2D:
	var key := "%s+%d" % [id, bonus]
	if not _cache.has(key):
		var suit := SUIT_FILES[CardDB.suit(id)]
		var img := _load("ui/card_" + suit)
		img.blit_rect(_load("cards/" + id), Rect2i(1, 0, 62, 74), Vector2i(5, 5))
		img.blend_rect(_load("ui/badge"), Rect2i(0, 0, 16, 16), Vector2i(2, 2))
		PixelFont.stamp(img, str(CardDB.val(id, "cal") + bonus), Vector2i(8, 7), Color("2b0a12"))
		img.blend_rect(_load("icons/" + suit), Rect2i(0, 0, 16, 16), Vector2i(52, 5))
		var dmg := CardDB.val(id, "dmg")
		for i in dmg:
			img.blend_rect(_load("icons/dano"), Rect2i(0, 0, 9, 9),
				Vector2i(36 - (dmg * 12 - 3) / 2 + i * 12, 83))
		_cache[key] = _pad(img)
	return _cache[key]


static func back() -> Texture2D:
	if not _cache.has("back"):
		_cache["back"] = _pad(_load("ui/card_back"))
	return _cache["back"]


static func mini(suit: int) -> Texture2D:
	var key := "mini%d" % suit
	if not _cache.has(key):
		_cache[key] = _pad(_load("ui/mini_" + SUIT_FILES[suit]))
	return _cache[key]


static func _load(path: String) -> Image:
	var img: Image = (load("res://assets/art/%s.png" % path) as Texture2D).get_image()
	img.convert(Image.FORMAT_RGBA8)
	return img


## Margem transparente: dá espaço para a carta girar sem ser cortada.
static func _pad(img: Image) -> ImageTexture:
	var s := img.get_size()
	var out := Image.create_empty(s.x + PAD * 2, s.y + PAD * 2, false, Image.FORMAT_RGBA8)
	out.blit_rect(img, Rect2i(Vector2i.ZERO, s), Vector2i(PAD, PAD))
	return ImageTexture.create_from_image(out)
