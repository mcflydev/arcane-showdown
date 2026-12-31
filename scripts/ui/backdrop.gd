class_name Backdrop
extends Control
## Última Graça em camadas com profundidade. No duelo, a câmera senta à mesa.

const ART := "res://assets/art/scene/"
const LAYER_WIDTH := 960.0
const TABLE := 226.0

var at_table := 0.0
var glide: Tween
var clock := 0.0
var drift := Vector2.ZERO
var sky := ColorRect.new()
var sky_mat := ShaderMaterial.new()
var layers := {}
var flames: Array[Sprite2D] = []
var lights: Array[Sprite2D] = []
var embers := CPUParticles2D.new()


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky_mat.shader = preload("res://shaders/sky.gdshader")
	sky.material = sky_mat
	sky.set_anchors_preset(Control.PRESET_FULL_RECT)
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sky)
	for id: String in ["sun", "far", "town", "near", "table"]:
		layers[id] = _sprite(id)
	for i in 2:
		_sprite("candle").name = "Candle%d" % i
		var flame := _sprite("flame")
		flame.hframes = 4
		flames.append(flame)
		var light := _sprite("light")
		light.centered = true
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		light.material = add
		lights.append(light)
	embers.amount = 70
	embers.lifetime = 9.0
	embers.preprocess = 9.0
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.direction = Vector2(0.4, -1)
	embers.gravity = Vector2.ZERO
	embers.initial_velocity_min = 12
	embers.initial_velocity_max = 38
	embers.scale_amount_min = 1
	embers.scale_amount_max = 2
	embers.color = Color("ffb04a", 0.85)
	add_child(embers)


func _sprite(id: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(ART + id + ".png")
	s.centered = false
	add_child(s)
	return s


func sit(yes: bool) -> void:
	if glide:
		glide.kill()
	glide = create_tween()
	glide.tween_property(self, "at_table", 1.0 if yes else 0.0, 0.8) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)


func _process(delta: float) -> void:
	clock += delta
	var m := (get_local_mouse_position() / size.max(Vector2.ONE) - Vector2(0.5, 0.5)).clampf(-0.5, 0.5)
	drift = drift.lerp(m, 1.0 - exp(-3.0 * delta))
	var w := size.x
	var h := size.y
	var up := at_table * 190.0
	var x := (w - LAYER_WIDTH) / 2.0
	var sun := Vector2(w / 2 - 90 - drift.x * 6, -8 - at_table * 30 - drift.y * 3).round()
	layers["sun"].position = sun
	layers["far"].position = Vector2(x - drift.x * 14, h - 176 - up * 0.8).round()
	layers["town"].position = Vector2(x - drift.x * 30, h - 220 - up).round()
	layers["near"].position = Vector2(x - drift.x * 58, h - 128 - up * 1.1 - drift.y * 6).round()
	layers["table"].position = Vector2(x - drift.x * 20, h - TABLE * at_table).round()
	sky_mat.set_shader_parameter("area", size)
	sky_mat.set_shader_parameter("sun", sun + Vector2(90, 90))
	sky_mat.set_shader_parameter("horizon", h - 90.0 - up)
	for i in 2:
		var side := 16.0 if i == 0 else w - 42.0
		var foot := Vector2(side - drift.x * 24, h - TABLE * at_table - 26).round()
		var candle: Sprite2D = get_node("Candle%d" % i)
		candle.position = foot
		flames[i].position = foot + Vector2(7, -9)
		flames[i].frame = int(clock * 9.0 + i * 2) % 4
		var beat := 0.85 + 0.1 * sin(clock * 7.0 + i) + 0.05 * sin(clock * 17.0 + i * 3)
		lights[i].position = foot + Vector2(13, 0)
		lights[i].scale = Vector2(1.5, 1.5)
		lights[i].modulate.a = snappedf(beat, 0.08) * at_table
		for s: Sprite2D in [candle, flames[i]]:
			s.visible = at_table > 0.02
	embers.position = Vector2(w / 2, h)
	embers.emission_rect_extents = Vector2(w / 2, 20)
