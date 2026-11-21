class_name OpeningCutscene3D
extends Node3D

## Cutscene de abertura 3D (OPENING_CUTSCENE.md v1.1 — ADR-008: placeholders
## cinematográficos procedurais). O diretor constrói os cenários dos 8 atos
## por código, dirige a câmera, aplica o humor visual de cada ato e sincroniza
## a narração (DialogueSequence em data/dialogue/opening_narration.tres).
## Nada aqui define a direção visual final (O26/O18 abertos).
##
## Controles: E / Enter / clique aceleram o bloco atual; ESC pula tudo.
## Ao terminar (ou pular), transição para a arena do protótipo.

const NEXT_SCENE: String = "res://scenes/world/house.tscn"

const SFX_BELL := preload("res://assets/audio/sfx/cinematic/bell.wav")
const SFX_BELL_DEEP := preload("res://assets/audio/sfx/cinematic/bell_deep.wav")
const SFX_DRONE := preload("res://assets/audio/sfx/cinematic/drone_dark.wav")
const SFX_WHOOSH := preload("res://assets/audio/sfx/cinematic/whoosh_long.wav")
const SFX_CHIME := preload("res://assets/audio/sfx/cinematic/chime.wav")
const SFX_THUD := preload("res://assets/audio/sfx/cinematic/thud.wav")

## Multiplicador para testes automatizados (smoke test usa valor alto).
@export var playback_speed: float = 1.0

## Emitido ao concluir (ou pular) a sequência inteira.
signal finished

@onready var camera: Camera3D = $CineCamera
@onready var sun: DirectionalLight3D = $Sun
@onready var sets_root: Node3D = $Sets
@onready var bar: NarratorBar = $NarratorLayer
@onready var env: Environment = $WorldEnvironment.environment

## Contadores para validação automatizada.
var acts_done: int = 0
var finished_flag: bool = false

var _aim: Node3D
var _sets: Dictionary = {}
var _mats: Dictionary = {}
var _drifters: Array[MeshInstance3D] = []
var _star: MeshInstance3D
var _skip: bool = false
var _advance: bool = false
var _shake: float = 0.0
var _finished: bool = false
var _sfx: AudioStreamPlayer
var _narration: DialogueSequence


func _ready() -> void:
	_narration = load("res://data/dialogue/opening_narration.tres") as DialogueSequence
	_aim = Node3D.new()
	_aim.name = "CameraAim"
	add_child(_aim)
	_sfx = AudioStreamPlayer.new()
	add_child(_sfx)
	_build_all_sets()
	_activate("")
	bar.fade_to(1.0, 0.0)
	_show_input_hint()
	_run()


## G46 item 6: dica de controle por 2 s no começo (só a tecla de interagir
## acelera e ESC pula — o clique do mouse NÃO acelera mais).
func _show_input_hint() -> void:
	var layer := CanvasLayer.new()
	layer.name = "InputHint"
	add_child(layer)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.075, 0.071, 0.063, 0.82)
	style.border_color = Color(0.863, 0.773, 0.616, 0.25)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	panel.add_theme_stylebox_override("panel", style)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.offset_top = -30.0
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := Label.new()
	label.text = "%s para acelerar  ·  ESC para pular" \
			% GameSettings.binding_text(&"interact")
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", UiTheme.get_body_font())
	label.add_theme_font_size_override("font_size", 8)
	label.add_theme_color_override("font_color", Color("f5f1e9"))
	panel.add_child(label)
	layer.add_child(panel)
	panel.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.2)
	tween.tween_interval(2.0)
	tween.tween_property(panel, "modulate:a", 0.0, 0.4)
	tween.tween_callback(layer.queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_skip = true
		_advance = true
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact"):
		# G46 item 6: SOMENTE a tecla/botão de interagir acelera (o clique
		# do mouse e ui_accept não aceleram mais).
		_advance = true
		bar.complete_block()


func _process(delta: float) -> void:
	if _aim != null and camera != null:
		camera.look_at(_aim.global_position)
	if _shake > 0.0:
		camera.h_offset = randf_range(-_shake, _shake)
		camera.v_offset = randf_range(-_shake, _shake)
	else:
		camera.h_offset = 0.0
		camera.v_offset = 0.0
	for drifter in _drifters:
		drifter.position.x += delta * 0.12
		drifter.position.y = sin(Time.get_ticks_msec() * 0.0004 + drifter.get_instance_id() % 10) * 0.4 \
				+ drifter.get_meta("base_y", 0.0)


# --- Utilitários de cena --------------------------------------------------

func _mat(key: String, color: Color, unshaded: bool = false, alpha: float = 1.0) -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(color.r, color.g, color.b, alpha)
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mats[key] = m
	return m


func _mesh(parent: Node3D, mesh: Mesh, pos: Vector3, mat: StandardMaterial3D,
		scale: Vector3 = Vector3.ONE, name_hint: String = "N") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = name_hint
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.scale = scale
	parent.add_child(mi)
	return mi


func _box_mesh(size: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	return m


func _cyl_mesh(top: float, bottom: float, height: float) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = top
	m.bottom_radius = bottom
	m.height = height
	return m


func _sphere_mesh(r: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	return m


func _play(sfx: AudioStream, volume_db: float = 0.0) -> void:
	_sfx.stream = sfx
	_sfx.volume_db = volume_db
	_sfx.play()


func _cam_to(pos: Vector3, aim: Vector3, duration: float) -> void:
	var tween := create_tween().set_parallel(true)
	tween.tween_property(camera, "position", pos, duration) \
			.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_aim, "position", aim, duration) \
			.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)


func _mood(bg: Color, ambient: Color, sun_color: Color, sun_energy: float) -> void:
	var tween := create_tween().set_parallel(true)
	tween.tween_property(env, "background_color", bg, 1.2)
	tween.tween_property(env, "ambient_light_color", ambient, 1.2)
	tween.tween_property(sun, "light_color", sun_color, 1.2)
	tween.tween_property(sun, "light_energy", sun_energy, 1.2)


func _activate(act_name: String) -> void:
	for key: String in _sets:
		(_sets[key] as Node3D).visible = key == act_name


## Espera escalada por playback_speed, interrompível por avançar/pular.
func _hold(seconds: float) -> void:
	var elapsed := 0.0
	var target := seconds / maxf(playback_speed, 0.01)
	while elapsed < target:
		if _skip:
			return
		if _advance:
			_advance = false
			return
		elapsed += get_process_delta_time()
		await get_tree().process_frame


func _show_narration(idx: int) -> void:
	# G38/robustez: a narração pode ter menos blocos que os atos do
	# timeline (o criador edita o .tres ao vivo) — ato sem bloco = silêncio.
	if idx >= _narration.lines.size():
		return
	var line := _narration.lines[idx]
	var words: int = line.text.split(" ", false).size()
	var dur := clampf(words * 0.45, 3.0, 16.0)
	bar.show_block(line.text, dur / maxf(playback_speed, 0.01))
	await _hold(dur + 1.2)


# --- Construção dos atos --------------------------------------------------

func _build_all_sets() -> void:
	_sets["black"] = _build_act_black()
	_sets["world"] = _build_act_world()
	_sets["mural"] = _build_act_mural()
	_sets["wars"] = _build_act_wars()
	_sets["grove"] = _build_act_grove()
	_sets["tower"] = _build_act_tower()
	_sets["room"] = _build_act_room()
	_sets["sky"] = _build_act_sky()


func _build_act_black() -> Node3D:
	var act := Node3D.new()
	act.name = "ActBlack"
	sets_root.add_child(act)
	# Poeira dourada à deriva (CENA 1).
	for i in 26:
		var d := _mesh(act, _sphere_mesh(0.012),
				Vector3(randf_range(-6, 6), randf_range(-2, 3), randf_range(-3, 3)),
				_mat("dust", Color(0.85, 0.72, 0.4), true, 0.7), Vector3.ONE, "Dust%d" % i)
		d.set_meta("base_y", d.position.y)
		_drifters.append(d)
	return act


func _build_act_world() -> Node3D:
	var act := Node3D.new()
	act.name = "ActWorld"
	sets_root.add_child(act)
	var ground := _mesh(act, _box_mesh(Vector3(120, 1, 60)), Vector3(35, -0.5, 0),
			_mat("sea", Color(0.13, 0.22, 0.3)), Vector3.ONE, "Ground")
	# Reino de inspiração japonesa (origem).
	var town := Node3D.new()
	town.name = "TownJP"
	act.add_child(town)
	_mesh(town, _box_mesh(Vector3(18, 0.2, 12)), Vector3(0, 0.02, 0),
			_mat("jp_ground", Color(0.3, 0.34, 0.26)), Vector3.ONE, "Floor")
	for i in 5:
		var hx := -6.0 + i * 3.2
		_mesh(town, _box_mesh(Vector3(2.2, 1.2, 2.0)), Vector3(hx, 0.7, -3.0),
				_mat("jp_wall", Color(0.55, 0.42, 0.3)), Vector3.ONE, "House%d" % i)
	_mesh(town, _cyl_mesh(0.0, 1.6, 1.0), Vector3(-2.2, 1.7, -3.0),
			_mat("jp_roof", Color(0.25, 0.2, 0.18)), Vector3.ONE, "Roof1")
	_mesh(town, _cyl_mesh(0.0, 1.6, 1.0), Vector3(1.0, 1.7, -3.0),
			_mat("jp_roof", Color(0.25, 0.2, 0.18)), Vector3.ONE, "Roof2")
	_mesh(town, _cyl_mesh(0.2, 0.26, 3.0), Vector3(-3.4, 1.5, 3.0),
			_mat("torii_red", Color(0.72, 0.14, 0.12)), Vector3.ONE, "ToriiL")
	_mesh(town, _cyl_mesh(0.2, 0.26, 3.0), Vector3(-0.6, 1.5, 3.0),
			_mat("torii_red", Color(0.72, 0.14, 0.12)), Vector3.ONE, "ToriiR")
	_mesh(town, _box_mesh(Vector3(3.6, 0.3, 0.4)), Vector3(-2.0, 3.1, 3.0),
			_mat("torii_red", Color(0.72, 0.14, 0.12)), Vector3.ONE, "Kasagi")
	_mesh(town, _box_mesh(Vector3(2.8, 0.2, 0.3)), Vector3(-2.0, 2.4, 3.0),
			_mat("torii_red", Color(0.72, 0.14, 0.12)), Vector3.ONE, "Nuki")
	for i in 4:
		_mesh(town, _box_mesh(Vector3(0.2, 0.34, 0.2)), Vector3(-5.5 + i * 2.6, 1.4, 1.4),
				_mat("lantern", Color(1.0, 0.85, 0.45), true), Vector3.ONE, "Lantern%d" % i)
	for i in 6:
		_mesh(town, _cyl_mesh(0.0, 0.16, 0.7), Vector3(-7.0 + i * 2.8, 0.5, -5.6),
			_mat("tree", Color(0.2, 0.34, 0.18)), Vector3.ONE, "Tree%d" % i)
	for i in 7:
		_mesh(town, _cyl_mesh(0.12, 0.12, 0.9), Vector3(-5.0 + i * 1.4, 0.55, 2.2),
			_mat("folk%d" % (i % 3), [Color(0.7, 0.3, 0.3), Color(0.3, 0.4, 0.6), Color(0.75, 0.7, 0.6)][i % 3]),
			Vector3.ONE, "Folk%d" % i)
	# Reino de inspiração brasileira (a +X).
	var town2 := Node3D.new()
	town2.name = "TownBR"
	act.add_child(town2)
	town2.position = Vector3(70, 0, 6)
	var br_colors := [Color(0.85, 0.45, 0.3), Color(0.35, 0.6, 0.5), Color(0.9, 0.75, 0.4),
			Color(0.5, 0.5, 0.75), Color(0.8, 0.55, 0.65)]
	for i in 8:
		var col := i / 4
		var h := 1.0 + (i % 3) * 0.7
		_mesh(town2, _box_mesh(Vector3(1.8, h, 1.8)),
				Vector3((i % 4) * 2.6 - 4.0, h * 0.5 + col * 1.2, -col * 2.4),
				_mat("br%d" % i, br_colors[i % 5]), Vector3.ONE, "Block%d" % i)
	_mesh(town2, _cyl_mesh(0.3, 0.34, 0.5), Vector3(0.5, 0.45, 1.6),
			_mat("pot", Color(0.15, 0.12, 0.1)), Vector3.ONE, "Pot")
	for i in 3:
		var steam := _mesh(town2, _sphere_mesh(0.07), Vector3(0.5, 0.8 + i * 0.25, 1.6),
				_mat("steam", Color(0.9, 0.9, 0.9, 0.5), true, 0.5), Vector3.ONE, "Steam%d" % i)
		var tw := steam.create_tween().set_loops()
		tw.tween_property(steam, "position:y", 1.8, 1.6 + i * 0.3)
		tw.tween_property(steam, "position:y", 0.8, 0.1)
	var kite := _mesh(town2, _box_mesh(Vector3(0.3, 0.3, 0.02)), Vector3(2.5, 3.2, 2.5),
			_mat("kite", Color(0.9, 0.3, 0.35)), Vector3.ONE, "Kite")
	var kite_tw := kite.create_tween().set_loops()
	kite_tw.tween_property(kite, "rotation:z", 0.25, 1.4)
	kite_tw.tween_property(kite, "rotation:z", -0.25, 1.4)
	return act


func _build_act_mural() -> Node3D:
	var act := Node3D.new()
	act.name = "ActMural"
	sets_root.add_child(act)
	_mesh(act, _box_mesh(Vector3(24, 10, 1)), Vector3(0, 4.5, -4),
			_mat("rock", Color(0.2, 0.19, 0.17)), Vector3.ONE, "Cliff")
	_mesh(act, _box_mesh(Vector3(30, 0.4, 8)), Vector3(0, -0.2, 0),
			_mat("rock", Color(0.24, 0.23, 0.2)), Vector3.ONE, "Ground")
	var beams: Array[MeshInstance3D] = []
	for i in 10:
		var x := -9.0 + i * 2.0
		_mesh(act, _box_mesh(Vector3(0.7, 2.0, 0.15)), Vector3(x, 3.2, -3.3),
				_mat("sage_sil", Color(0.1, 0.09, 0.08)), Vector3.ONE, "Sage%d" % i)
		_mesh(act, _cyl_mesh(0.28, 0.28, 0.05), Vector3(x, 5.2, -3.3),
				_mat("glyph", Color(0.85, 0.7, 0.3), true), Vector3.ONE, "Glyph%d" % i)
		var beam := _mesh(act, _cyl_mesh(0.16, 0.16, 6.0), Vector3(x, 9.0, -3.3),
				_mat("beam", Color(1.0, 0.85, 0.4, 0.55), true, 0.55), Vector3(1, 0.01, 1), "Beam%d" % i)
		beams.append(beam)
	act.set_meta("beams", beams)
	var village := Node3D.new()
	village.name = "Village"
	act.add_child(village)
	for i in 6:
		_mesh(village, _box_mesh(Vector3(1.0, 0.6, 1.0)), Vector3(-3.0 + (i % 3) * 1.4, 0.3, 2.0 + (i / 3) * 1.6),
				_mat("vhut", Color(0.4, 0.33, 0.25)), Vector3.ONE, "Hut%d" % i)
	return act


func _build_act_wars() -> Node3D:
	var act := Node3D.new()
	act.name = "ActWars"
	sets_root.add_child(act)
	_mesh(act, _box_mesh(Vector3(40, 0.4, 24)), Vector3(0, -0.2, 0),
			_mat("war_ground", Color(0.16, 0.15, 0.13)), Vector3.ONE, "Ground")
	for i in 8:
		_mesh(act, _cyl_mesh(0.14, 0.16, 1.1), Vector3(-5.0 + (i % 4) * 1.1, 0.55, -1.5 - (i / 4) * 1.4),
				_mat("army_a", Color(0.2, 0.16, 0.12)), Vector3.ONE, "AA%d" % i)
		_mesh(act, _cyl_mesh(0.14, 0.16, 1.1), Vector3(-5.0 + (i % 4) * 1.1, 0.55, 1.5 + (i / 4) * 1.4),
				_mat("army_b", Color(0.12, 0.14, 0.18)), Vector3.ONE, "AB%d" % i)
	var ice := _mesh(act, _box_mesh(Vector3(0.3, 1.6, 3.4)), Vector3(0.0, 0.8, 0.0),
			_mat("ice", Color(0.5, 0.75, 0.95, 0.7), false, 0.7), Vector3(0.01, 0.01, 1), "IceWall")
	act.set_meta("ice", ice)
	var kneeler := _mesh(act, _cyl_mesh(0.14, 0.16, 1.1), Vector3(3.0, 0.4, 0.0),
			_mat("sage_war", Color(0.3, 0.25, 0.2)), Vector3.ONE, "SageKneel")
	act.set_meta("kneeler", kneeler)
	return act


func _make_elder(parent: Node3D, pos: Vector3, idx: int) -> MeshInstance3D:
	# Silhueta de ancião (corpo + cabeça) com material próprio para o fade.
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.16, 0.14, 0.13)
	body_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var body := _mesh(parent, _cyl_mesh(0.18, 0.24, 1.3), pos + Vector3(0, 0.85, 0),
			body_mat, Vector3.ONE, "Elder%d" % idx)
	var head := _mesh(parent, _sphere_mesh(0.16), pos + Vector3(0, 1.62, 0),
			body_mat, Vector3.ONE, "ElderHead%d" % idx)
	head.material_override = body_mat
	return body


func _make_sabu(parent: Node3D, pos: Vector3) -> Node3D:
	var sabu := Node3D.new()
	sabu.name = "Sabu"
	parent.add_child(sabu)
	sabu.position = pos
	_mesh(sabu, _cyl_mesh(0.3, 0.42, 1.2), Vector3(0, 0.6, 0),
			_mat("robe_purple", Color(0.32, 0.18, 0.45)), Vector3.ONE, "Robe")
	_mesh(sabu, _sphere_mesh(0.18), Vector3(0, 1.36, 0),
			_mat("fur_black", Color(0.1, 0.1, 0.12)), Vector3.ONE, "Head")
	_mesh(sabu, _mesh_torus(0.4, 0.46), Vector3(0, 0.78, 0),
			_mat("sash_green", Color(0.25, 0.55, 0.3)), Vector3(1, 0.5, 1), "Sash")
	var staff := _mesh(sabu, _cyl_mesh(0.03, 0.04, 1.7), Vector3(0.34, 0.85, -0.1),
			_mat("staff_wood", Color(0.3, 0.22, 0.15)), Vector3.ONE, "Staff")
	staff.rotation.z = -0.12
	return sabu


func _mesh_torus(inner: float, outer: float) -> TorusMesh:
	var m := TorusMesh.new()
	m.inner_radius = inner
	m.outer_radius = outer
	return m


func _build_act_grove() -> Node3D:
	var act := Node3D.new()
	act.name = "ActGrove"
	sets_root.add_child(act)
	_mesh(act, _cyl_mesh(9.5, 10.0, 0.3), Vector3(0, -0.15, 0),
			_mat("grove_ground", Color(0.18, 0.2, 0.14)), Vector3.ONE, "Ground")
	var elders: Array[MeshInstance3D] = []
	for i in 10:
		var ang := TAU * i / 10.0
		var pos := Vector3(cos(ang) * 6.0, 0, sin(ang) * 6.0)
		_mesh(act, _cyl_mesh(0.5, 0.6, 0.7), pos + Vector3(0, 0.35, 0),
				_mat("pedestal", Color(0.35, 0.34, 0.3)), Vector3.ONE, "Ped%d" % i)
		elders.append(_make_elder(act, pos + Vector3(0, 0.7, 0), i))
	act.set_meta("elders", elders)
	var sabu := _make_sabu(act, Vector3(0, 0, 0))
	sabu.visible = false
	act.set_meta("sabu", sabu)
	return act


func _build_act_tower() -> Node3D:
	var act := Node3D.new()
	act.name = "ActTower"
	sets_root.add_child(act)
	_mesh(act, _box_mesh(Vector3(30, 0.4, 30)), Vector3(0, -0.2, 0),
			_mat("tower_ground", Color(0.12, 0.12, 0.13)), Vector3.ONE, "Ground")
	_mesh(act, _box_mesh(Vector3(7, 12, 7)), Vector3(0, 6, -8),
			_mat("tower", Color(0.15, 0.15, 0.17)), Vector3.ONE, "Tower")
	_mesh(act, _box_mesh(Vector3(3, 1.4, 0.4)), Vector3(0, 2.2, -4.5),
			_mat("void", Color(0.02, 0.02, 0.03)), Vector3.ONE, "Doorway")
	# Ryco — silhueta azul com próteses (N10).
	_mesh(act, _cyl_mesh(0.26, 0.34, 1.3), Vector3(0, 0.95, 0),
			_mat("ryco_blue", Color(0.16, 0.35, 0.55)), Vector3.ONE, "RycoBody")
	_mesh(act, _sphere_mesh(0.2), Vector3(0, 1.78, 0),
			_mat("ryco_blue", Color(0.16, 0.35, 0.55)), Vector3.ONE, "RycoHead")
	_mesh(act, _box_mesh(Vector3(0.16, 0.7, 0.16)), Vector3(0.5, 1.0, 0.1),
			_mat("prosthetic", Color(0.55, 0.58, 0.62)), Vector3.ONE, "ProstheticArm")
	_mesh(act, _box_mesh(Vector3(0.18, 0.2, 0.3)), Vector3(0.5, 0.62, 0.18),
			_mat("prosthetic", Color(0.55, 0.58, 0.62)), Vector3.ONE, "ProstheticHand")
	_mesh(act, _box_mesh(Vector3(0.2, 0.16, 0.42)), Vector3(-0.14, 0.08, 0.05),
			_mat("prosthetic", Color(0.5, 0.52, 0.56)), Vector3.ONE, "ProstheticFoot")
	_mesh(act, _sphere_mesh(0.03), Vector3(-0.08, 1.82, -0.17),
			_mat("ryco_eye", Color(0.4, 0.9, 1.0), true), Vector3.ONE, "EyeL")
	_mesh(act, _sphere_mesh(0.03), Vector3(0.08, 1.82, -0.17),
			_mat("ryco_eye", Color(0.4, 0.9, 1.0), true), Vector3.ONE, "EyeR")
	# Pilar demonstração (quebra em duas partes).
	_mesh(act, _box_mesh(Vector3(0.7, 1.6, 0.7)), Vector3(2.6, 0.8, -1.0),
			_mat("pillar", Color(0.28, 0.28, 0.3)), Vector3.ONE, "PillarBase")
	var top := _mesh(act, _box_mesh(Vector3(0.7, 1.6, 0.7)), Vector3(2.6, 2.4, -1.0),
			_mat("pillar", Color(0.28, 0.28, 0.3)), Vector3.ONE, "PillarTop")
	act.set_meta("pillar_top", top)
	return act


func _build_act_room() -> Node3D:
	var act := Node3D.new()
	act.name = "ActRoom"
	sets_root.add_child(act)
	_mesh(act, _box_mesh(Vector3(12, 0.3, 10)), Vector3(0, -0.15, 0),
			_mat("room_floor", Color(0.2, 0.16, 0.12)), Vector3.ONE, "Floor")
	_mesh(act, _box_mesh(Vector3(2.6, 0.16, 1.4)), Vector3(0, 0.5, -1.6),
			_mat("desk", Color(0.32, 0.24, 0.16)), Vector3.ONE, "Desk")
	_mesh(act, _box_mesh(Vector3(0.9, 0.06, 0.16)), Vector3(-0.3, 0.6, -1.4),
			_mat("sash_prop", Color(0.25, 0.55, 0.3)), Vector3.ONE, "SashProp")
	for i in 3:
		_mesh(act, _cyl_mesh(0.04, 0.04, 0.14), Vector3(-0.1 + i * 0.14, 0.66, -1.4),
			_mat("potion", Color(0.5, 0.8, 0.4), true), Vector3.ONE, "Potion%d" % i)
	for i in 9:
		_mesh(act, _box_mesh(Vector3(0.22, 0.0, 0.3)), Vector3(-1.6 + i * 0.36, 0.59, -1.7),
			_mat("paper", Color(0.85, 0.82, 0.75)), Vector3.ONE, "Scheme%d" % i)
	var sabu := _make_sabu(act, Vector3(0.9, 0, -0.4))
	act.set_meta("sabu", sabu)
	# Visão dimensional: fios dourados + janela para o quintal de Sorypez.
	var threads: Array[MeshInstance3D] = []
	for i in 12:
		var ang := TAU * i / 12.0
		var thread := _mesh(act, _sphere_mesh(0.03),
				Vector3(cos(ang) * 1.2, 0.5 + (i % 3) * 0.3, sin(ang) * 1.2),
				_mat("thread", Color(1.0, 0.85, 0.45, 0.0), true, 0.0), Vector3.ONE, "Thread%d" % i)
		threads.append(thread)
	act.set_meta("threads", threads)
	var vision := Node3D.new()
	vision.name = "Vision"
	act.add_child(vision)
	vision.position = Vector3(0, 0, 2.6)
	var disc := _mesh(vision, _cyl_mesh(1.6, 1.6, 0.04), Vector3(0, 0.03, 0),
			_mat("yard", Color(0.35, 0.55, 0.3), true, 0.0), Vector3.ONE, "YardDisc")
	vision.set_meta("disc", disc)
	var cat := _mesh(vision, _cyl_mesh(0.09, 0.11, 0.32), Vector3(0, 0.2, 0),
			_mat("neko_sil", Color(0.85, 0.5, 0.15), true, 0.0), Vector3.ONE, "Cat")
	_mesh(vision, _cyl_mesh(0.0, 0.04, 0.1), Vector3(-0.05, 0.4, -0.02),
			_mat("neko_sil", Color(0.85, 0.5, 0.15), true, 0.0), Vector3.ONE, "CatEarL")
	_mesh(vision, _cyl_mesh(0.0, 0.04, 0.1), Vector3(0.05, 0.4, -0.02),
			_mat("neko_sil", Color(0.85, 0.5, 0.15), true, 0.0), Vector3.ONE, "CatEarR")
	var butterfly := _mesh(vision, _box_mesh(Vector3(0.06, 0.02, 0.06)), Vector3(0.3, 0.5, -0.2),
			_mat("butterfly", Color(0.9, 0.5, 0.7), true, 0.0), Vector3.ONE, "Butterfly")
	vision.set_meta("cat", cat)
	vision.set_meta("butterfly", butterfly)
	var bfly_tw := butterfly.create_tween().set_loops()
	bfly_tw.set_parallel(true)
	bfly_tw.tween_property(butterfly, "position", Vector3(-0.3, 0.7, 0.2), 2.0)
	bfly_tw.chain().tween_property(butterfly, "position", Vector3(0.3, 0.5, -0.2), 2.0)
	vision.visible = false
	act.set_meta("vision", vision)
	return act


func _build_act_sky() -> Node3D:
	var act := Node3D.new()
	act.name = "ActSky"
	sets_root.add_child(act)
	for i in 70:
		var dir := Vector3(randf_range(-1, 1), randf_range(0.12, 1.0), randf_range(-1, 1)).normalized()
		_mesh(act, _sphere_mesh(randf_range(0.05, 0.12)), dir * randf_range(45, 70),
				_mat("stars", Color(0.85, 0.87, 0.95), true, randf_range(0.4, 0.95)),
				Vector3.ONE, "Star%d" % i)
	_star = _mesh(act, _sphere_mesh(0.5), Vector3(-46, 30, -26),
			_mat("the_star", Color(1.0, 0.85, 0.4), true), Vector3.ONE, "TheStar")
	return act


# --- Sequência ------------------------------------------------------------

func _run() -> void:
	# CENA 1 — preto, poeira, primeira frase.
	_activate("black")
	_mood(Color(0.01, 0.01, 0.015), Color(0.05, 0.05, 0.06), Color(1, 1, 1), 0.0)
	camera.position = Vector3(0, 1.2, 4)
	_aim.position = Vector3(0, 0.8, 0)
	_play(SFX_DRONE, -6.0)
	await _hold(2.5)
	bar.fade_to(0.0, 1.5)
	await _hold(1.5)
	await _show_narration(0)
	if _skip:
		_finish()
		return
	acts_done += 1

	# CENA 2 — voo sobre Zephyros.
	_activate("world")
	_mood(Color(0.45, 0.55, 0.68), Color(0.5, 0.5, 0.55), Color(1.0, 0.93, 0.8), 1.1)
	camera.position = Vector3(0, 30, 42)
	_aim.position = Vector3(0, 0, 0)
	_play(SFX_WHOOSH, -6.0)
	bar.fade_to(0.0, 1.6)
	_show_narration(1)
	_cam_to(Vector3(8, 7, 20), Vector3(0, 1, 0), 12.0)
	await _hold(12.0)
	_play(SFX_WHOOSH, -8.0)
	_cam_to(Vector3(66, 9, 22), Vector3(70, 1.5, 6), 12.0)
	await _hold(12.0)
	_cam_to(Vector3(35, 26, 34), Vector3(35, 0, 0), 12.0)
	await _hold(12.0)
	if _skip:
		_finish()
		return
	acts_done += 1

	# CENA 3 — mural dos sábios.
	_activate("mural")
	_mood(Color(0.3, 0.28, 0.24), Color(0.4, 0.38, 0.36), Color(1.0, 0.85, 0.65), 0.9)
	camera.position = Vector3(0, 2.6, 9)
	_aim.position = Vector3(0, 3.2, -3.3)
	bar.fade_to(0.0, 1.6)
	_show_narration(2)
	var beams: Array = (_sets["mural"] as Node3D).get_meta("beams")
	for i in beams.size():
		if _skip:
			break
		var beam := beams[i] as MeshInstance3D
		var tw := create_tween()
		tw.tween_property(beam, "position:y", 6.0, 1.1)
		tw.parallel().tween_property(beam, "scale", Vector3(1, 1, 1), 1.1)
		_play(SFX_CHIME, -14.0)
		await _hold(1.35)
	# Dois dons ilustrativos: fogo e gelo (proteção).
	_play(SFX_THUD, -4.0)
	for i in 7:
		var ember := _mesh(_sets["mural"], _sphere_mesh(0.09),
				Vector3(-2.0 + randf_range(-0.5, 0.5), 0.6, 2.0),
				_mat("fire", Color(1.0, 0.5, 0.15), true), Vector3.ONE, "Ember%d" % i)
		var etw := ember.create_tween()
		etw.set_parallel(true)
		etw.tween_property(ember, "position",
				ember.position + Vector3(randf_range(-1.0, 1.0), 2.0, randf_range(-1.0, 1.0)), 0.7)
		etw.tween_property((ember.material_override as StandardMaterial3D), "albedo_color:a", 0.0, 0.7)
	var fire_tween := create_tween()
	fire_tween.tween_interval(0.75)
	fire_tween.tween_callback(_play.bind(SFX_THUD, -4.0))
	await _hold(2.2)
	var ice := _mesh(_sets["mural"], _box_mesh(Vector3(3.2, 1.8, 0.4)), Vector3(2.5, 0.9, 2.2),
			_mat("ice3", Color(0.55, 0.8, 0.95, 0.0), false, 0.0), Vector3.ONE, "IceWall")
	var itw := ice.create_tween().set_parallel(true)
	itw.tween_property(ice, "scale:y", 1.0, 0.9)
	itw.tween_property((ice.material_override as StandardMaterial3D), "albedo_color:a", 0.75, 0.9)
	_play(SFX_CHIME, -8.0)
	await _hold(2.5)
	if _skip:
		_finish()
		return
	acts_done += 1

	# CENA 4 — guerras e o preço.
	_activate("wars")
	_mood(Color(0.14, 0.13, 0.12), Color(0.22, 0.2, 0.19), Color(0.9, 0.8, 0.7), 0.5)
	camera.position = Vector3(0, 1.0, 7)
	_aim.position = Vector3(0, 0.8, 0)
	bar.fade_to(0.0, 1.6)
	_show_narration(3)
	_shake = 0.05
	_play(SFX_THUD, -2.0)
	var wflash := _mesh(_sets["wars"], _sphere_mesh(0.4), Vector3(-3.0, 1.0, 0.0),
			_mat("war_flash", Color(1.0, 0.6, 0.2), true), Vector3.ONE, "WFlash")
	var wtw := wflash.create_tween()
	wtw.tween_property(wflash, "scale", Vector3(4, 2.5, 4), 0.5)
	wtw.parallel().tween_property((wflash.material_override as StandardMaterial3D), "albedo_color:a", 0.0, 0.5)
	await _hold(6.0)
	var ice2 := (_sets["wars"] as Node3D).get_meta("ice") as MeshInstance3D
	var itw2 := ice2.create_tween().set_parallel(true)
	itw2.tween_property(ice2, "scale", Vector3(1, 1, 1), 0.8)
	_play(SFX_CHIME, -10.0)
	await _hold(6.0)
	_play(SFX_BELL_DEEP, -8.0)
	var kneeler := (_sets["wars"] as Node3D).get_meta("kneeler") as MeshInstance3D
	var ktw := kneeler.create_tween()
	ktw.tween_property(kneeler, "rotation:x", -1.1, 1.2)
	ktw.parallel().tween_property(kneeler, "position:y", 0.3, 1.2)
	_shake = 0.0
	await _hold(5.0)
	if _skip:
		_finish()
		return
	acts_done += 1

	# CENA 5 — a geração atual.
	_activate("grove")
	_mood(Color(0.2, 0.18, 0.22), Color(0.26, 0.24, 0.28), Color(1.0, 0.7, 0.5), 0.55)
	camera.position = Vector3(10, 3.4, 0)
	_aim.position = Vector3(0, 1.4, 0)
	bar.fade_to(0.0, 1.6)
	_show_narration(4)
	var grove := _sets["grove"] as Node3D
	var elders: Array = grove.get_meta("elders")
	var orbit_tw := create_tween()
	orbit_tw.tween_property(camera, "position", Vector3(-8.0, 3.0, 5.0), 24.0) \
			.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	await _hold(5.0)
	for i in elders.size():
		if _skip:
			break
		_play(SFX_BELL if i % 2 == 0 else SFX_BELL_DEEP, -10.0)
		var elder := elders[i] as MeshInstance3D
		var emat := elder.material_override as StandardMaterial3D
		var etw := create_tween().set_parallel(true)
		etw.tween_property(emat, "albedo_color:a", 0.0, 1.3)
		for p in 4:
			var ash := _mesh(grove, _sphere_mesh(0.05),
					elder.position + Vector3(randf_range(-0.2, 0.2), 1.4, randf_range(-0.2, 0.2)),
					_mat("ash", Color(0.6, 0.6, 0.62, 0.8), true, 0.8), Vector3.ONE, "Ash%d_%d" % [i, p])
			var atw := ash.create_tween()
			atw.set_parallel(true)
			atw.tween_property(ash, "position:y", elder.position.y + 2.6, 1.6)
			atw.tween_property((ash.material_override as StandardMaterial3D), "albedo_color:a", 0.0, 1.6)
		await _hold(1.9)
	var sabu := grove.get_meta("sabu") as Node3D
	sabu.visible = true
	_play(SFX_BELL_DEEP, -4.0)
	_cam_to(Vector3(2.4, 1.8, 4.6), Vector3(0, 1.1, 0), 4.0)
	await _hold(7.0)
	if _skip:
		_finish()
		return
	acts_done += 1

	# CENA 6 — Ryco.
	_activate("tower")
	_mood(Color(0.05, 0.06, 0.09), Color(0.1, 0.1, 0.14), Color(0.6, 0.7, 0.9), 0.25)
	camera.position = Vector3(-1.4, 0.7, 4.2)
	_aim.position = Vector3(0.3, 1.3, 0)
	bar.fade_to(0.0, 1.6)
	_play(SFX_DRONE, -8.0)
	await _hold(2.0)
	_play(SFX_THUD, -6.0)
	await _hold(2.2)
	_play(SFX_THUD, -6.0)
	await _hold(2.6)
	_show_narration(5)
	await _hold(4.0)
	_play(SFX_THUD, -2.0)
	_shake = 0.08
	var tower := _sets["tower"] as Node3D
	var top := tower.get_meta("pillar_top") as MeshInstance3D
	var ptw := create_tween().set_parallel(true)
	ptw.tween_property(top, "rotation:x", 0.5, 0.9)
	ptw.tween_property(top, "position:y", 0.5, 0.9).set_ease(Tween.EASE_IN)
	for p in 6:
		var dust := _mesh(tower, _sphere_mesh(0.06), Vector3(2.6, 2.2, -1.0),
				_mat("pdust", Color(0.5, 0.5, 0.52, 0.8), true, 0.8), Vector3.ONE, "PDust%d" % p)
		var dtw := dust.create_tween()
		dtw.set_parallel(true)
		dtw.tween_property(dust, "position", dust.position + Vector3(randf_range(-1.2, 1.2), randf_range(-0.8, 0.4), randf_range(-1.2, 1.2)), 0.8)
		dtw.tween_property((dust.material_override as StandardMaterial3D), "albedo_color:a", 0.0, 0.8)
	await _hold(4.0)
	_shake = 0.0
	await _hold(3.0)
	if _skip:
		_finish()
		return
	acts_done += 1

	# CENA 7 — a decisão de Sabu.
	_activate("room")
	_mood(Color(0.07, 0.06, 0.08), Color(0.2, 0.17, 0.15), Color(1.0, 0.75, 0.5), 0.5)
	camera.position = Vector3(2.8, 1.6, 3.4)
	_aim.position = Vector3(0, 0.9, -1.2)
	bar.fade_to(0.0, 1.6)
	await _hold(2.0)
	_show_narration(6)
	var room := _sets["room"] as Node3D
	# Nove esquemas riscados (os nove anciões).
	for i in 9:
		var stroke := _mesh(room, _box_mesh(Vector3(0.34, 0.02, 0.03)), Vector3(-1.6 + i * 0.36, 0.6, -1.72),
				_mat("stroke", Color(0.5, 0.15, 0.1)), Vector3.ONE, "Stroke%d" % i)
		stroke.rotation.y = 0.5
		_play(SFX_CHIME, -20.0)
		await _hold(0.7)
	# A visão: fios dourados e o quintal de Sorypez.
	_play(SFX_CHIME, -8.0)
	var threads: Array = room.get_meta("threads")
	for thread in threads:
		var ttw := create_tween()
		ttw.tween_property(((thread as MeshInstance3D).material_override as StandardMaterial3D), "albedo_color:a", 0.9, 1.4)
	await _hold(3.0)
	var vision := room.get_meta("vision") as Node3D
	vision.visible = true
	var vmat := (vision.get_meta("disc") as MeshInstance3D).material_override as StandardMaterial3D
	var vtw := create_tween().set_parallel(true)
	vtw.tween_property(vmat, "albedo_color:a", 0.95, 1.6)
	for path in ["Cat", "CatEarL", "CatEarR", "Butterfly"]:
		var node := vision.get_node(path) as MeshInstance3D
		var nmat := node.material_override as StandardMaterial3D
		var ntw := create_tween()
		ntw.tween_property(nmat, "albedo_color:a", 1.0, 1.8)
	await _hold(6.0)
	if _skip:
		_finish()
		return
	acts_done += 1

	# CENA 8 — a estrela e o título.
	_activate("sky")
	_mood(Color(0.02, 0.03, 0.06), Color(0.1, 0.11, 0.16), Color(0.7, 0.8, 1.0), 0.15)
	camera.position = Vector3(0, 2, 14)
	_aim.position = Vector3(0, 12, -30)
	bar.fade_to(0.0, 1.8)
	await _hold(1.5)
	_show_narration(7)
	_play(SFX_WHOOSH, -4.0)
	var stw := create_tween()
	stw.tween_property(_star, "position", Vector3(18, 4, -48), 6.0) \
			.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await _hold(6.0)
	bar.flash_white(0.4)
	_play(SFX_CHIME, -2.0)
	await _hold(1.2)
	bar.hide_bar()
	bar.show_title()
	_play(SFX_BELL, -6.0)
	await _hold(3.5)
	acts_done += 1
	_finish()


func _finish() -> void:
	if _finished:
		return
	_finished = true
	finished_flag = true
	bar.hide_bar()
	bar.fade_to(1.0, 0.9)
	await _hold(1.0)
	finished.emit()
	if get_tree().current_scene == self:
		get_tree().change_scene_to_file(NEXT_SCENE)
