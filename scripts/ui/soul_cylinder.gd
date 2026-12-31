class_name SoulCylinder
extends Control
## Tambor de revólver: cada câmara guarda uma alma. Perder alma apaga a caveira.

const CHAMBERS := 6

var glow: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var turn := 0.0
var souls := 0


func _init(diameter := 220.0) -> void:
	custom_minimum_size = Vector2(diameter, diameter)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_souls(value: int, animate := true) -> void:
	var before := souls
	souls = clampi(value, 0, CHAMBERS)
	tooltip_text = "%d almas" % souls
	if not animate:
		for i in CHAMBERS:
			glow[i] = 1.0 if i < souls else 0.0
		queue_redraw()
		return
	if before == souls:
		return
	var tw := create_tween().set_parallel()
	tw.tween_method(_set_turn, turn, turn + (souls - before) * TAU / CHAMBERS, 0.6) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for i in CHAMBERS:
		tw.tween_method(_set_glow.bind(i), glow[i], 1.0 if i < souls else 0.0, 0.7)


func chamber_point(i: int) -> Vector2:
	return size / 2.0 + Vector2.from_angle(turn + i * TAU / CHAMBERS - PI / 2.0) * minf(size.x, size.y) * 0.3


func _set_turn(v: float) -> void:
	turn = v
	queue_redraw()


func _set_glow(v: float, i: int) -> void:
	glow[i] = v
	queue_redraw()


func _draw() -> void:
	var c := size / 2.0
	var r := minf(size.x, size.y) / 2.0
	draw_circle(c, r, Color("0d0b0c"))
	draw_circle(c, r * 0.96, Color("4a474a"))
	draw_circle(c, r * 0.90, Color("353235"))
	for i in CHAMBERS:
		var a := turn + (i + 0.5) * TAU / CHAMBERS - PI / 2.0
		draw_circle(c + Vector2.from_angle(a) * r * 1.0, r * 0.13, Color("120d0d"))
	for i in CHAMBERS:
		var p := c + Vector2.from_angle(turn + i * TAU / CHAMBERS - PI / 2.0) * r * 0.6
		var g := glow[i]
		draw_circle(p, r * 0.27, Color("6a6468"))
		draw_circle(p, r * 0.245, Color("0a0708").lerp(Color("12313a"), g))
		if g > 0.02:
			draw_circle(p, r * 0.23, Color(0.35, 0.9, 1.0, 0.22 * g))
		UIKit.draw_skull(self, p, r * 0.19, Color("231d1d").lerp(Color("eafcf4"), g),
			Color("0a0708").lerp(Color("0d5a70"), g))
	draw_circle(c, r * 0.17, Color("5d585c"))
	draw_circle(c, r * 0.10, Color("171314"))
