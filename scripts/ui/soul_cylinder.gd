class_name SoulCylinder
extends SubViewportContainer
## Tambor de revólver em 3D, exibido em baixa resolução para virar pixel art.
## Cada câmara guarda uma alma; perder alma apaga a caveira e gira o tambor.

const CHAMBERS := 6
const SKULL := preload("res://assets/art/icons/caveira.png")

var souls := 0
var turn := 0.0
var glow: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var view := SubViewport.new()
var camera := Camera3D.new()
var tilt := Node3D.new()
var drum := Node3D.new()
var skulls: Array[MeshInstance3D] = []
var wells: Array[StandardMaterial3D] = []
var clock := randf() * 10.0


func _init(diameter := 78) -> void:
	custom_minimum_size = Vector2(diameter, diameter)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/pixel3d.gdshader")
	material = mat
	view.size = Vector2i(diameter, diameter)
	view.transparent_bg = true
	view.own_world_3d = true
	view.gui_disable_input = true
	add_child(view)
	_build()


func _build() -> void:
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 2.42
	camera.position.z = 5.0
	view.add_child(camera)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("6a5a78")
	env.environment.ambient_light_energy = 0.45
	view.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -48, 0)
	sun.light_color = Color("ffbe7a")
	sun.light_energy = 2.3
	view.add_child(sun)
	view.add_child(tilt)
	tilt.add_child(drum)

	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color("77706f")
	steel.roughness = 0.35
	steel.metallic_specular = 1.0
	var body := CSGCombiner3D.new()
	body.add_child(_rod(1.12, 0.9, Vector3.ZERO, steel, 28))
	for i in CHAMBERS:
		var a := i * TAU / CHAMBERS
		body.add_child(_rod(0.3, 2.0, Vector3(sin(a), cos(a), 0) * 0.64, steel, 14, true))
		var b := a + TAU / CHAMBERS / 2.0
		body.add_child(_rod(0.17, 2.0, Vector3(sin(b), cos(b), 0) * 1.16, steel, 10, true))
	body.add_child(_rod(0.16, 0.25, Vector3(0, 0, 0.5), steel, 12))
	drum.add_child(body)

	for i in CHAMBERS:
		var a := i * TAU / CHAMBERS
		var spot := Vector3(sin(a), cos(a), 0) * 0.64
		var well := StandardMaterial3D.new()
		well.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		well.albedo_color = Color("0b070c")
		wells.append(well)
		var floor_disc := MeshInstance3D.new()
		var disc := CylinderMesh.new()
		disc.top_radius = 0.31
		disc.bottom_radius = 0.31
		disc.height = 0.05
		disc.material = well
		floor_disc.mesh = disc
		floor_disc.rotation.x = PI / 2
		floor_disc.position = spot + Vector3(0, 0, 0.12)
		drum.add_child(floor_disc)
		var skull := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(0.5, 0.5)
		var ghost := StandardMaterial3D.new()
		ghost.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ghost.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		ghost.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		ghost.albedo_texture = SKULL
		quad.material = ghost
		skull.mesh = quad
		skull.position = spot + Vector3(0, 0, 0.36)
		drum.add_child(skull)
		skulls.append(skull)


func _rod(radius: float, height: float, at: Vector3, mat: Material, sides: int, cut := false) -> CSGCylinder3D:
	var c := CSGCylinder3D.new()
	c.radius = radius
	c.height = height
	c.sides = sides
	c.rotation.x = PI / 2
	c.position = at
	c.material = mat
	if cut:
		c.operation = CSGShape3D.OPERATION_SUBTRACTION
	return c


func _process(delta: float) -> void:
	clock += delta
	tilt.rotation = Vector3(0.3 + sin(clock * 0.9) * 0.08, sin(clock * 0.7) * 0.22, 0)
	drum.rotation.z = -turn
	for i in CHAMBERS:
		skulls[i].rotation.z = turn
		var g := glow[i]
		var flicker := 1.0 + 0.12 * sin(clock * 6.0 + i * 1.9) * g
		var mat: StandardMaterial3D = (skulls[i].mesh as QuadMesh).material
		mat.albedo_color = Color("3a2f3a").lerp(Color("d9fff4"), g) * Color(flicker, flicker, flicker)
		wells[i].albedo_color = Color("0b070c").lerp(Color("1c8a94"), g) * Color(flicker, flicker, flicker)


func set_souls(value: int, animate := true) -> void:
	var before := souls
	souls = clampi(value, 0, CHAMBERS)
	if not animate:
		for i in CHAMBERS:
			glow[i] = 1.0 if i < souls else 0.0
		return
	if before == souls:
		return
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "turn", turn + (souls - before) * TAU / CHAMBERS, 0.6) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for i in CHAMBERS:
		tw.tween_method(_set_glow.bind(i), glow[i], 1.0 if i < souls else 0.0, 0.7)


func _set_glow(v: float, i: int) -> void:
	glow[i] = v


## Centro da câmara i, em coordenadas deste controle.
func chamber_point(i: int) -> Vector2:
	var a := turn + i * TAU / CHAMBERS
	return size / 2 + Vector2(sin(a), -cos(a)) * 0.64 * size.y / camera.size
