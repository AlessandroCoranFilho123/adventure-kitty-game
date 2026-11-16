extends Node3D

## Cena inicial da campanha: interior da casa onde Neko conhece Sabu.
## Diálogo de apresentação (roteiro OFICIAL do criador — 15/11/2026) usando
## a DialogueBox compartilhada; ao terminar (ou ser pulado), o controle é
## entregue a Neko DENTRO da casa e a saída pela porta conduz a
## Kirigakure (criador, 15/11/2026 — SaveManager.pending_intro_phase).

const ARENA_SCENE := "res://scenes/prototype3d/arena_3d.tscn"
const PLAYER_SCENE := "res://scenes/prototype3d/player_3d.tscn"
## Porta de saída (parede dos fundos, ao lado da estante) e vão sem colisão.
const DOOR_POSITION := Vector3(-3.5, 1.05, -3.95)
const DOOR_GAP_MIN_X := -3.9
const DOOR_GAP_MAX_X := -3.1

@onready var dialogue_box: DialogueBox = $DialogueBox

var _faded: bool = false
var _cinematic_camera: Camera3D
var _neko_figure: Node3D


func _ready() -> void:
	var event_sfx := EventSfx.new()
	event_sfx.name = "EventSfx"
	add_child(event_sfx)
	if SaveManager.pending_start_audio:
		SaveManager.pending_start_audio = false
		event_sfx.play(load("res://assets/audio/sfx/events/game_start.mp3"))
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = false
	_build_interior()
	_build_colliders()
	_build_figures()
	_cinematic_camera = Camera3D.new()
	_cinematic_camera.position = Vector3(0, 1.7, 3.6)
	_cinematic_camera.fov = 55.0
	add_child(_cinematic_camera)
	_cinematic_camera.look_at(Vector3(0, 1.0, -1.2))
	var fade := ColorRect.new()
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.color = Color(0, 0, 0, 1)
	var layer := CanvasLayer.new()
	layer.add_child(fade)
	add_child(layer)
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 0.0, 1.4)
	tween.tween_callback(_start_dialogue)


func _start_dialogue() -> void:
	var sequence: DialogueSequence = load("res://data/dialogue/house_intro.tres")
	dialogue_box.finished.connect(_start_gameplay)
	dialogue_box.start(sequence.lines)


## Fim do diálogo (criador, 15/11/2026): o jogo inicia DENTRO da casa —
## controle a Neko; a saída pela porta leva a Kirigakure.
func _start_gameplay() -> void:
	if _faded:
		return
	_faded = true
	if _cinematic_camera != null:
		_cinematic_camera.queue_free()
		_cinematic_camera = null
	if _neko_figure != null:
		_neko_figure.queue_free()
		_neko_figure = null
	var player: Player3D = (load(PLAYER_SCENE) as PackedScene).instantiate()
	player.name = "Player"
	player.position = Vector3(0.6, 0.5, 1.2)
	add_child(player)
	player.has_sword = false
	if player.camera_rig != null and player.camera_rig.camera != null:
		player.camera_rig.camera.current = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Saída pela porta (criador, 15/11/2026): atravessar a porta encaminha a
## Kirigakure na fase de abertura (sem monstros, sem espada — baú na mata).
func _on_door_entered(body: Node3D) -> void:
	if _faded and body is Player3D:
		_faded = false
		var fade := ColorRect.new()
		fade.set_anchors_preset(Control.PRESET_FULL_RECT)
		fade.color = Color(0, 0, 0, 0)
		var layer := CanvasLayer.new()
		layer.add_child(fade)
		add_child(layer)
		var tween := create_tween()
		tween.tween_property(fade, "color:a", 1.0, 0.8)
		tween.tween_callback(func() -> void:
			SaveManager.pending_intro_phase = true
			get_tree().change_scene_to_file(ARENA_SCENE))


## Colisões do interior (o jogador agora caminha aqui): piso, paredes com
## o vão da porta, móveis grandes. Porta visual + gatilho de saída.
func _build_colliders() -> void:
	_static_box(Vector3(10, 0.3, 8), Vector3(0, -0.15, 0))
	_static_box(Vector3(1.1, 3.0, 0.2), Vector3(-4.45, 1.5, -4.0))
	_static_box(Vector3(8.1, 3.0, 0.2), Vector3(0.95, 1.5, -4.0))
	_static_box(Vector3(0.2, 3.0, 8), Vector3(-5.0, 1.5, 0))
	_static_box(Vector3(0.2, 3.0, 8), Vector3(5.0, 1.5, 0))
	_static_box(Vector3(10, 3.0, 0.2), Vector3(0, 1.5, 4.0))
	_static_box(Vector3(0.4, 2.2, 1.6), Vector3(-3.6, 1.1, -3.0))
	_static_box(Vector3(1.2, 0.4, 2.4), Vector3(3.4, 0.2, 1.4))
	_static_box(Vector3(2.4, 0.8, 1.1), Vector3(0.6, 0.42, -2.4))
	# Vão da porta: colunas laterais estreitas para o jogador não sair
	# pelas bordas da abertura.
	_static_box(Vector3(0.1, 3.0, 0.2), Vector3(DOOR_GAP_MIN_X, 1.5, -4.0))
	_static_box(Vector3(0.1, 3.0, 0.2), Vector3(DOOR_GAP_MAX_X, 1.5, -4.0))
	# Batente/portal visual + rótulo.
	var door_frame := _box(self, Vector3(1.0, 2.3, 0.14), Vector3(DOOR_POSITION.x, 1.15, -3.96),
			Color(0.2, 0.14, 0.1), "DoorFrame")
	door_frame.name = "DoorFrame"
	var door_leaf := _box(self, Vector3(0.82, 2.1, 0.08), Vector3(DOOR_POSITION.x, 1.1, -4.02),
			Color(0.16, 0.11, 0.08), "DoorLeaf")
	door_leaf.name = "DoorLeaf"
	var label := Label3D.new()
	label.text = "Sair"
	label.font_size = 26
	label.outline_size = 6
	label.pixel_size = 0.01
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = Vector3(DOOR_POSITION.x, 2.5, -3.8)
	label.modulate = Color(1.0, 0.84, 0.3, 1)
	add_child(label)
	# Gatilho: atravessar o vão encerra a casa (E não é necessário — o
	# criador descreveu "saindo pela porta, somos jogados no cenário").
	var area := Area3D.new()
	area.name = "DoorExit"
	area.collision_layer = 0
	area.collision_mask = 2
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.9, 2.0, 0.8)
	shape.shape = box
	shape.position = Vector3(DOOR_POSITION.x, 1.0, -3.7)
	area.add_child(shape)
	area.body_entered.connect(_on_door_entered)
	add_child(area)


func _static_box(size: Vector3, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.position = pos
	shape.position = Vector3.ZERO
	body.add_child(shape)
	add_child(body)


func _mat(color: Color, unshaded: bool = false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	if unshaded:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return mat


func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, hint: String) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh.mesh = box_mesh
	mesh.position = pos
	mesh.material_override = _mat(color)
	mesh.name = hint
	parent.add_child(mesh)
	return mesh


func _build_interior() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.03, 0.025, 0.03)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.3, 0.24, 0.2)
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var wood := Color(0.36, 0.26, 0.18)
	var wood_dark := Color(0.24, 0.17, 0.12)
	_box(self, Vector3(10, 0.3, 8), Vector3(0, -0.15, 0), Color(0.42, 0.3, 0.2), "Floor")
	_box(self, Vector3(10, 3.0, 0.2), Vector3(0, 1.5, -4.0), Color(0.5, 0.4, 0.28), "WallBack")
	_box(self, Vector3(0.2, 3.0, 8), Vector3(-5.0, 1.5, 0), Color(0.46, 0.36, 0.25), "WallL")
	_box(self, Vector3(0.2, 3.0, 8), Vector3(5.0, 1.5, 0), Color(0.46, 0.36, 0.25), "WallR")
	_box(self, Vector3(10, 3.0, 0.2), Vector3(0, 1.5, 4.0), Color(0.46, 0.36, 0.25), "WallFront")
	# Janela com luz da manhã.
	var window := MeshInstance3D.new()
	var window_mesh := BoxMesh.new()
	window_mesh.size = Vector3(1.6, 1.2, 0.06)
	window.mesh = window_mesh
	window.position = Vector3(-2.6, 1.7, -3.92)
	window.material_override = _mat(Color(1.0, 0.9, 0.7), true)
	add_child(window)
	var shaft := OmniLight3D.new()
	shaft.light_color = Color(1.0, 0.85, 0.6)
	shaft.light_energy = 1.4
	shaft.omni_range = 5.0
	shaft.position = Vector3(-2.6, 1.7, -3.0)
	add_child(shaft)
	# Mesa, chávenas e estante.
	_box(self, Vector3(2.4, 0.14, 1.1), Vector3(0.6, 0.62, -2.4), wood, "Table")
	for side in [-1.0, 1.0]:
		var leg := _box(self, Vector3(0.1, 0.56, 0.1), Vector3(0.6 + side * 1.0, 0.28, -2.4), wood_dark, "Leg")
		leg.name = "TableLeg"
	for side in [-1.0, 1.0]:
		_box(self, Vector3(0.12, 0.1, 0.12), Vector3(0.6 + side * 0.4, 0.74, -2.4),
				Color(0.8, 0.78, 0.7), "Cup")
	_box(self, Vector3(0.4, 2.2, 1.6), Vector3(-3.6, 1.1, -3.0), wood_dark, "Shelf")
	for i in 7:
		_box(self, Vector3(0.08, 0.24, 0.16),
				Vector3(-3.55, 0.5 + (i % 3) * 0.34, -3.5 + (i / 3) * 0.22),
				[Color(0.6, 0.3, 0.25), Color(0.3, 0.45, 0.55), Color(0.55, 0.5, 0.3)][i % 3],
				"Book%d" % i)
	# Cama e tapete.
	_box(self, Vector3(1.2, 0.4, 2.4), Vector3(3.4, 0.2, 1.4), wood, "Bed")
	_box(self, Vector3(1.0, 0.14, 0.5), Vector3(3.4, 0.46, 0.5), Color(0.8, 0.78, 0.72), "Pillow")
	_box(self, Vector3(1.0, 0.16, 1.6), Vector3(3.4, 0.48, 1.9), Color(0.45, 0.3, 0.35), "Blanket")
	var rug := MeshInstance3D.new()
	var rug_mesh := CylinderMesh.new()
	rug_mesh.top_radius = 1.6
	rug_mesh.bottom_radius = 1.6
	rug_mesh.height = 0.03
	rug.mesh = rug_mesh
	rug.position = Vector3(0, 0.02, 0.6)
	rug.material_override = _mat(Color(0.4, 0.2, 0.22))
	add_child(rug)
	# Vela na mesa.
	var candle := MeshInstance3D.new()
	var candle_mesh := CylinderMesh.new()
	candle_mesh.top_radius = 0.05
	candle_mesh.bottom_radius = 0.06
	candle_mesh.height = 0.22
	candle.mesh = candle_mesh
	candle.position = Vector3(1.3, 0.8, -2.5)
	candle.material_override = _mat(Color(0.95, 0.9, 0.7), true)
	add_child(candle)
	var candle_light := OmniLight3D.new()
	candle_light.light_color = Color(1.0, 0.72, 0.4)
	candle_light.light_energy = 1.1
	candle_light.omni_range = 4.0
	candle_light.position = Vector3(1.3, 1.1, -2.3)
	add_child(candle_light)


func _build_figures() -> void:
	# Sabu — gato preto de manto roxo, cinta verde e cajado (N11).
	var sabu := Node3D.new()
	sabu.name = "Sabu"
	sabu.position = Vector3(-1.3, 0, -2.6)
	add_child(sabu)
	var robe := MeshInstance3D.new()
	var robe_mesh := CylinderMesh.new()
	robe_mesh.top_radius = 0.24
	robe_mesh.bottom_radius = 0.4
	robe_mesh.height = 1.1
	robe.name = "Robe"
	robe.mesh = robe_mesh
	robe.position = Vector3(0, 0.55, 0)
	robe.material_override = _mat(Color(0.32, 0.18, 0.45))
	sabu.add_child(robe)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.17
	head_mesh.height = 0.34
	head.name = "Head"
	head.mesh = head_mesh
	head.position = Vector3(0, 1.28, -0.02)
	head.material_override = _mat(Color(0.1, 0.1, 0.12))
	sabu.add_child(head)
	for side in [-1.0, 1.0]:
		var ear := MeshInstance3D.new()
		var ear_mesh := CylinderMesh.new()
		ear_mesh.top_radius = 0.0
		ear_mesh.bottom_radius = 0.05
		ear_mesh.height = 0.14
		ear.mesh = ear_mesh
		ear.position = Vector3(side * 0.1, 1.46, 0.0)
		ear.rotation.z = -side * 0.3
		ear.material_override = _mat(Color(0.1, 0.1, 0.12))
		sabu.add_child(ear)
	var sash := MeshInstance3D.new()
	var sash_mesh := TorusMesh.new()
	sash_mesh.inner_radius = 0.3
	sash_mesh.outer_radius = 0.37
	sash.name = "Sash"
	sash.mesh = sash_mesh
	sash.position = Vector3(0, 0.72, 0)
	sash.scale = Vector3(1, 0.5, 1)
	sash.material_override = _mat(Color(0.25, 0.55, 0.3))
	sabu.add_child(sash)
	var staff := MeshInstance3D.new()
	var staff_mesh := CylinderMesh.new()
	staff_mesh.top_radius = 0.03
	staff_mesh.bottom_radius = 0.045
	staff_mesh.height = 1.7
	staff.name = "Staff"
	staff.mesh = staff_mesh
	staff.position = Vector3(0.42, 0.85, -0.1)
	staff.rotation.z = -0.12
	staff.material_override = _mat(Color(0.3, 0.22, 0.15))
	sabu.add_child(staff)
	# Neko — gato laranja (figura do diálogo; liberada quando o controle
	# começa e o jogador assume o papel de Neko).
	var neko := Node3D.new()
	neko.name = "Neko"
	neko.position = Vector3(1.1, 0, -2.2)
	neko.rotation.y = -0.5
	add_child(neko)
	_neko_figure = neko
	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.26
	body_mesh.height = 0.85
	body.name = "Body"
	body.mesh = body_mesh
	body.position = Vector3(0, 0.58, 0)
	body.material_override = _mat(Color(0.85, 0.52, 0.16))
	neko.add_child(body)
	var neko_head := MeshInstance3D.new()
	var neko_head_mesh := SphereMesh.new()
	neko_head_mesh.radius = 0.16
	neko_head_mesh.height = 0.32
	neko_head.name = "Head"
	neko_head.mesh = neko_head_mesh
	neko_head.position = Vector3(0, 1.16, -0.02)
	neko_head.material_override = _mat(Color(0.88, 0.56, 0.2))
	neko.add_child(neko_head)
	for side in [-1.0, 1.0]:
		var ear := MeshInstance3D.new()
		var ear_mesh := CylinderMesh.new()
		ear_mesh.top_radius = 0.0
		ear_mesh.bottom_radius = 0.055
		ear_mesh.height = 0.16
		ear.mesh = ear_mesh
		ear.position = Vector3(side * 0.1, 1.34, 0.0)
		ear.rotation.z = -side * 0.3
		ear.material_override = _mat(Color(0.88, 0.56, 0.2))
		neko.add_child(ear)
	var snout := MeshInstance3D.new()
	var snout_mesh := SphereMesh.new()
	snout_mesh.radius = 0.07
	snout_mesh.height = 0.14
	snout.mesh = snout_mesh
	snout.position = Vector3(0, 1.08, -0.15)
	snout.material_override = _mat(Color(0.93, 0.9, 0.84))
	neko.add_child(snout)
	# Respiração suave nos dois.
	for figure in [sabu, neko]:
		var chest := figure.get_child(0) as Node3D
		var tw := chest.create_tween().set_loops()
		tw.tween_property(chest, "scale", Vector3(1.0, 1.02, 1.0), 1.4).set_trans(Tween.TRANS_SINE)
		tw.tween_property(chest, "scale", Vector3(1.0, 1.0, 1.0), 1.4).set_trans(Tween.TRANS_SINE)
