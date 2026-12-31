class_name FxLayer
extends Control
## Golpes e almas por cima do duelo: riscos de tinta, fumaça e poucas fagulhas.

const SKULL := preload("res://assets/art/icons/caveira.webp")
const PUFF := preload("res://assets/art/ui/fumaca.png")
const CREAM := Color("f0e0bd")
const INK := Color("0b080d")

var items: Array[Dictionary] = []


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Golpe do naipe vencedor: tiro, maldição ou tampa de caixão.
func strike(suit: int, from: Vector2, to: Vector2, power: int) -> void:
	var color := CardDB.suit_color(suit)
	match suit:
		CardDB.CHUMBO:
			var muzzle := from + (to - from).normalized() * 78
			_add("flash", 0.16, {"pos": muzzle, "r": 80.0 + 18 * power, "color": CREAM})
			for i in maxi(power, 1):
				var spot := to + Vector2(randf_range(-30, 30), randf_range(-48, 48))
				_add("beam", 0.22, {"from": from, "to": spot, "color": CREAM}, i * 0.05)
				_add("hole", 1.5, {"pos": spot}, i * 0.05)
			_smoke(muzzle, Color("8d8488"))
		CardDB.PRAGA:
			for i in 6 + power * 2:
				_add("tendril", 0.8, {"from": from, "to": to + Vector2(randf_range(-50, 50), randf_range(-76, 76)),
					"color": color.darkened(randf() * 0.4), "bend": randf_range(-110, 110)}, i * 0.02)
			_smoke(to, Color("6e2436"))
		_:
			_add("ring", 0.6, {"pos": to, "r": 170.0, "color": color, "w": 9.0})
			_add("lid", 0.9, {"pos": to, "color": color})
			_smoke(to + Vector2(0, 70), Color("56467a"))
	_sparks(to, color, 10 + power * 6, 280.0)


func clash(at: Vector2) -> void:
	_add("flash", 0.18, {"pos": at, "r": 74.0, "color": CREAM})
	_add("ring", 0.4, {"pos": at, "r": 110.0, "color": CREAM, "w": 5.0})
	_sparks(at, CREAM, 18, 340.0)


## Alma arrancada do tambor: sobe e se desfaz.
func wisp(at: Vector2, delay: float) -> void:
	_add("wisp", 1.6, {"pos": at, "sway": randf_range(0.0, TAU)}, delay)


func popup(text: String, at: Vector2, color: Color) -> void:
	var l := UIKit.label(text, UIKit.SHOUT, color)
	l.add_theme_color_override("font_outline_color", INK)
	l.add_theme_constant_override("outline_size", 12)
	add_child(l)
	l.size = Vector2(160, 90)
	l.position = at - l.size / 2
	l.pivot_offset = l.size / 2
	l.scale = Vector2(0.3, 0.3)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.5)
	tw.tween_property(l, "modulate:a", 0.0, 0.4)
	tw.parallel().tween_property(l, "position:y", l.position.y - 34, 0.4)
	tw.tween_callback(l.queue_free)


func _add(kind: String, dur: float, data: Dictionary, delay := 0.0) -> void:
	data["kind"] = kind
	data["dur"] = dur
	data["t"] = -delay
	items.append(data)


func _process(delta: float) -> void:
	if items.is_empty():
		return
	for it in items:
		it["t"] += delta
	items = items.filter(func(it: Dictionary) -> bool: return it["t"] < it["dur"])
	queue_redraw()


func _sparks(at: Vector2, color: Color, amount: int, speed: float) -> void:
	var p := _burst(at, amount, 0.7, color.lightened(0.3), color)
	p.gravity = Vector2(0, 460)
	p.initial_velocity_min = speed * 0.3
	p.initial_velocity_max = speed
	p.scale_amount_min = 1.5
	p.scale_amount_max = 4


func _smoke(at: Vector2, color: Color) -> void:
	var p := _burst(at, 7, 1.4, Color(color, 0.55), color.darkened(0.4))
	p.texture = PUFF
	p.gravity = Vector2(0, -50)
	p.initial_velocity_min = 8
	p.initial_velocity_max = 46
	p.angle_max = 360
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.2


func _burst(at: Vector2, amount: int, life: float, from: Color, to: Color) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = at
	p.amount = amount
	p.one_shot = true
	p.explosiveness = 0.95
	p.lifetime = life
	p.spread = 180
	var ramp := Gradient.new()
	ramp.set_color(0, from)
	ramp.set_color(1, Color(to, 0.0))
	p.color_ramp = ramp
	add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)
	return p


func _draw() -> void:
	for it in items:
		var t: float = it["t"]
		if t < 0.0:
			continue
		var k := t / float(it["dur"])
		var fade := 1.0 - k
		match it["kind"]:
			"flash":
				var points := PackedVector2Array()
				for i in 16:
					var r: float = float(it["r"]) * (1.0 + 0.3 * sin(i * 2.7) if i % 2 == 0 else 0.3) * (0.7 + 0.3 * k)
					points.append(it["pos"] + Vector2.from_angle(i * TAU / 16.0 + 0.2) * r)
				draw_colored_polygon(points, Color(it["color"], fade))
			"beam":
				var from: Vector2 = it["from"]
				var to: Vector2 = it["to"]
				var tail := from.lerp(to, minf(1.0, k * 1.3))
				draw_line(tail, to, Color(INK, fade * 0.7), 9.0, true)
				draw_line(tail, to, Color(it["color"], fade), 3.0, true)
			"hole":
				var p: Vector2 = it["pos"]
				var a := minf(1.0, fade * 3.0)
				for i in 9:
					var dir := Vector2.from_angle(i * TAU / 9.0 + p.x)
					draw_line(p, p + dir * (14.0 + 9.0 * (i % 3)), Color(INK, a * 0.9), 1.6, true)
				draw_circle(p, 8.5, Color(0.27, 0.17, 0.13, a), true, -1.0, true)
				draw_circle(p, 6.0, Color(INK, a), true, -1.0, true)
			"ring":
				draw_arc(it["pos"], float(it["r"]) * sqrt(k), 0, TAU, 64, Color(it["color"], fade), maxf(1.0, float(it["w"]) * fade), true)
			"tendril":
				var from: Vector2 = it["from"]
				var to: Vector2 = it["to"]
				var side := (to - from).orthogonal().normalized() * float(it["bend"])
				var reach := minf(1.0, k * 2.6)
				var line := PackedVector2Array()
				for i in 25:
					var s := i / 24.0 * reach
					line.append(from.lerp(to, s) + side * sin(s * PI) + Vector2(0, sin(s * 22.0 + t * 14.0) * 6.0))
				draw_polyline(line, Color(INK, fade * 0.8), 4.0 + 5.0 * fade, true)
				draw_polyline(line, Color(it["color"], fade), 1.0 + 3.0 * fade, true)
			"lid":
				var s := lerpf(1.5, 0.86, minf(1.0, k * 8.0))
				var c: Vector2 = it["pos"]
				var shape := PackedVector2Array()
				for v: Vector2 in [Vector2(-45, -120), Vector2(45, -120), Vector2(85, -60), Vector2(55, 125), Vector2(-55, 125), Vector2(-85, -60)]:
					shape.append(c + v * s)
				draw_colored_polygon(shape, Color(INK, 0.6 * fade))
				shape.append(shape[0])
				draw_polyline(shape, Color(it["color"], fade), 5.0, true)
				draw_line(c + Vector2(0, -64), c + Vector2(0, 42), Color(CREAM, fade), 7.0, true)
				draw_line(c + Vector2(-28, -30), c + Vector2(28, -30), Color(CREAM, fade), 7.0, true)
			"wisp":
				var p: Vector2 = it["pos"] + Vector2(sin(t * 4.0 + float(it["sway"])) * 16.0 * k, -140.0 * k)
				var puff := 58.0 + 30.0 * k
				draw_texture_rect(PUFF, Rect2(p - Vector2(puff, puff * 0.7) / 2, Vector2(puff, puff * 1.4)), false, Color(UIKit.SOUL, 0.55 * fade))
				draw_texture_rect(SKULL, Rect2(p - Vector2(15, 15), Vector2(30, 30)), false, Color(0.85, 1.0, 0.97, fade))
