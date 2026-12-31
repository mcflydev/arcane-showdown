class_name Fuse
extends Control
## O pavio da rodada: queima da direita para a esquerda. Quando acaba, a carta sai sozinha.

signal burned

const LONG := 400.0
const HURRY := 10.0

var limit := 0.0          # 0 = sem limite de tempo
var left := 0.0
var lit := false
var clock := 0.0
var last_tick := 0
var number := UIKit.label("", UIKit.TITLE, UIKit.BRASS)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(LONG + 60, 40)
	number.position = Vector2(LONG + 14, 0)
	number.size = Vector2(46, 40)
	number.add_theme_font_size_override("font_size", 30)
	add_child(number)


func light(seconds: float, remaining := -1.0) -> void:
	limit = seconds
	left = seconds if remaining < 0.0 else minf(remaining, seconds)
	last_tick = ceili(left)
	lit = limit > 0.0
	visible = lit


func snuff() -> void:
	lit = false


func _process(delta: float) -> void:
	if not lit:
		return
	clock += delta
	left = maxf(left - delta, 0.0)
	var now := ceili(left)
	number.text = str(now)
	number.add_theme_color_override("font_color", UIKit.BLOOD.lightened(0.2) if left <= HURRY else UIKit.BRASS)
	if now != last_tick:
		last_tick = now
		if left <= HURRY and now > 0:
			Sfx.play("click", -2.0)
	queue_redraw()
	if left <= 0.0:
		lit = false
		burned.emit()


func _draw() -> void:
	if limit <= 0.0:
		return
	var y := 20.0
	var points := PackedVector2Array()
	for i in 41:
		points.append(Vector2(LONG * i / 40.0, y + sin(i * 0.55) * 2.5))
	draw_polyline(points, Color(0.04, 0.03, 0.05, 0.75), 11.0, true)
	draw_polyline(points, Color("3a3038"), 4.0, true)
	var part := left / limit
	var whole := points.slice(0, maxi(2, ceili(part * 40.0) + 1))
	var tip := Vector2(LONG * part, y + sin(part * 22.0) * 2.5)
	whole[-1] = tip
	draw_polyline(whole, Color("a5814f"), 7.0, true)
	for i in range(1, whole.size()):
		draw_line(whole[i] + Vector2(-3, -3), whole[i] + Vector2(1, 3), Color("5e4630"), 2.0, true)
	if not lit:
		return
	var hot := left <= HURRY
	for i in 7:
		var a := clock * 9.0 + i * 0.9
		var ray := Vector2.from_angle(a) * (9.0 + 5.0 * sin(clock * 23.0 + i * 2.1))
		draw_line(tip, tip + ray, Color("ffcf6b") if not hot else Color("ff7a6b"), 2.0, true)
	draw_circle(tip, 5.5, Color("fff1d0"))
