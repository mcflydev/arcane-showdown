class_name CardFace
extends Control
## Imagem de uma carta como objeto em 3D: inclina com o mouse, balança e gira.

const SHADER := preload("res://shaders/card.gdshader")

var spin := 0.0          # giro completo, usado ao virar a carta (radianos)
var glow := 0.0
var dim := 0.0
var lively := true
var look := Vector2.ZERO
var phase := randf() * TAU
var clock := 0.0
var art := TextureRect.new()
var mat := ShaderMaterial.new()


func _init(texture: Texture2D) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	mat.shader = SHADER
	art.material = mat
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.position = -Vector2(CardArt.PAD, CardArt.PAD)
	add_child(art)
	set_texture(texture)


func set_texture(texture: Texture2D) -> void:
	art.texture = texture
	art.size = texture.get_size()
	size = texture.get_size() - Vector2(CardArt.PAD, CardArt.PAD) * 2
	custom_minimum_size = size
	mat.set_shader_parameter("canvas", texture.get_size())


## Vira a carta: some de lado e volta com a outra imagem.
func flip_to(texture: Texture2D, sec: float) -> void:
	var tw := create_tween()
	tw.tween_property(self, "spin", PI * 0.49, sec * 0.45).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(func() -> void:
		set_texture(texture)
		spin = -PI * 0.49)
	tw.tween_property(self, "spin", 0.0, sec * 0.55).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


func _process(delta: float) -> void:
	clock += delta
	var goal := Vector2(sin(clock * 1.3 + phase) * 0.05, cos(clock * 1.0 + phase) * 0.09)
	if lively:
		var m := (get_local_mouse_position() - size / 2) / (size / 2)
		if absf(m.x) < 1.0 and absf(m.y) < 1.0:
			goal = Vector2(-m.y * 0.30, m.x * 0.38)
	look = look.lerp(goal, 1.0 - exp(-12.0 * delta))
	mat.set_shader_parameter("rot", look + Vector2(0, spin))
	mat.set_shader_parameter("glow", glow)
	mat.set_shader_parameter("dim", dim)
	queue_redraw()


func _draw() -> void:
	# Sombra no tampo: desliza para o lado oposto da inclinação.
	var w := size.x * absf(cos(spin))
	var at := Vector2((size.x - w) / 2 + 3 - look.y * 14, 5 + look.x * 10)
	draw_rect(Rect2(at + Vector2(2, 0), Vector2(maxf(w - 4, 1), size.y)), Color(0, 0, 0, 0.42))
	draw_rect(Rect2(at + Vector2(0, 2), Vector2(w, size.y - 4)), Color(0, 0, 0, 0.42))
