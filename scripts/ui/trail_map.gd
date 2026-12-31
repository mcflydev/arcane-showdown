class_name TrailMap
extends Control
## O mapa de Santa Agonia: trilhas em 2D, paradas à escolha e o boneco 3D que anda por elas.
## Só desenha e recolhe a escolha. O mapa em si vem de RunState.

signal picked(lane: int)                 # o jogador escolheu; o boneco começa a andar
signal arrived(lane: int)                # chegou na parada
signal looked(night: int, lane: int)     # parada sob o mouse ou em foco

const AREA := Vector2(1280, 720)
const LEFT := 150.0
const STEP := 163.0
const TOP := 190.0
const LANE := 136.0
const GATE := Vector2(46, 326)           # entrada da cidade, onde a jornada começa
const SPEED := 92.0
const ROAD := Color("b08e6c")
const ART := "res://assets/art/"

var run: RunState
var spots: Array[Dictionary] = []        # noite -> {trilha: posição}
var roads := {}                          # "noite/de/para" -> Curve2D
var stops := {}                          # "noite/trilha" -> Button
var props: Array[Dictionary] = []
var board := Control.new()               # 1280 x 720, sempre no meio da tela
var doll: HeroDoll
var aim := -1                            # trilha em foco
var busy := false
var clock := 0.0


func _init(state: RunState) -> void:
	run = state
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var ground := TextureRect.new()
	ground.texture = load(ART + "scene/trilha.webp")
	ground.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ground.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	ground.set_anchors_preset(Control.PRESET_FULL_RECT)
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ground)
	board.custom_minimum_size = AREA
	board.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.draw.connect(_paint)
	add_child(board)
	_plot()
	_scatter()
	for night in run.map.size():
		for lane: int in run.map[night]:
			_build_stop(night, lane)
	_place_doll()


func _ready() -> void:
	var open := run.options()
	_aim_at(open[open.size() / 2])


# --- Traçado ---

func _plot() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = run.seed_value
	for night in run.map.size():
		var column := {}
		for lane: int in run.map[night]:
			column[lane] = Vector2(LEFT + night * STEP, TOP + lane * LANE) + Vector2(rng.randf_range(-16, 16), rng.randf_range(-20, 20))
		spots.append(column)
	spots[-1][RunState.BOSS_LANE] = Vector2(LEFT + 6 * STEP + 24, TOP + LANE)
	for lane: int in run.map[0]:
		roads["-1/0/%d" % lane] = _curve(GATE, spots[0][lane], rng)
	for night in run.map.size() - 1:
		for lane: int in run.map[night]:
			for to: int in run.map[night][lane]["next"]:
				roads["%d/%d/%d" % [night, lane, to]] = _curve(spots[night][lane], spots[night + 1][to], rng)


func _curve(a: Vector2, b: Vector2, rng: RandomNumberGenerator) -> Curve2D:
	var c := Curve2D.new()
	var reach := (b.x - a.x) * 0.42
	c.add_point(a, Vector2.ZERO, Vector2(reach, rng.randf_range(-16, 16)))
	c.add_point(b, Vector2(-reach, rng.randf_range(-16, 16)))
	return c


## Árvores, túmulos e casas nos vãos, longe das trilhas e das paradas.
func _scatter() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = run.seed_value + 1
	var kinds: Array[String] = ["arvore", "arvore", "tumulos", "tumulos", "cranio", "casa", "arvore", "tumulos"]
	for i in 420:
		if props.size() >= 24:
			break
		var kind := kinds[props.size() % kinds.size()]
		var tall := 104.0 if kind == "casa" else (54.0 if kind == "cranio" else 78.0)
		var at := Vector2(rng.randf_range(20, 1260), rng.randf_range(122, 556))
		var clear := true
		for column in spots:
			for lane: int in column:
				var gap: Vector2 = (at - Vector2(0, tall * 0.4) - column[lane]).abs()
				clear = clear and (gap.x > 66 or gap.y > 62 + tall * 0.3)
		for key: String in roads:
			var near: Vector2 = roads[key].get_closest_point(at)
			clear = clear and (absf(near.x - at.x) > 34 or near.y > at.y + 14 or near.y < at.y - tall)
		for other in props:
			clear = clear and other["at"].distance_to(at) > 74
		if clear:
			props.append({"at": at, "tall": tall, "art": load(ART + "map/%s.webp" % kind), "flip": rng.randf() < 0.5})
	props.append({"at": spots[-1][RunState.BOSS_LANE] + Vector2(62, -40), "tall": 176.0, "art": load(ART + "map/igreja.webp"), "flip": false})
	props.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["at"].y < b["at"].y)


# --- Pintura ---

func _paint() -> void:
	var open := run.options()
	var from := run.path[run.stage - 1] if run.stage > 0 else 0
	for pass_n in 3:
		for key: String in roads:
			var way := key.split("/")
			var night := int(way[0])
			var walked := night < run.stage - 1 and (night < 0 or run.path[night] == int(way[1])) and run.path[night + 1] == int(way[2])
			var ready := night == run.stage - 1 and (night < 0 or int(way[1]) == from) and open.has(int(way[2]))
			_paint_road(roads[key].get_baked_points(), pass_n, walked, ready, ready and int(way[2]) == aim)
	for p in props:
		var box := Rect2(p["at"] - Vector2(p["tall"] / 2, p["tall"]), Vector2(p["tall"], p["tall"]))
		board.draw_set_transform(p["at"], 0.0, Vector2(1.0, 0.3))
		board.draw_circle(Vector2.ZERO, p["tall"] * 0.34, Color(0.05, 0.03, 0.06, 0.35))
		board.draw_set_transform(Vector2.ZERO)
		if p["flip"]:
			box = Rect2(box.position, Vector2(-box.size.x, box.size.y))
		board.draw_texture_rect(p["art"], box, false, Color(0.82, 0.76, 0.84))


## Terra batida em três camadas: borda, chão e as marcas de roda por cima.
func _paint_road(points: PackedVector2Array, pass_n: int, walked: bool, ready: bool, aimed: bool) -> void:
	var life := 1.0 if ready else (0.72 if walked else 0.52)
	match pass_n:
		0:
			board.draw_polyline(points, Color(0.09, 0.055, 0.08, 0.6), 31.0, true)
			if aimed:
				board.draw_polyline(points, Color(UIKit.BRASS, 0.5 + 0.2 * sin(clock * 4.0)), 35.0, true)
		1: board.draw_polyline(points, Color("574049").lerp(ROAD, (life - 0.4) / 0.6), 25.0, true)
		2:
			for i in points.size():
				var ahead := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
				var side := ahead.orthogonal()
				# Marcas de roda gastas, com falhas, e pedras na borda.
				var grain := absf(sin(points[i].x * 12.9898 + points[i].y * 78.233) * 43758.5453)
				grain -= floorf(grain)
				if i % 2 == 0:
					for rut: float in [-5.5, 5.5]:
						if grain > 0.25:
							board.draw_line(points[i] + side * rut - ahead * 3, points[i] + side * rut + ahead * 3, Color(0.13, 0.08, 0.09, 0.42), 2.0, true)
				if grain > 0.72:
					board.draw_circle(points[i] + side * (12.0 if grain > 0.86 else -12.0), 1.5 + 2.4 * (grain - 0.7) * 3.0, Color(0.16, 0.11, 0.14, 0.75), true, -1.0, true)
			if walked:
				_paint_steps(points)
			elif ready:
				# Brasas que correm para onde dá para ir.
				for n in 4:
					var t := fposmod(clock * 0.35 + n / 4.0, 1.0)
					var at := points[clampi(int(t * points.size()), 0, points.size() - 1)]
					board.draw_circle(at, 3.6 if aimed else 2.6, Color(UIKit.BONE if aimed else UIKit.BRASS, sin(t * PI) * 0.95), true, -1.0, true)


func _paint_steps(points: PackedVector2Array) -> void:
	for i in range(3, points.size() - 2, 3):
		var ahead := (points[i + 1] - points[i - 1]).normalized()
		var foot := points[i] + ahead.orthogonal() * (4.0 if (i / 3) % 2 == 0 else -4.0)
		board.draw_set_transform(foot, ahead.angle(), Vector2(1.0, 0.55))
		board.draw_circle(Vector2.ZERO, 4.2, Color(0.12, 0.06, 0.09, 0.8), true, -1.0, true)
	board.draw_set_transform(Vector2.ZERO)


# --- Paradas ---

func _build_stop(night: int, lane: int) -> void:
	var node: Dictionary = run.map[night][lane]
	var kind: String = node["kind"]
	var side := 112.0 if kind == "chefe" else (82.0 if node.has("enemy") else 70.0)
	var b := Button.new()
	b.size = Vector2(side, side)
	b.position = spots[night][lane] - b.size / 2
	b.pivot_offset = b.size / 2
	for state: String in ["normal", "hover", "pressed", "disabled", "hover_pressed", "focus"]:
		b.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var open := night == run.stage and run.options().has(lane)
	var past := night < run.stage
	var mine := past and run.path[night] == lane
	b.draw.connect(func() -> void: _paint_stop(b, kind, open, night, lane, mine))
	var pic: TextureRect
	if node.has("enemy"):
		pic = UIKit.face(node["enemy"], side)
	else:
		pic = UIKit.icon("fogueira" if kind == "fogueira" else "obolo", side * 0.64, UIKit.BONE if kind == "fogueira" else Color.WHITE)
	pic.size = pic.custom_minimum_size
	pic.position = (b.size - pic.size) / 2
	if past:
		pic.modulate = Color(0.42, 0.34, 0.40)
	elif not open:
		pic.modulate = Color(0.70, 0.64, 0.72)
	b.add_child(pic)
	if mine and node.has("enemy"):
		b.add_child(_badge("caveira", side, UIKit.BLOOD))
	elif not past and node.has("enemy") and run.is_rematch(node["enemy"]):
		b.add_child(_badge("caveira", side, UIKit.ARCANE))
	b.focus_mode = Control.FOCUS_ALL if open else Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if open else Control.CURSOR_ARROW
	b.set_meta("open", open)
	b.mouse_entered.connect(func() -> void:
		if open and not busy:
			b.grab_focus(true)
		looked.emit(night, lane))
	b.mouse_exited.connect(func() -> void:
		if not open and not busy:
			looked.emit(run.stage, aim))
	b.focus_entered.connect(_aim_at.bind(lane))
	b.pressed.connect(func() -> void:
		if open:
			walk(lane))
	board.add_child(b)
	stops["%d/%d" % [night, lane]] = b


func _badge(id: String, side: float, tint: Color) -> Control:
	var mark := UIKit.icon(id, 34, tint)
	mark.size = Vector2(34, 34)
	mark.position = Vector2(side - 30, side - 32)
	return mark


## Aro da parada: latão para duelo, vinho para elite, violeta para o vendedor.
func _paint_stop(b: Button, kind: String, open: bool, night: int, lane: int, mine: bool) -> void:
	var middle := b.size / 2
	var r := b.size.x / 2
	var tint := UIKit.BRASS
	match kind:
		"elite", "chefe": tint = UIKit.BLOOD
		"mercador": tint = UIKit.ARCANE
		"fogueira": tint = Color("e39a55")
	if night < run.stage and not mine:
		tint = Color("5d5560")
	b.draw_circle(middle + Vector2(0, 5), r + 4, Color(0.04, 0.025, 0.05, 0.55), true, -1.0, true)
	if open:
		var pulse := 0.5 + 0.5 * sin(clock * 3.4 + lane)
		var hot := lane == aim
		b.draw_circle(middle, r + 9 + (3.0 * pulse if hot else 0.0), Color(tint, 0.42 if hot else 0.16 + 0.12 * pulse), true, -1.0, true)
	b.draw_circle(middle, r + 2, Color("17111b"), true, -1.0, true)
	b.draw_arc(middle, r + 1, 0, TAU, 48, tint if open or mine else Color(tint * 0.62, 1.0), 3.5 if kind != "chefe" else 5.0, true)
	if kind == "elite":
		# Coroa de pregos: elite se reconhece também pela forma.
		for i in 12:
			var out := Vector2.from_angle(i * TAU / 12)
			b.draw_line(middle + out * (r + 1), middle + out * (r + 9), tint if open or mine else Color(tint * 0.62, 1.0), 3.5, true)


func _aim_at(lane: int) -> void:
	if busy:
		return
	aim = lane
	for l in run.options():
		var b: Button = stops["%d/%d" % [run.stage, l]]
		b.create_tween().tween_property(b, "scale", Vector2.ONE * (1.13 if l == lane else 1.0), 0.16) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	looked.emit(run.stage, lane)


## Parada em foco, para a tela devolver o foco depois da pausa.
func focus_stop() -> void:
	if busy:
		return
	(stops["%d/%d" % [run.stage, aim]] as Button).grab_focus(true)


# --- O boneco ---

func _place_doll() -> void:
	doll = HeroDoll.new(run.hero)
	doll.z_index = 3
	board.add_child(doll)
	var at := GATE if run.stage == 0 else spots[run.stage - 1][run.path[run.stage - 1]] as Vector2
	_stand(at)
	doll.heading = 0.55


func _stand(at: Vector2) -> void:
	doll.position = at + Vector2(0, 10) - HeroDoll.FEET


func walk(lane: int) -> void:
	if busy:
		return
	busy = true
	aim = lane
	picked.emit(lane)
	for key: String in stops:
		(stops[key] as Button).focus_mode = Control.FOCUS_NONE
	var from := run.path[run.stage - 1] if run.stage > 0 else 0
	var road: Curve2D = roads["%d/%d/%d" % [run.stage - 1, from, lane]]
	var long := road.get_baked_length()
	# Para na beira da parada, sem tapar o rosto de quem espera.
	var goal := long - (74.0 if run.stage == RunState.NIGHTS.size() - 1 else 56.0)
	create_tween().tween_property(doll, "walking", 1.0, 0.15)
	var last := {"foot": 0}
	var tw := create_tween()
	tw.tween_method(func(far: float) -> void:
		var at := road.sample_baked(far)
		var ahead := road.sample_baked(minf(far + 6.0, long)) - at
		_stand(at)
		doll.heading = 1.25 - ahead.angle() * 0.9
		var foot := int(far / 30.0)
		if foot != last["foot"]:
			last["foot"] = foot
			Sfx.play("step", -8.0), 0.0, goal, goal / SPEED)
	tw.tween_property(doll, "walking", 0.0, 0.12)
	tw.tween_interval(0.12)
	tw.tween_callback(func() -> void: arrived.emit(lane))


func _process(delta: float) -> void:
	clock += delta
	board.queue_redraw()
	for lane in run.options() if not busy else []:
		(stops["%d/%d" % [run.stage, lane]] as Button).queue_redraw()
