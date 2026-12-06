class_name OpeningCutsceneSets
extends Node3D

## Cenários PROCEDURAIS temporários da cutscene de abertura v2 (Fase 1).
## Substituíveis ato por ato na Fase 2 (assets Blender/Blockbench) sem tocar no
## controlador de tempo. Cada ato tem o seu conjunto; só um fica visível por
## vez (o céu estrelado é comum a todos). Regras aplicadas: um material por
## instância quando o alfa é animado (AK-060), noite em todos os planos
## (PD-19) e nenhum símbolo/rosto de sábio (O31).

const GOLD := Color(0.851, 0.647, 0.247)  # #D9A53F (GATE 0, Q2 = 2c)
const SAGE_DARK := Color(0.075, 0.075, 0.09)
const SABU_ROBE := Color(0.3, 0.16, 0.42)
const SASH_GREEN := Color(0.25, 0.55, 0.3)
const RYCO_BLUE := Color(0.16, 0.35, 0.55)
const METAL := Color(0.72, 0.75, 0.78)
const GROUND_DARK := Color(0.13, 0.13, 0.12)
const ROCK := Color(0.22, 0.21, 0.19)

var _sets: Dictionary = {}


func build() -> void:
	_build_stars()
	_sets["plateau"] = _build_plateau()
	_sets["procession"] = _build_procession()
	_sets["succession"] = _build_succession()
	_sets["battlefield"] = _build_battlefield()
	_sets["ruined"] = _build_ruined()
	_sets["tower"] = _build_tower()
	activate("plateau")


func activate(set_name: String) -> void:
	for key: String in _sets:
		(_sets[key] as Node3D).visible = key == set_name


func get_set(set_name: String) -> Node3D:
	return _sets.get(set_name, null) as Node3D


# --- Fábricas reutilizáveis ------------------------------------------------

func new_material(color: Color, unshaded: bool = false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	if color.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if unshaded:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return mat


func make_sage(parent: Node3D, pos: Vector3, robe: Color, tag: String,
		alpha: float = 1.0) -> Node3D:
	## Silhueta anônima (corpo + cabeça + dois braços articulados). Material
	## próprio por instância porque o alfa é animado (AK-060).
	var root := Node3D.new()
	root.name = "Sage" + tag
	root.position = pos
	parent.add_child(root)
	var mat := new_material(Color(robe.r, robe.g, robe.b, alpha))
	root.set_meta("mat", mat)
	_mesh(root, _cyl(0.28, 0.38, 1.45), Vector3(0, 0.72, 0), mat, "Body")
	_mesh(root, _sphere(0.19), Vector3(0, 1.6, 0), mat, "Head")
	root.set_meta("arm_l", _arm(root, mat, -1.0))
	root.set_meta("arm_r", _arm(root, mat, 1.0))
	return root


func make_satchel(parent: Node3D, pos: Vector3) -> Node3D:
	## Formato pacote (N33) em dourado mágico (GATE 0, Q2 = 2c).
	var root := Node3D.new()
	root.name = "Satchel"
	root.position = pos
	parent.add_child(root)
	var mat := new_material(GOLD, true)
	root.set_meta("mat", mat)
	_mesh(root, _box(Vector3(0.22, 0.26, 0.12)), Vector3.ZERO, mat, "Pouch")
	_mesh(root, _cyl(0.0, 0.06, 0.1), Vector3(0, 0.18, 0), mat, "Knot")
	return root


# --- Céu ---------------------------------------------------------------------

func _build_stars() -> void:
	var root := Node3D.new()
	root.name = "Stars"
	add_child(root)
	var star_mat := new_material(Color(0.82, 0.86, 0.95), true)
	for i in 80:
		var dir := Vector3(randf_range(-1, 1), randf_range(0.05, 1.0),
				randf_range(-1, 1)).normalized()
		_mesh(root, _sphere(randf_range(0.05, 0.14)), dir * randf_range(48, 75),
				star_mat, "Star%d" % i)
	_mesh(root, _sphere(2.4), Vector3(-38, 30, -48),
			new_material(Color(0.85, 0.9, 1.0), true), "Moon")


# --- Ato 1/2 — planalto ritual ---------------------------------------------

func _build_plateau() -> Node3D:
	var act := Node3D.new()
	act.name = "Plateau"
	add_child(act)
	_mesh(act, _cyl(9.5, 10.0, 0.4), Vector3(0, -0.2, 0),
			new_material(Color(0.16, 0.18, 0.16)), "Platform")
	var sages: Array[Node3D] = []
	for i in 10:
		var ang := TAU * i / 10.0
		var pos := Vector3(cos(ang) * 6.0, 0, sin(ang) * 6.0)
		_mesh(act, _cyl(0.5, 0.62, 0.7), pos + Vector3(0, 0.35, 0),
				new_material(Color(0.28, 0.27, 0.24)), "Pedestal%d" % i)
		var sage := make_sage(act, pos + Vector3(0, 0.7, 0), SAGE_DARK, str(i))
		sage.look_at(Vector3(0, sage.position.y, 0), Vector3.UP)
		sages.append(sage)
	act.set_meta("sages", sages)
	return act


# --- Ato 3 — criação, procissão e sucessão ---------------------------------

func _build_procession() -> Node3D:
	var act := Node3D.new()
	act.name = "Procession"
	add_child(act)
	_mesh(act, _box(Vector3(50, 0.3, 14)), Vector3(0, -0.15, 0),
			new_material(GROUND_DARK), "Ground")
	var walkers: Array[Node3D] = []
	for i in 10:
		var sage := make_sage(act, Vector3(-19.0 + i * 1.1, 0, 0), SAGE_DARK,
				"W%d" % i)
		sage.rotation.y = -PI / 2.0
		make_satchel(sage, Vector3(0, 0.95, -0.35))
		walkers.append(sage)
	act.set_meta("walkers", walkers)
	return act


func _build_succession() -> Node3D:
	var act := Node3D.new()
	act.name = "Succession"
	add_child(act)
	_mesh(act, _box(Vector3(18, 0.3, 12)), Vector3(0, -0.15, 0),
			new_material(GROUND_DARK), "Ground")
	_mesh(act, _cyl(0.9, 1.1, 0.8), Vector3(0, 0.4, 0),
			new_material(ROCK), "Pedestal")
	var elder := make_sage(act, Vector3(0, 0.8, 0), SAGE_DARK, "Elder")
	var gen_a := make_sage(act, Vector3(0, 0.8, 0), SAGE_DARK, "GenA", 0.0)
	var gen_b := make_sage(act, Vector3(0, 0.8, 0), SAGE_DARK, "GenB", 0.0)
	var satchel := make_satchel(act, Vector3(0, 1.55, -0.35))
	act.set_meta("elder", elder)
	act.set_meta("gen_a", gen_a)
	act.set_meta("gen_b", gen_b)
	act.set_meta("satchel", satchel)
	return act


# --- Ato 4 — campo de guerra ------------------------------------------------

func _build_battlefield() -> Node3D:
	var act := Node3D.new()
	act.name = "Battlefield"
	add_child(act)
	_mesh(act, _box(Vector3(70, 0.5, 60)), Vector3(0, -0.25, -10),
			new_material(Color(0.11, 0.1, 0.09)), "Ground")
	_mesh(act, _box(Vector3(18, 0.7, 4)), Vector3(-2, 0.35, -2),
			new_material(ROCK), "Slab")
	for i in 10:
		make_satchel(act, Vector3(-4.2 + (i % 5) * 0.9, 0.85, -2.8 + (i / 5) * 0.5))
	for i in 8:
		_mesh(act, _sphere(randf_range(0.4, 1.0)),
				Vector3(randf_range(-24, 24), 0.2, randf_range(-30, -6)),
				new_material(ROCK), "Rock%d" % i)
	for i in 3:
		var tower := _mesh(act, _box(Vector3(2.4, 9.0, 2.4)),
				Vector3(-18 + i * 15, 4.5, -32), new_material(Color(0.14, 0.12, 0.11)),
				"Tower%d" % i)
		tower.rotation.z = randf_range(-0.12, 0.12)
	for i in 24:
		var army := _mesh(act, _box(Vector3(0.35, 0.9, 0.06)),
				Vector3(-14 + (i % 12) * 2.4, 0.45, -20 - (i / 12) * 2.2),
				new_material(Color(0.06, 0.06, 0.07)), "Army%d" % i)
		army.rotation.y = randf_range(-0.2, 0.2)
	for i in 3:
		var fire_pos := Vector3(-9 + i * 9, 0.6, -9)
		_ember_particles(act, fire_pos, Color(1.0, 0.55, 0.2), 18)
		var light := OmniLight3D.new()
		light.position = fire_pos + Vector3(0, 0.8, 0)
		light.light_color = Color(1.0, 0.55, 0.2)
		light.light_energy = 1.3
		light.omni_range = 9.0
		light.shadow_enabled = false
		act.add_child(light)
	var fallen := make_sage(act, Vector3(2.0, 0, 2.0), Color(0.11, 0.1, 0.12),
			"Fallen")
	fallen.rotation.y = PI
	act.set_meta("fallen_sage", fallen)
	return act


# --- Ato 5.1/5.2 — círculo destruído e Sabu ---------------------------------

func _build_ruined() -> Node3D:
	var act := Node3D.new()
	act.name = "Ruined"
	add_child(act)
	_mesh(act, _cyl(9.0, 9.6, 0.4), Vector3(0, -0.2, 0),
			new_material(Color(0.12, 0.13, 0.12)), "Platform")
	var orbs: Array[MeshInstance3D] = []
	var fallen: Array[Node3D] = []
	for i in 9:
		var ang := TAU * i / 9.0
		var pos := Vector3(cos(ang) * 5.6, 0, sin(ang) * 5.6)
		var pedestal := _mesh(act, _cyl(0.45, 0.6, 0.65), pos + Vector3(0, 0.32, 0),
				new_material(ROCK), "Broken%d" % i)
		pedestal.rotation.z = randf_range(-0.16, 0.16)
		var sage := make_sage(act, pos + Vector3(0, 0.65, 0), SAGE_DARK, "F%d" % i)
		sage.look_at(Vector3(0, sage.position.y, 0), Vector3.UP)
		fallen.append(sage)
		orbs.append(_mesh(act, _sphere(0.13), sage.position + Vector3(0, 1.35, 0),
				new_material(GOLD, true), "Orb%d" % i))
	var sabu := _build_sabu(act, Vector3(0, 0, 0))
	act.set_meta("orbs", orbs)
	act.set_meta("fallen", fallen)
	act.set_meta("sabu", sabu)
	return act


func _build_sabu(parent: Node3D, pos: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "Sabu"
	root.position = pos
	root.rotation.y = PI
	parent.add_child(root)
	_mesh(root, _cyl(0.32, 0.46, 1.4), Vector3(0, 0.7, 0),
			new_material(SABU_ROBE), "Robe")
	_mesh(root, _sphere(0.2), Vector3(0, 1.62, 0), new_material(Color(0.08, 0.08, 0.1)),
			"Head")
	var sash := _mesh(root, _torus(0.34, 0.44), Vector3(0, 0.9, 0),
			new_material(SASH_GREEN), "Sash")
	sash.scale = Vector3(1, 0.5, 1)
	var staff := _mesh(root, _cyl(0.035, 0.045, 1.9), Vector3(0.42, 0.95, 0),
			new_material(Color(0.3, 0.22, 0.15)), "Staff")
	staff.rotation.z = -0.1
	return root


# --- Ato 5.3/5.4 — torre e Ryco --------------------------------------------

func _build_tower() -> Node3D:
	var act := Node3D.new()
	act.name = "Tower"
	add_child(act)
	_mesh(act, _box(Vector3(50, 0.4, 40)), Vector3(0, -0.2, 0),
			new_material(Color(0.08, 0.09, 0.12)), "Ground")
	_mesh(act, _box(Vector3(7, 14, 7)), Vector3(0, 7, -18),
			new_material(Color(0.1, 0.1, 0.13)), "Tower")
	_mesh(act, _box(Vector3(3.2, 4.0, 0.5)), Vector3(0, 3.0, -14.2),
			new_material(Color(0.02, 0.02, 0.03)), "Doorway")
	var ryco := Node3D.new()
	ryco.name = "Ryco"
	ryco.position = Vector3(0, 0, -8)
	ryco.rotation.y = PI
	act.add_child(ryco)
	_mesh(ryco, _cyl(0.75, 0.95, 3.6), Vector3(0, 1.8, 0),
			new_material(RYCO_BLUE), "Body")
	_mesh(ryco, _sphere(0.52), Vector3(0, 3.85, 0), new_material(RYCO_BLUE),
			"Head")
	_mesh(ryco, _box(Vector3(0.3, 1.5, 0.3)), Vector3(0.95, 2.2, 0),
			new_material(METAL), "ProstheticArm")
	_mesh(ryco, _box(Vector3(0.42, 0.32, 0.72)), Vector3(-0.35, 0.16, -0.2),
			new_material(METAL), "ProstheticFoot")
	var rim := OmniLight3D.new()
	rim.position = Vector3(0, 4.0, -12)
	rim.light_color = Color(0.35, 0.5, 0.95)
	rim.light_energy = 2.2
	rim.omni_range = 22.0
	rim.shadow_enabled = false
	act.add_child(rim)
	act.set_meta("ryco", ryco)
	return act


# --- Utilitários --------------------------------------------------------------

func _mesh(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material,
		node_name: String = "Mesh") -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	node.mesh = mesh
	node.material_override = mat
	node.position = pos
	parent.add_child(node)
	return node


func _arm(parent: Node3D, mat: Material, side: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = Vector3(0.32 * side, 1.32, 0)
	pivot.rotation.z = 0.15 * side
	parent.add_child(pivot)
	_mesh(pivot, _cyl(0.06, 0.07, 0.65), Vector3(0, -0.32, 0), mat, "Arm")
	return pivot


func _ember_particles(parent: Node3D, pos: Vector3, color: Color,
		amount: int) -> void:
	var particles := CPUParticles3D.new()
	particles.amount = amount
	particles.lifetime = 1.8
	particles.direction = Vector3.UP
	particles.spread = 28.0
	particles.gravity = Vector3(0, 0.4, 0)
	particles.initial_velocity_min = 0.2
	particles.initial_velocity_max = 0.7
	particles.scale_amount_min = 0.5
	particles.scale_amount_max = 1.4
	particles.color = color
	particles.position = pos
	particles.mesh = _sphere(0.035)
	var mat := new_material(Color.WHITE, true)
	mat.vertex_color_use_as_albedo = true
	particles.material_override = mat
	parent.add_child(particles)


func _box(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh


func _cyl(top: float, bottom: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	return mesh


func _sphere(radius: float) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	return mesh


func _torus(inner: float, outer: float) -> TorusMesh:
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner
	mesh.outer_radius = outer
	return mesh
