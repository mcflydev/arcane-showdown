class_name SoulCylinder
extends Control
## Tambor de revólver: cada câmara guarda uma alma. Perder alma apaga a caveira e gira o tambor.

const CHAMBERS := 6
const DRUM := preload("res://assets/art/ui/tambor.webp")
const SKULL := preload("res://assets/art/icons/caveira.webp")
const RING := 0.515      # distância do centro às câmaras, em raios do desenho

var souls := 0
var turn := 0.0
var glow: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var clock := randf() * 10.0


func _init(diameter := 140) -> void:
	custom_minimum_size = Vector2(diameter, diameter)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	clock += delta
	queue_redraw()


func _draw() -> void:
	var r := size.y / 2
	draw_circle(size / 2 + Vector2(3, 5), r * 0.94, Color(0.01, 0.008, 0.02, 0.45))
	draw_set_transform(size / 2, turn)
	draw_texture_rect(DRUM, Rect2(-Vector2(r, r), Vector2(r, r) * 2), false, Color(0.86, 0.80, 0.84))
	draw_set_transform(Vector2.ZERO)
	for i in CHAMBERS:
		var at := chamber_point(i)
		var g := glow[i]
		var beat := 1.0 + 0.10 * sin(clock * 3.0 + i * 1.9)
		draw_circle(at, r * 0.205, Color(0.12, 0.30, 0.31, 0.75 * g * beat))
		var half := r * 0.155
		draw_texture_rect(SKULL, Rect2(at - Vector2(half, half), Vector2(half, half) * 2), false,
			Color("4b4149").lerp(Color("bfe8e0") * beat, g))


func set_souls(value: int, animate := true) -> void:
	var before := souls
	souls = clampi(value, 0, CHAMBERS)
	if not animate:
		for i in CHAMBERS:
			glow[i] = 1.0 if i < souls else 0.0
		return
	if before == souls:
		return
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "turn", turn + (souls - before) * TAU / CHAMBERS, 0.6) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for i in CHAMBERS:
		tw.tween_method(_set_glow.bind(i), glow[i], 1.0 if i < souls else 0.0, 0.7)


func _set_glow(v: float, i: int) -> void:
	glow[i] = v


## Centro da câmara i, em coordenadas deste controle.
func chamber_point(i: int) -> Vector2:
	var a := turn + i * TAU / CHAMBERS
	return size / 2 + Vector2(sin(a), -cos(a)) * RING * size.y / 2
