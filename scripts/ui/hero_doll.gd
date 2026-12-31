class_name HeroDoll
extends SubViewportContainer
## Boneco 3D simples de cada personagem, para caminhar sobre o mapa em 2D.
## Feito de formas básicas, a partir do retrato: chapéu, casaco, rosto e arma.

const BOX := Vector2i(150, 170)      # tamanho na tela; os pés ficam em FEET
const FEET := Vector2(75, 148)
const SHARP := 2                     # desenha com o dobro de pontos e reduz

const LOOKS := {
	"pistoleiro": {"skin": "c9a48c", "coat": "4a3a5e", "trim": "7a5fb0", "scarf": "a52c44", "hat": "3a2f48",
		"band": "8a5fd6", "hair": "2b2230", "glow": "a47cff", "leg": "33293f"},
	"elfo": {"skin": "bdb4c4", "coat": "4f6257", "trim": "8fa58c", "scarf": "39473f", "hat": "4a4a3e",
		"band": "6f8f7a", "hair": "d9d6dc", "glow": "8fe0d0", "leg": "38423b"},
	"esqueleto": {"skin": "e6dcc0", "coat": "5e4a3c", "trim": "8b6c50", "scarf": "9c2c3e", "hat": "4b3a30",
		"band": "93cdc6", "hair": "e6dcc0", "glow": "7ff0e2", "leg": "d8cdb0"},
	"bruxo": {"skin": "bfa596", "coat": "3d3150", "trim": "9c3046", "scarf": "d2c6b4", "hat": "2f2640",
		"band": "9c3046", "hair": "a9a3a8", "glow": "a864ff", "leg": "2c2438"},
}

var hero := ""
var walking := 0.0                   # 0 parado, 1 andando
var heading := 0.0                   # para onde olha: 0 = de frente, positivo = direita
var clock := 0.0
var stage := SubViewport.new()
var body := Node3D.new()             # gira e balança
var torso := Node3D.new()
var head := Node3D.new()
var arms: Array[Node3D] = []
var legs: Array[Node3D] = []
var tails: Array[Node3D] = []
var flames: Array[Node3D] = []
var look: Dictionary


func _init(id: String) -> void:
	hero = id
	look = LOOKS[id]
	size = BOX
	custom_minimum_size = BOX
	pivot_offset = FEET
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	stretch = true
	stage.transparent_bg = true
	stage.own_world_3d = true
	stage.msaa_3d = Viewport.MSAA_4X
	stage.size = BOX * SHARP
	stage.size_2d_override = BOX
	add_child(stage)
	var eye := Camera3D.new()
	eye.projection = Camera3D.PROJECTION_ORTHOGONAL
	eye.size = 3.5
	eye.position = Vector3(0, 3.35, 7.0)
	eye.rotation_degrees.x = -15.0
	stage.add_child(eye)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -38, 0)
	sun.light_color = Color("ffe9cf")
	stage.add_child(sun)
	stage.add_child(body)
	body.add_child(torso)
	torso.add_child(head)
	_dress()


# --- Montagem ---

func _dress() -> void:
	# Pernas e botas, presas no quadril.
	for side: float in [-1.0, 1.0]:
		var leg := _joint(body, Vector3(0.17 * side, 0.78, 0))
		_part(leg, _tube(0.11 if hero != "esqueleto" else 0.06, 0.13 if hero != "esqueleto" else 0.06, 0.62), Vector3(0, -0.32, 0), "leg")
		_part(leg, _ball(Vector3(0.16, 0.11, 0.25)), Vector3(0, -0.66, 0.07), "hat")
		legs.append(leg)

	# Tronco e abas do casaco, que balançam no passo.
	_part(torso, _tube(0.30, 0.42, 0.72), Vector3(0, 1.13, 0), "coat")
	for side: float in [-1.0, 1.0]:
		var tail := _joint(torso, Vector3(0.2 * side, 0.86, -0.03))
		_part(tail, _tube(0.24, 0.34, 0.62), Vector3(0.03 * side, -0.28, -0.05), "coat").scale.z = 0.8
		tails.append(tail)
		_part(torso, _tube(0.035, 0.035, 0.62), Vector3(0.12 * side, 1.12, 0.36), "trim").rotation_degrees = Vector3(-9, 0, 5 * side)
		_part(torso, _ball(Vector3(0.2, 0.16, 0.2)), Vector3(0.37 * side, 1.42, 0), "coat")
	# Gola alta, aberta na frente.
	for deg: float in [-115.0, -65.0, 65.0, 115.0, 180.0]:
		var flap := _part(torso, _block(Vector3(0.3, 0.3, 0.06)), Vector3(sin(deg_to_rad(deg)) * 0.3, 1.6, cos(deg_to_rad(deg)) * 0.28), "coat")
		flap.rotation = Vector3(0, deg_to_rad(deg), 0)

	# Braços: o direito (à esquerda de quem vê) leva a arma ou o fogo.
	for side: float in [-1.0, 1.0]:
		var arm := _joint(torso, Vector3(0.43 * side, 1.42, 0))
		_part(arm, _tube(0.12, 0.14, 0.52), Vector3(0.03 * side, -0.26, 0), "coat")
		_part(arm, _ball(Vector3(0.1, 0.11, 0.1)), Vector3(0.04 * side, -0.58, 0), "skin" if hero != "pistoleiro" else "hat")
		arms.append(arm)

	# Cabeça grande, como de brinquedo.
	head.position.y = 1.86
	_part(head, _ball(Vector3(0.34, 0.36, 0.34)), Vector3.ZERO, "skin")
	_scarf()
	match hero:
		"pistoleiro": _silas()
		"elfo": _vaelith()
		"esqueleto": _sete_covas()
		"bruxo": _mordecai()


func _scarf() -> void:
	if hero == "bruxo":
		_part(torso, _ball(Vector3(0.12, 0.17, 0.09)), Vector3(0, 1.42, 0.33), "scarf")
		for y: float in [1.18, 0.98]:
			_part(torso, _ball(Vector3(0.06, 0.06, 0.04)), Vector3(0.17, y, 0.39), "trim")
		return
	_part(torso, _ring(0.17, 0.31), Vector3(0, 1.52, 0.02), "scarf")
	_part(torso, _wedge(0.24, 0.34), Vector3(0, 1.32, 0.33), "scarf").rotation_degrees = Vector3(12, 0, 180)


func _brim_hat(wide: float, tall: float, tilt: float) -> Node3D:
	var hat := _joint(head, Vector3(0, 0.23, -0.04))
	hat.rotation_degrees = Vector3(-15, 0, tilt)
	_part(hat, _tube(wide, wide * 0.93, 0.06), Vector3.ZERO, "hat")
	_part(hat, _tube(0.27, 0.36, tall), Vector3(0, tall * 0.5, 0), "hat")
	_part(hat, _tube(0.36, 0.375, 0.1), Vector3(0, 0.09, 0), "band")
	return hat


func _eyes(kind: String, width := 0.05) -> void:
	for side: float in [-1.0, 1.0]:
		_part(head, _ball(Vector3(width, 0.045, 0.03)), Vector3(0.13 * side, 0.02, 0.32), kind, false)


func _silas() -> void:
	_brim_hat(0.74, 0.4, -6)
	_eyes("ink")
	_part(head, _ball(Vector3(0.17, 0.09, 0.09)), Vector3(0, -0.24, 0.24), "hair")
	for at: Vector3 in [Vector3(-0.3, -0.06, 0.02), Vector3(0.3, -0.06, 0.02), Vector3(-0.2, -0.12, -0.22), Vector3(0.2, -0.12, -0.22), Vector3(0, -0.12, -0.28)]:
		_part(head, _ball(Vector3(0.11, 0.26, 0.12)), at, "hair")
	_gun(arms[0], true)


func _vaelith() -> void:
	var hat := _brim_hat(0.7, 0.3, 7)
	# Galhos mortos crescendo do chapéu.
	for twig: Array in [[Vector3(-0.22, 0.42, 0), 38.0, 0.5], [Vector3(-0.42, 0.58, 0), 75.0, 0.28], [Vector3(-0.34, 0.72, 0.02), 5.0, 0.3],
			[Vector3(0.18, 0.42, 0), -30.0, 0.42], [Vector3(0.34, 0.66, 0), -62.0, 0.26]]:
		_part(hat, _tube(0.018, 0.035, twig[2]), twig[0], "leg").rotation_degrees.z = twig[1]
	_eyes("glow")
	for side: float in [-1.0, 1.0]:
		var ear := _part(head, _wedge(0.13, 0.42), Vector3(0.42 * side, 0.05, 0.02), "skin")
		ear.rotation_degrees = Vector3(0, 0, -68 * side)
		_part(head, _ball(Vector3(0.1, 0.46, 0.1)), Vector3(0.27 * side, -0.3, 0.16), "hair")
	_part(head, _ball(Vector3(0.32, 0.6, 0.16)), Vector3(0, -0.28, -0.26), "hair")
	_gun(arms[0], false)


func _sete_covas() -> void:
	_brim_hat(0.76, 0.34, -4)
	_part(head, _block(Vector3(0.34, 0.2, 0.24)), Vector3(0, -0.28, 0.13), "skin")
	for x: float in [-0.09, 0.0, 0.09]:
		_part(head, _block(Vector3(0.018, 0.12, 0.02)), Vector3(x, -0.28, 0.26), "ink", false)
	for side: float in [-1.0, 1.0]:
		_part(head, _ball(Vector3(0.105, 0.1, 0.05)), Vector3(0.14 * side, 0.0, 0.29), "ink", false)
		_part(head, _ball(Vector3(0.05, 0.05, 0.04)), Vector3(0.14 * side, 0.0, 0.335), "glow", false)
	_part(head, _ball(Vector3(0.035, 0.05, 0.03)), Vector3(0, -0.12, 0.33), "ink", false)
	var cigar := _part(head, _tube(0.03, 0.03, 0.2), Vector3(0.16, -0.27, 0.32), "hat")
	cigar.rotation_degrees = Vector3(70, 40, 0)
	_flame(head, Vector3(0.24, -0.24, 0.42), 0.05, "ember")
	_gun(arms[0], false)


func _mordecai() -> void:
	var hat := _joint(head, Vector3(0, 0.2, 0))
	hat.rotation_degrees = Vector3(-6, 0, 5)
	_part(hat, _tube(0.56, 0.53, 0.06), Vector3.ZERO, "hat")
	_part(hat, _tube(0.38, 0.33, 0.68), Vector3(0, 0.36, 0), "hat")
	_part(hat, _tube(0.345, 0.345, 0.13), Vector3(0, 0.1, 0), "band")
	_eyes("glow", 0.045)
	_part(head, _wedge(0.27, 0.62), Vector3(0, -0.42, 0.2), "hair").rotation_degrees = Vector3(12, 0, 180)
	for side: float in [-1.0, 1.0]:
		_part(head, _ball(Vector3(0.12, 0.06, 0.07)), Vector3(0.1 * side, -0.13, 0.32), "hair").rotation_degrees.z = -22 * side
		_part(head, _ball(Vector3(0.1, 0.3, 0.13)), Vector3(0.31 * side, -0.1, -0.04), "hair")
	arms[0].rotation_degrees = Vector3(-78, 0, -16)
	for f: Array in [[Vector3(-0.04, -0.72, 0.06), 0.17], [Vector3(-0.12, -0.7, 0.2), 0.1], [Vector3(0.06, -0.72, 0.24), 0.08]]:
		_flame(arms[0], f[0], f[1], "glow")


func _gun(arm: Node3D, smoke: bool) -> void:
	var gun := _joint(arm, Vector3(-0.04, -0.6, 0.02))
	_part(gun, _tube(0.045, 0.045, 0.42), Vector3(0, -0.04, 0.26), "steel").rotation_degrees.x = 90
	_part(gun, _tube(0.075, 0.075, 0.15), Vector3(0, -0.04, 0.08), "steel").rotation_degrees.x = 90
	_part(gun, _block(Vector3(0.06, 0.2, 0.09)), Vector3(0, -0.12, -0.02), "trim")
	arm.rotation_degrees = Vector3(-34, 0, -10)
	_flame(gun, Vector3(0, -0.02, 0.52), 0.1 if smoke else 0.06, "glow")


# --- Peças ---

func _joint(parent: Node3D, at: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = at
	parent.add_child(n)
	return n


func _part(parent: Node3D, mesh: Mesh, at: Vector3, paint: String, outlined := true) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.position = at
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/doll.gdshader")
	var color := Color("8d8a98")
	match paint:
		"steel": pass
		"ink": color = Color("0d0a10")
		"ember": color = Color("ff8a3c")
		_: color = Color(str(look[paint]))
	mat.set_shader_parameter("tint", color)
	mat.set_shader_parameter("rim", Color(str(look["glow"])))
	mat.set_shader_parameter("ember", 1.0 if paint in ["glow", "ember"] else 0.0)
	if outlined:
		var ink := ShaderMaterial.new()
		ink.shader = preload("res://shaders/doll_ink.gdshader")
		mat.next_pass = ink
	m.material_override = mat
	parent.add_child(m)
	return m


func _flame(parent: Node3D, at: Vector3, r: float, paint: String) -> void:
	flames.append(_part(parent, _ball(Vector3(r, r * 1.35, r)), at, paint, false))


func _ball(r: Vector3) -> Mesh:
	var s := SphereMesh.new()
	s.radius = 0.5
	s.height = 1.0
	s.radial_segments = 20
	s.rings = 10
	return _scaled(s, r * 2.0)


## A escala entra na forma, para o contorno ter a mesma grossura em toda volta.
func _scaled(source: PrimitiveMesh, by: Vector3) -> Mesh:
	var parts := source.get_mesh_arrays()
	var points: PackedVector3Array = parts[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = parts[Mesh.ARRAY_NORMAL]
	for i in points.size():
		points[i] *= by
		normals[i] = (normals[i] / by).normalized()
	parts[Mesh.ARRAY_VERTEX] = points
	parts[Mesh.ARRAY_NORMAL] = normals
	parts[Mesh.ARRAY_TANGENT] = null
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, parts)
	return out


func _tube(top: float, bottom: float, tall: float) -> Mesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = tall
	c.radial_segments = 20
	c.rings = 1
	return c


func _wedge(r: float, tall: float) -> Mesh:
	return _tube(0.015, r, tall)


func _ring(inner: float, outer: float) -> Mesh:
	var t := TorusMesh.new()
	t.inner_radius = inner
	t.outer_radius = outer
	t.rings = 20
	t.ring_segments = 10
	return t


func _block(box: Vector3) -> Mesh:
	var b := BoxMesh.new()
	b.size = box
	return b


# --- Movimento ---

func _process(delta: float) -> void:
	clock += delta
	var beat := clock * 9.0
	var stride := sin(beat) * walking
	legs[0].rotation.x = stride * 0.75
	legs[1].rotation.x = -stride * 0.75
	for i in 2:
		legs[i].position.y = 0.78 + maxf(0.0, cos(beat + PI * i)) * 0.07 * walking
	arms[1].rotation.x = stride * 0.7 + 0.04 * sin(clock * 1.7)
	arms[1].rotation.z = 0.12
	for i in 2:
		tails[i].rotation.x = 0.10 * walking + 0.12 * sin(beat + i) * walking + 0.02 * sin(clock * 1.7 + i)
	body.position.y = absf(cos(beat)) * 0.07 * walking
	torso.position.y = 0.018 * sin(clock * 1.9) * (1.0 - walking)
	torso.rotation = Vector3(0.09 * walking, 0.0, 0.05 * stride)
	head.rotation = Vector3(-0.05 * walking + 0.03 * sin(clock * 1.3), 0.12 * sin(clock * 0.6) * (1.0 - walking), -0.05 * stride)
	body.rotation.y = lerp_angle(body.rotation.y, heading, 1.0 - exp(-10.0 * delta))
	for i in flames.size():
		flames[i].scale = Vector3.ONE * (1.0 + 0.16 * sin(clock * 11.0 + i * 2.1) + 0.09 * sin(clock * 23.0 + i))
