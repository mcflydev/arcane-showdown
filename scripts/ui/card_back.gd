class_name CardBack
extends Control
## Verso da carta do rival. O naipe é público; a carta exata, não. suit -1 = tudo oculto.

var suit := -1


func _init(card_suit := -1, card_size := Vector2(118, 168)) -> void:
	suit = card_suit
	custom_minimum_size = card_size
	size = card_size
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var color := UIKit.BLOOD if suit < 0 else CardDB.suit_color(suit)
	draw_style_box(UIKit.box(Color("241010"), color, 3), Rect2(Vector2.ZERO, size))
	draw_style_box(UIKit.box(Color("170b0b"), Color(color, 0.35), 2), Rect2(Vector2(9, 9), size - Vector2(18, 18)))
	var c := size / 2.0
	if suit < 0:
		UIKit.draw_skull(self, c, size.x * 0.22, Color("b9a57e"), Color("170b0b"))
	else:
		var w := size.x * 0.55
		draw_texture_rect(UIKit.SUIT_ICONS[suit], Rect2(c - Vector2(w, w) / 2.0, Vector2(w, w)), false)
