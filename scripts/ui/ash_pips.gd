class_name AshPips
extends Control
## Cinzas em seis chamas: acesas as que você tem.

const FLAME := preload("res://assets/art/icons/cinza.webp")
const STEP := 23.0

var amount := 0:
	set(v):
		if v > amount:
			pop = 1.0
		amount = v
		queue_redraw()
var pop := 0.0


func _init() -> void:
	custom_minimum_size = Vector2(Duel.MAX_ASH * STEP, 28)
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	mouse_filter = Control.MOUSE_FILTER_PASS
	tooltip_text = "Cinzas: pagam a habilidade e a aposta"


func _process(delta: float) -> void:
	if pop > 0.0:
		pop = maxf(pop - delta * 3.0, 0.0)
		queue_redraw()


func _draw() -> void:
	for i in Duel.MAX_ASH:
		var lit := i < amount
		var y := 2.0 - (pop * 7.0 if i == amount - 1 else 0.0)
		draw_texture_rect(FLAME, Rect2(i * STEP - 1, y, 24, 24), false,
			UIKit.ARCANE if lit else Color(0.36, 0.32, 0.38, 0.7))
