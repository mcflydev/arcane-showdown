class_name Backdrop
extends Control
## Lugares de Última Graça. No duelo, o tampo da mesa sobe na frente do cenário.

const ART := "res://assets/art/scene/"
## Onde cada rival espera por você.
const PLACES := {
	"coveiro": "cemiterio", "bandoleiro": "mina", "viuva": "forca", "oco": "floresta",
	"xerife": "rua", "madre": "igreja", "carrasco": "forca", "barao": "saloon",
}

var place := ""
var at_table := 0.0
var glide: Tween
var drift := Vector2.ZERO
var view := TextureRect.new()
var mat := ShaderMaterial.new()
var table := TextureRect.new()
var dust := CPUParticles2D.new()


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	mat.shader = preload("res://shaders/scene.gdshader")
	view.material = mat
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	for pic: TextureRect in [view, table]:
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(pic)
	table.texture = load(ART + "mesa.webp")
	table.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	table.visible = false
	table.self_modulate = Color(0.80, 0.74, 0.82)
	dust.amount = 22
	dust.lifetime = 14.0
	dust.preprocess = 14.0
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust.direction = Vector2(1, -0.2)
	dust.gravity = Vector2.ZERO
	dust.initial_velocity_min = 6
	dust.initial_velocity_max = 22
	dust.scale_amount_min = 1.0
	dust.scale_amount_max = 2.4
	dust.color = Color("c9b79c", 0.32)
	add_child(dust)


## id vazio mantém o lugar atual.
func go(id: String, seated := false) -> void:
	if id != "" and id != place:
		place = id
		view.texture = load(ART + id + ".webp")
		mat.set_shader_parameter("depth_map", load(ART + id + "_mapa.png"))
	mat.set_shader_parameter("dark", 0.18 if seated else 0.0)
	if glide:
		glide.kill()
	if seated:
		at_table = 0.0
		glide = create_tween()
		glide.tween_property(self, "at_table", 1.0, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		at_table = 0.0


func _process(delta: float) -> void:
	var m := (get_local_mouse_position() / size.max(Vector2.ONE) - Vector2(0.5, 0.5)).clampf(-0.5, 0.5)
	drift = drift.lerp(m, 1.0 - exp(-3.0 * delta))
	mat.set_shader_parameter("area", size)
	mat.set_shader_parameter("drift", drift)
	table.visible = at_table > 0.01
	table.size = size * 1.04
	table.position = Vector2(-0.02 * size.x - drift.x * 26, size.y * 0.55 * (1.0 - at_table) - 0.02 * size.y)
	dust.position = size / 2
	dust.emission_rect_extents = size / 2
