class_name CardArt
## Encontra a imagem pronta de cada carta. As cartas são compostas em tools/paint_art.gd.

const SIZE := Vector2(132, 184)
const MINI := Vector2(55, 77)
const SUIT_FILES: Array[String] = ["chumbo", "praga", "sudario"]


## bonus: calibre a mais vindo de relíquia. A forja soma mais um.
static func face(id: String, bonus := 0) -> Texture2D:
	return load("res://assets/art/cards/%s_%d.webp" % [CardDB.base(id), clampi(bonus + int(CardDB.is_forged(id)), 0, 2)])


static func back() -> Texture2D:
	return load("res://assets/art/ui/verso.png")


static func mini(suit: int) -> Texture2D:
	return load("res://assets/art/ui/mini_%s.png" % SUIT_FILES[suit])
