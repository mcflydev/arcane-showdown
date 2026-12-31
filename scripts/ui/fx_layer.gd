class_name FxLayer
extends SubViewportContainer
## Efeitos por cima do duelo, desenhados na grade de 640x360 para ficarem pixelados.

var canvas := FxCanvas.new()


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	stretch = true
	var view := SubViewport.new()
	view.transparent_bg = true
	view.gui_disable_input = true
	add_child(view)
	view.add_child(canvas)


## Golpe do naipe vencedor: tiro, maldição ou tampa de caixão.
func strike(suit: int, from: Vector2, to: Vector2, power: int) -> void:
	var color := CardDB.suit_color(suit)
	match suit:
		CardDB.CHUMBO:
			canvas.add("flash", 0.16, {"pos": from + (to - from).normalized() * 42, "r": 44.0 + 10 * power, "color": Color("ffe78a")})
			for i in maxi(power, 1):
				var spot := to + Vector2(randf_range(-16, 16), randf_range(-26, 26))
				canvas.add("beam", 0.22, {"from": from, "to": spot, "color": Color("fff0b8")}, i * 0.05)
				canvas.add("hole", 1.5, {"pos": spot}, i * 0.05)
			canvas.smoke(from + (to - from).normalized() * 46, Color("9c9590"))
		CardDB.PRAGA:
			for i in 7 + power * 2:
				canvas.add("tendril", 0.75, {"from": from, "to": to + Vector2(randf_range(-28, 28), randf_range(-42, 42)),
					"color": color.lightened(randf() * 0.4), "bend": randf_range(-58, 58)}, i * 0.02)
			canvas.add("ring", 0.6, {"pos": to, "r": 72.0, "color": color, "w": 5.0}, 0.12)
			canvas.smoke(to, Color("74a03a"))
		_:
			for i in 2 + power:
				canvas.add("ring", 0.55, {"pos": to, "r": 64.0 + i * 24, "color": color, "w": 7.0 - i}, i * 0.07)
			canvas.add("lid", 0.9, {"pos": to, "color": color})
			canvas.smoke(to + Vector2(0, 40), Color("8d63c0"))
	canvas.sparks(to, color, 26 + power * 14, 150.0)
	if Settings.shake:
		canvas.add("screen", 0.22, {"color": Color(color.lightened(0.3), 0.16 + 0.04 * power)})


func clash(at: Vector2) -> void:
	canvas.add("flash", 0.18, {"pos": at, "r": 38.0, "color": Color("fff4d6")})
	canvas.add("ring", 0.4, {"pos": at, "r": 58.0, "color": Color("fff4d6"), "w": 3.0})
	canvas.sparks(at, Color("ffe78a"), 34, 180.0)


## Alma arrancada do tambor: sobe e se desfaz.
func wisp(at: Vector2, delay: float) -> void:
	canvas.add("wisp", 1.5, {"pos": at, "sway": randf_range(0.0, TAU)}, delay)


func popup(text: String, at: Vector2, color: Color) -> void:
	var l := UIKit.label(text, 3, color)
	l.add_theme_font_override("font", PixelFont.font())
	l.add_theme_color_override("font_shadow_color", Color("0b070c"))
	canvas.add_child(l)
	l.size = Vector2(80, 38)
	l.position = at - l.size / 2
	l.pivot_offset = l.size / 2
	l.scale = Vector2(0.3, 0.3)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.5)
	tw.tween_property(l, "modulate:a", 0.0, 0.4)
	tw.parallel().tween_property(l, "position:y", l.position.y - 18, 0.4)
	tw.tween_callback(l.queue_free)


class FxCanvas extends Node2D:
	const SKULL := preload("res://assets/art/icons/caveira.png")
	var items: Array[Dictionary] = []

	func add(kind: String, dur: float, data: Dictionary, delay := 0.0) -> void:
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

	func sparks(at: Vector2, color: Color, amount: int, speed: float) -> void:
		var p := _burst(at, amount, 0.8, color.lightened(0.4), color)
		p.gravity = Vector2(0, 240)
		p.initial_velocity_min = speed * 0.3
		p.initial_velocity_max = speed
		p.scale_amount_min = 1
		p.scale_amount_max = 3

	func smoke(at: Vector2, color: Color) -> void:
		var p := _burst(at, 14, 1.1, Color(color, 0.7), color)
		p.gravity = Vector2(0, -30)
		p.initial_velocity_min = 5
		p.initial_velocity_max = 30
		p.scale_amount_min = 3
		p.scale_amount_max = 7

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
				"screen":
					var c: Color = it["color"]
					draw_rect(Rect2(-20, -20, 4000, 4000), Color(c, c.a * fade))
				"flash":
					var points := PackedVector2Array()
					for i in 16:
						var r: float = float(it["r"]) * (1.0 if i % 2 == 0 else 0.35) * (0.7 + 0.3 * k)
						points.append(it["pos"] + Vector2.from_angle(i * TAU / 16.0 + 0.2) * r)
					draw_colored_polygon(points, Color(it["color"], fade))
					draw_circle(it["pos"], float(it["r"]) * 0.3, Color(1, 1, 1, fade))
				"beam":
					var from: Vector2 = it["from"]
					var to: Vector2 = it["to"]
					var tail := from.lerp(to, minf(1.0, k * 1.3))
					draw_line(tail, to, Color(it["color"], fade * 0.35), 7.0)
					draw_line(tail, to, Color(it["color"], fade), 2.0)
				"hole":
					var p: Vector2 = (it["pos"] as Vector2).round()
					var a := minf(1.0, fade * 3.0)
					for i in 7:
						var dir := Vector2.from_angle(i * TAU / 7.0 + p.x)
						draw_line(p, p + dir * (7.0 + 4.0 * (i % 3)), Color(0.04, 0.03, 0.05, a * 0.85), 1.0)
					draw_circle(p, 4.5, Color(0.37, 0.2, 0.12, a))
					draw_circle(p, 3.0, Color(0.04, 0.03, 0.05, a))
				"ring":
					draw_arc(it["pos"], float(it["r"]) * sqrt(k), 0, TAU, 48, Color(it["color"], fade), maxf(1.0, float(it["w"]) * fade))
				"tendril":
					var from: Vector2 = it["from"]
					var to: Vector2 = it["to"]
					var side := (to - from).orthogonal().normalized() * float(it["bend"])
					var reach := minf(1.0, k * 2.6)
					var line := PackedVector2Array()
					for i in 19:
						var s := i / 18.0 * reach
						line.append(from.lerp(to, s) + side * sin(s * PI) + Vector2(0, sin(s * 22.0 + t * 14.0) * 3.0))
					draw_polyline(line, Color(it["color"], fade), 1.0 + 2.0 * fade)
				"lid":
					var s := lerpf(0.8, 0.46, minf(1.0, k * 8.0))
					var shape := PackedVector2Array()
					for v: Vector2 in [Vector2(-45, -120), Vector2(45, -120), Vector2(85, -60), Vector2(55, 125), Vector2(-55, 125), Vector2(-85, -60)]:
						shape.append(it["pos"] + v * s)
					draw_colored_polygon(shape, Color(it["color"], 0.4 * fade))
					shape.append(shape[0])
					draw_polyline(shape, Color(it["color"], fade), 3.0)
					var c: Vector2 = it["pos"]
					draw_line(c + Vector2(0, -34), c + Vector2(0, 22), Color("ffe78a", fade), 4.0)
					draw_line(c + Vector2(-14, -16), c + Vector2(14, -16), Color("ffe78a", fade), 4.0)
				"wisp":
					var p: Vector2 = it["pos"] + Vector2(sin(t * 5.0 + float(it["sway"])) * 9.0 * k, -78.0 * k)
					draw_circle(p, 12, Color(0.37, 0.84, 0.77, 0.25 * fade))
					for n in 3:
						draw_circle(p + Vector2(sin(t * 9.0 + n) * 3.0, 9 + n * 5), 4.0 - n, Color(0.37, 0.84, 0.77, 0.5 * fade))
					draw_texture(SKULL, (p - Vector2(8, 8)).round(), Color(0.83, 1.0, 0.94, fade))
