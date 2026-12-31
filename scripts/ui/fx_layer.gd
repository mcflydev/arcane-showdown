class_name FxLayer
extends Control
## Efeitos desenhados por cima do duelo. Cada efeito vive "dur" segundos e some.

var items: Array[Dictionary] = []


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if items.is_empty():
		return
	for it in items:
		it["t"] += delta
	items = items.filter(func(it: Dictionary) -> bool: return it["t"] < it["dur"])
	queue_redraw()


func add(kind: String, dur: float, data: Dictionary, delay := 0.0) -> void:
	data["kind"] = kind
	data["dur"] = dur
	data["t"] = -delay
	items.append(data)


## Golpe do naipe vencedor: tiro, maldição ou tampa de caixão.
func strike(suit: int, from: Vector2, to: Vector2, power: int) -> void:
	var color := CardDB.suit_color(suit)
	match suit:
		CardDB.CHUMBO:
			add("flash", 0.16, {"pos": from + (to - from).normalized() * 120, "r": 130.0 + 30 * power, "color": Color("ffdc8a")})
			for i in maxi(power, 1):
				var spot := to + Vector2(randf_range(-45, 45), randf_range(-70, 70))
				add("beam", 0.22, {"from": from, "to": spot, "color": Color("fff0b8")}, i * 0.05)
				add("hole", 1.5, {"pos": spot}, i * 0.05)
		CardDB.PRAGA:
			for i in 6 + power * 2:
				add("tendril", 0.75, {"from": from, "to": to + Vector2(randf_range(-80, 80), randf_range(-120, 120)),
					"color": color.lightened(randf() * 0.4), "bend": randf_range(-170, 170)}, i * 0.02)
			add("ring", 0.6, {"pos": to, "r": 210.0, "color": color, "w": 14.0}, 0.12)
		_:
			for i in 2 + power:
				add("ring", 0.55, {"pos": to, "r": 190.0 + i * 70, "color": color, "w": 20.0 - i * 3}, i * 0.07)
			add("lid", 0.9, {"pos": to, "color": color})
	sparks(to, color, 26 + power * 14, 420.0)
	if Settings.shake:
		add("screen", 0.22, {"color": Color(color.lightened(0.3), 0.16 + 0.04 * power)})


func clash(at: Vector2) -> void:
	add("flash", 0.18, {"pos": at, "r": 110.0, "color": Color("fff4d6")})
	add("ring", 0.4, {"pos": at, "r": 170.0, "color": Color("fff4d6"), "w": 8.0})
	sparks(at, Color("ffe0a0"), 34, 520.0)


## Alma arrancada do tambor: sobe e se desfaz.
func wisp(at: Vector2, delay: float) -> void:
	add("wisp", 1.5, {"pos": at, "sway": randf_range(0.0, TAU)}, delay)


func sparks(at: Vector2, color: Color, amount: int, speed: float) -> void:
	var p := CPUParticles2D.new()
	p.position = at
	p.amount = amount
	p.one_shot = true
	p.explosiveness = 0.95
	p.lifetime = 0.8
	p.spread = 180
	p.gravity = Vector2(0, 700)
	p.initial_velocity_min = speed * 0.3
	p.initial_velocity_max = speed
	p.scale_amount_min = 3
	p.scale_amount_max = 8
	var ramp := Gradient.new()
	ramp.set_color(0, color.lightened(0.4))
	ramp.set_color(1, Color(color, 0.0))
	p.color_ramp = ramp
	add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


func popup(text: String, at: Vector2, color: Color) -> void:
	var l := UIKit.label(text, 84, color)
	l.add_theme_color_override("font_outline_color", Color("120808"))
	l.add_theme_constant_override("outline_size", 18)
	add_child(l)
	l.size = Vector2(220, 110)
	l.position = at - l.size / 2
	l.pivot_offset = l.size / 2
	l.scale = Vector2(0.3, 0.3)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.5)
	tw.tween_property(l, "modulate:a", 0.0, 0.4)
	tw.parallel().tween_property(l, "position:y", l.position.y - 50, 0.4)
	tw.tween_callback(l.queue_free)


func _draw() -> void:
	for it in items:
		var t: float = it["t"]
		if t < 0.0:
			continue
		var k := t / float(it["dur"])
		var fade := 1.0 - k
		match it["kind"]:
			"screen":
				var c: Color = it["color"]
				draw_rect(Rect2(-Vector2(60, 60), size + Vector2(120, 120)), Color(c, c.a * fade))
			"flash":
				var c: Color = it["color"]
				var points := PackedVector2Array()
				for i in 16:
					var r: float = float(it["r"]) * (1.0 if i % 2 == 0 else 0.35) * (0.7 + 0.3 * k)
					points.append(it["pos"] + Vector2.from_angle(i * TAU / 16.0 + 0.2) * r)
				draw_colored_polygon(points, Color(c, fade))
				draw_circle(it["pos"], float(it["r"]) * 0.3, Color(1, 1, 1, fade))
			"beam":
				var from: Vector2 = it["from"]
				var to: Vector2 = it["to"]
				var tail := from.lerp(to, minf(1.0, k * 1.3))
				draw_line(tail, to, Color(it["color"], fade * 0.35), 22.0)
				draw_line(tail, to, Color(it["color"], fade), 6.0)
			"hole":
				var p: Vector2 = it["pos"]
				var a := minf(1.0, fade * 3.0)
				for i in 7:
					var dir := Vector2.from_angle(i * TAU / 7.0 + p.x)
					draw_line(p, p + dir * (22.0 + 12.0 * (i % 3)), Color(0, 0, 0, a * 0.8), 2.5)
				draw_circle(p, 13, Color(0.35, 0.2, 0.1, a))
				draw_circle(p, 9, Color(0, 0, 0, a))
			"ring":
				draw_arc(it["pos"], float(it["r"]) * sqrt(k), 0, TAU, 48, Color(it["color"], fade), maxf(1.0, float(it["w"]) * fade), true)
			"tendril":
				var from: Vector2 = it["from"]
				var to: Vector2 = it["to"]
				var side := (to - from).orthogonal().normalized() * float(it["bend"])
				var reach := minf(1.0, k * 2.6)
				var line := PackedVector2Array()
				for i in 19:
					var s := i / 18.0 * reach
					line.append(from.lerp(to, s) + side * sin(s * PI) + Vector2(0, sin(s * 22.0 + t * 14.0) * 9.0))
				draw_polyline(line, Color(it["color"], fade), 3.0 + 6.0 * fade, true)
			"lid":
				var p: Vector2 = it["pos"]
				var drop := minf(1.0, k * 8.0)
				var s := lerpf(2.2, 1.35, drop)
				var shape := PackedVector2Array()
				for v: Vector2 in [Vector2(-45, -120), Vector2(45, -120), Vector2(85, -60), Vector2(55, 125), Vector2(-55, 125), Vector2(-85, -60)]:
					shape.append(p + v * s)
				draw_colored_polygon(shape, Color(it["color"], 0.34 * fade))
				shape.append(shape[0])
				draw_polyline(shape, Color(it["color"], fade), 7.0, true)
			"wisp":
				var p: Vector2 = it["pos"] + Vector2(sin(t * 5.0 + float(it["sway"])) * 26.0 * k, -230.0 * k)
				draw_circle(p, 34, Color(0.4, 0.95, 1.0, 0.2 * fade))
				UIKit.draw_skull(self, p, 20 + 8 * k, Color(0.9, 1.0, 0.97, fade), Color(0.05, 0.35, 0.45, fade))
