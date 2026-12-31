class_name CardView
extends Button
## Carta clicável: na mão, nas recompensas e no baralho.

signal peeked(id: String)

const CARD_SIZE := Vector2(72, 100)

var id := ""
var face: CardFace
var lift: Tween
var chosen := false:
	set(v):
		chosen = v
		_react()


func _init(card_id: String, bonus_cal := 0) -> void:
	id = card_id
	custom_minimum_size = CARD_SIZE
	size = CARD_SIZE
	pivot_offset = CARD_SIZE / 2
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for s: String in ["normal", "hover", "pressed", "disabled", "hover_pressed", "focus"]:
		add_theme_stylebox_override(s, StyleBoxEmpty.new())
	face = CardFace.new(CardArt.face(card_id, bonus_cal))
	add_child(face)
	mouse_entered.connect(_react)
	mouse_exited.connect(_react)
	focus_entered.connect(_react)
	focus_exited.connect(_react)
	button_down.connect(func() -> void: scale = Vector2(0.94, 0.94))
	button_up.connect(func() -> void:
		create_tween().tween_property(self, "scale", Vector2.ONE, 0.25) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))


## Sobe da mesa sob o mouse e fica acesa quando escolhida.
func _react() -> void:
	if not is_inside_tree():
		return
	var near := (is_hovered() or has_focus(true)) and not disabled
	z_index = 2 if near else (1 if chosen else 0)
	face.glow = 1.0 if chosen else (0.55 if near else 0.0)
	if near:
		peeked.emit(id)
	if lift:
		lift.kill()
	lift = create_tween()
	lift.tween_property(face, "position:y", -11.0 if chosen else (-5.0 if near else 0.0), 0.16) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
