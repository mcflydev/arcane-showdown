class_name CardFace
extends Control
## Imagem de uma carta como objeto em 3D: inclina com o mouse, balança e gira.

const SHADER := preload("res://shaders/card.gdshader")
const PAD := 20.0        # folga em volta, para a carta girar sem ser cortada

var spin := 0.0          # giro completo, usado ao virar a carta (radianos)
var glow := 0.0
var dim := 0.0
var lively := true
var look := Vector2.ZERO
var phase := randf() * TAU
var clock := 0.0
var art := TextureRect.new()
var mat := ShaderMaterial.new()
var shade := StyleBoxFlat.new()


func _init(texture: Texture2D, box := CardArt.SIZE) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = box
	custom_minimum_size = box
	mat.shader = SHADER
	mat.set_shader_parameter("card", box)
	mat.set_shader_parameter("canvas", box + Vector2(PAD, PAD) * 2)
	art.material = mat
	art.texture = texture
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.position = -Vector2(PAD, PAD)
	art.size = box + Vector2(PAD, PAD) * 2
	add_child(art)
	shade.bg_color = Color(0.01, 0.008, 0.02, 0.45)
	shade.set_corner_radius_all(8)
	shade.shadow_color = Color(0.01, 0.008, 0.02, 0.3)
	shade.shadow_size = 7


## Vira a carta: some de lado e volta com a outra imagem.
func flip_to(texture: Texture2D, sec: float) -> void:
	var tw := create_tween()
	tw.tween_property(self, "spin", PI * 0.49, sec * 0.45).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(func() -> void:
		art.texture = texture
		spin = -PI * 0.49)
	tw.tween_property(self, "spin", 0.0, sec * 0.55).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


func _process(delta: float) -> void:
	clock += delta
	var goal := Vector2(sin(clock * 1.1 + phase) * 0.035, cos(clock * 0.8 + phase) * 0.06)
	if lively:
		var m := (get_local_mouse_position() - size / 2) / (size / 2)
		if absf(m.x) < 1.0 and absf(m.y) < 1.0:
			goal = Vector2(-m.y * 0.24, m.x * 0.30)
	look = look.lerp(goal, 1.0 - exp(-12.0 * delta))
	mat.set_shader_parameter("rot", look + Vector2(0, spin))
	mat.set_shader_parameter("glow", glow)
	mat.set_shader_parameter("dim", dim)
	queue_redraw()


func _draw() -> void:
	# Sombra no tampo: desliza para o lado oposto da inclinação.
	var w := maxf(size.x * absf(cos(spin)) - 8.0, 2.0)
	var at := Vector2((size.x - w) / 2 + 4 - look.y * 24, 10 + look.x * 18)
	draw_style_box(shade, Rect2(at, Vector2(w, size.y - 6)))
