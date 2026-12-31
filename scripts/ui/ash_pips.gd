class_name AshPips
extends Control
## Cinzas como seis brasas: acesas as que você tem.

const FLAME := preload("res://assets/art/icons/cinza.png")

var amount := 0:
	set(v):
		if v > amount:
			pop = 1.0
		amount = v
		queue_redraw()
var pop := 0.0


func _init() -> void:
	custom_minimum_size = Vector2(Duel.MAX_ASH * 10, 11)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_PASS
	tooltip_text = "Cinzas"


func _process(delta: float) -> void:
	if pop > 0.0:
		pop = maxf(pop - delta * 3.0, 0.0)
		queue_redraw()


func _draw() -> void:
	for i in Duel.MAX_ASH:
		var lit := i < amount
		var y := 2.0 - (roundf(pop * 3.0) if i == amount - 1 else 0.0)
		draw_texture(FLAME, Vector2(i * 10, y), Color.WHITE if lit else Color(0.42, 0.38, 0.5, 0.75))
