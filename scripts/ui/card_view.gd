class_name CardView
extends Button
## Uma carta de frente. Também serve de botão na mão e nas recompensas.

const CARD_SIZE := Vector2(214, 306)

var id := ""
var chosen := false:
	set(v):
		chosen = v
		_react()


func _init(card_id: String, bonus_cal := 0) -> void:
	id = card_id
	custom_minimum_size = CARD_SIZE
	size = CARD_SIZE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for s: String in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
		add_theme_stylebox_override(s, StyleBoxEmpty.new())
	pivot_offset = CARD_SIZE / 2
	mouse_entered.connect(_react)
	mouse_exited.connect(_react)

	var color := CardDB.suit_color(CardDB.suit(id))
	_place(UIKit.label(str(CardDB.val(id, "cal") + bonus_cal), 28, Color("140d0b")), Rect2(10, 10, 44, 44))
	var suit_label := UIKit.label(CardDB.SUIT_NAMES[CardDB.suit(id)], 20, color)
	suit_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_place(suit_label, Rect2(60, 14, 140, 34))
	_place(UIKit.label(CardDB.title(id), 21, UIKit.BONE, 194), Rect2(10, 136, 194, 56))
	_place(UIKit.label(CardDB.text(id), 17, UIKit.MUTED, 194), Rect2(10, 192, 194, 68))


## Cresce um pouco sob o mouse e mais quando escolhida.
func _react() -> void:
	queue_redraw()
	if not is_inside_tree():
		return
	var goal := 1.07 if chosen else (1.04 if is_hovered() and not disabled else 1.0)
	z_index = 1 if goal > 1.0 else 0
	create_tween().tween_property(self, "scale", Vector2(goal, goal), 0.1)


func _place(l: Label, rect: Rect2) -> void:
	add_child(l)
	l.position = rect.position
	l.size = rect.size


func _draw() -> void:
	var s := CardDB.suit(id)
	var color := CardDB.suit_color(s)
	var border := color
	if chosen:
		border = Color("fff0c2")
	elif is_hovered() and not disabled:
		border = color.lightened(0.45)
	draw_style_box(UIKit.box(Color("1f1512").lerp(color, 0.08), border, 6 if chosen else 3), Rect2(Vector2.ZERO, size))
	draw_circle(Vector2(32, 32), 21, color)
	draw_texture_rect(UIKit.SUIT_ICONS[s], Rect2(size.x / 2 - 42, 52, 84, 84), false)
	draw_line(Vector2(24, 190), Vector2(size.x - 24, 190), Color(color, 0.4), 1.5)
	var dmg := CardDB.val(id, "dmg")
	for i in dmg:
		var x := size.x / 2 + (i - (dmg - 1) / 2.0) * 34
		UIKit.draw_skull(self, Vector2(x, 278), 14, Color("eadfc4"), Color("1f1512"))
