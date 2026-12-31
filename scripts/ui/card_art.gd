class_name CardArt
## Encontra a imagem pronta de cada carta. As cartas são compostas em tools/paint_art.gd.

const SIZE := Vector2(132, 184)
const MINI := Vector2(44, 62)
const SUIT_FILES: Array[String] = ["chumbo", "praga", "sudario"]


static func face(id: String, bonus := 0) -> Texture2D:
	return load("res://assets/art/cards/%s_%d.webp" % [id, clampi(bonus, 0, 1)])


static func back() -> Texture2D:
	return load("res://assets/art/ui/verso.png")


static func mini(suit: int) -> Texture2D:
	return load("res://assets/art/ui/mini_%s.png" % SUIT_FILES[suit])
