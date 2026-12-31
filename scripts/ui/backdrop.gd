class_name Backdrop
extends Control
## Rua principal de Última Graça: lua de sangue, forca, cruzes e brasas no ar.

var embers: CPUParticles2D


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	embers = CPUParticles2D.new()
	embers.amount = 45
	embers.lifetime = 9.0
	embers.preprocess = 9.0
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.direction = Vector2(0.4, -1)
	embers.gravity = Vector2.ZERO
	embers.initial_velocity_min = 40
	embers.initial_velocity_max = 110
	embers.scale_amount_min = 2
	embers.scale_amount_max = 5
	embers.color = Color(1.0, 0.45, 0.15, 0.5)
	add_child(embers)
	resized.connect(_fit)
	_fit()


func _fit() -> void:
	embers.position = Vector2(size.x / 2, size.y)
	embers.emission_rect_extents = Vector2(size.x / 2, 60)
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	var top := Color("0b0608")
	var low := Color("4a1712")
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(w, 0), Vector2(w, h), Vector2(0, h)]),
		PackedColorArray([top, top, low, low]))
	var moon := Vector2(w * 0.5, h * 0.40)
	for i in 5:
		draw_circle(moon, h * (0.36 - i * 0.03), Color(0.75, 0.16, 0.10, 0.05))
	draw_circle(moon, h * 0.22, Color("6e1d16"))
	var ink := Color("0a0506")
	var g := h * 0.80
	draw_colored_polygon(PackedVector2Array([Vector2(0, h), Vector2(0, g + 20), Vector2(w * 0.08, g - 90),
		Vector2(w * 0.17, g - 95), Vector2(w * 0.20, g), Vector2(w * 0.5, g + 26), Vector2(w * 0.78, g),
		Vector2(w * 0.83, g - 130), Vector2(w * 0.93, g - 124), Vector2(w, g - 10), Vector2(w, h)]), ink)
	for x: float in [0.27, 0.33, 0.66, 0.71]:
		var p := Vector2(w * x, g + 16)
		draw_line(p, p - Vector2(0, 85), ink, 9)
		draw_line(p + Vector2(-24, -58), p + Vector2(24, -58), ink, 9)
	var f := Vector2(w * 0.225, g + 10)
	draw_line(f, f - Vector2(0, 300), ink, 14)
	draw_line(f - Vector2(7, 294), f + Vector2(-140, -294), ink, 14)
	draw_line(f + Vector2(-120, -294), f + Vector2(-120, -215), ink, 4)
	draw_arc(f + Vector2(-120, -193), 22, 0, TAU, 24, ink, 4)
