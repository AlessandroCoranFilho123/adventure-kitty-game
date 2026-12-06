class_name OpeningCutscene3D
extends Node3D

## Cutscene de abertura v2 — CONTROLADOR ÚNICO de tempo (AK-147).
##
## A sequência é uma timeline linear de 5 atos (1 bloco da narração oficial
## N32 por ato). Toda espera passa por `_wait()`; F apenas completa o texto do
## bloco corrente (`NarratorBar.complete_block`) e NUNCA pula câmera. ESC
## pede o pulo; a timeline termina o ato corrente, faz o MESMO fade de saída
## (AK-148) e só então troca de cena. Não há rotina assíncrona concorrente.
##
## Cenários: placeholders procedurais de `OpeningCutsceneSets` (Fase 1);
## substituíveis na Fase 2 sem tocar nesta timeline. Acessibilidade: tremor e
## clarão consultam `GameSettings.get_reduce_shake()/get_reduce_flash()` em
## cada efeito (Q25/AK-063). Música contínua (G51) com marcas nomeadas para a
## futura trilha (G33/Q21).

const NEXT_SCENE: String = "res://scenes/world/house.tscn"
const NARRATION_PATH: String = "res://data/dialogue/opening_narration.tres"
const MUSIC_PATH: String = "res://assets/audio/music/cutscene.wav"
const MUSIC_VOLUME_DB: float = -8.0
const FINISH_FADE_SECONDS: float = 1.0
## Velocidade da animação de escrita (GATE pós-v2, ordem do criador: textos
## passavam devagar demais). 2.0 = dobro da velocidade de revelação.
const TEXT_REVEAL_SPEED: float = 2.0

const ACTS_TOTAL: int = 5
const ACT_SECONDS := [34.0, 32.0, 44.0, 42.0, 46.0]

const GOLD := Color(0.851, 0.647, 0.247)
const BG_COLD := Color(0.012, 0.016, 0.028)
const AMBIENT_COLD := Color(0.16, 0.18, 0.24)
const MOON_COLD := Color(0.62, 0.72, 0.95)
const BG_WAR := Color(0.03, 0.022, 0.018)
const AMBIENT_WAR := Color(0.24, 0.17, 0.12)
const SUN_WAR := Color(0.95, 0.7, 0.45)
const BG_TERROR := Color(0.008, 0.012, 0.022)
const AMBIENT_TERROR := Color(0.12, 0.15, 0.22)
const SUN_TERROR := Color(0.5, 0.62, 0.9)

## Multiplicador para testes automatizados (smoke usa valor alto).
@export var playback_speed: float = 1.0
## Sequência oficial (N32) — o .tscn injeta o .tres; fallback por caminho.
@export var narration: DialogueSequence

signal finished
## Marca de trilha nomeada (G33/Q21): não troca a faixa atual (G51).
signal music_cue(cue: StringName)

@onready var camera: Camera3D = $CineCamera
@onready var sun: DirectionalLight3D = $Sun
@onready var sets_root: OpeningCutsceneSets = $Sets
@onready var bar: NarratorBar = $NarratorLayer
@onready var env: Environment = $WorldEnvironment.environment

## Contrato dos testes automatizados.
var acts_done: int = 0
var finished_flag: bool = false
var total_duration: float = 0.0
var progress_ratio: float = 0.0
## Sequência de marcas emitidas (validada pelo smoke).
var music_cues: Array[StringName] = []

var _aim: Node3D
var _audio_pool: CineAudioPool
var _bg_music: RegionMusic
var _camera_tween: Tween
var _timeline_elapsed: float = 0.0
var _shake_strength: float = 0.0
var _skip_requested: bool = false
var _finished: bool = false


func _ready() -> void:
	for seconds: float in ACT_SECONDS:
		total_duration += seconds
	if narration == null:
		narration = load(NARRATION_PATH) as DialogueSequence
	_aim = Node3D.new()
	_aim.name = "CameraAim"
	add_child(_aim)
	GameSettings.ensure_audio_buses()
	_audio_pool = CineAudioPool.new()
	_audio_pool.name = "AudioPool"
	add_child(_audio_pool)
	sets_root.build()
	bar.configure_acts(ACTS_TOTAL)
	bar.fade_rect.color = Color(0, 0, 0, 1)
	_setup_night()
	_bg_music = RegionMusic.new()
	_bg_music.name = "CutsceneMusic"
	add_child(_bg_music)
	_bg_music.play(MUSIC_PATH, MUSIC_VOLUME_DB)
	_run()


func _process(delta: float) -> void:
	if camera != null and _aim != null:
		camera.look_at(_aim.global_position, Vector3.UP)
	if _shake_strength > 0.0:
		camera.h_offset = randf_range(-_shake_strength, _shake_strength)
		camera.v_offset = randf_range(-_shake_strength, _shake_strength)
	else:
		camera.h_offset = 0.0
		camera.v_offset = 0.0
	if _finished:
		return
	_timeline_elapsed = minf(
			_timeline_elapsed + delta * maxf(playback_speed, 0.01), total_duration)
	progress_ratio = 0.0 if total_duration <= 0.0 else _timeline_elapsed / total_duration
	bar.set_progress_ratio(progress_ratio)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		request_skip()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact"):
		# G46: só a ligação de interagir (F padrão) completa o texto corrente.
		bar.complete_block()
		get_viewport().set_input_as_handled()


## Pula a cutscene sem concorrência: apenas sinaliza; a timeline executa o
## fade de saída única e só então troca de cena (AK-147/AK-148).
func request_skip() -> void:
	_skip_requested = true
	bar.complete_block()


# --- Base da timeline --------------------------------------------------------

func _sec(seconds: float) -> float:
	return seconds / maxf(playback_speed, 0.01)


## Espera escalada; devolve `false` quando o pulo foi pedido.
func _wait(seconds: float) -> bool:
	var target := _sec(seconds)
	var elapsed := 0.0
	while elapsed < target:
		if _skip_requested:
			return false
		await get_tree().process_frame
		elapsed += get_process_delta_time()
	return true


func _setup_night() -> void:
	env.background_color = BG_COLD
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = AMBIENT_COLD
	env.ambient_light_energy = 1.0
	env.fog_enabled = true
	env.fog_light_color = Color(0.16, 0.2, 0.3)
	env.fog_density = 0.006
	sun.light_color = MOON_COLD
	sun.light_energy = 0.55
	sun.rotation_degrees = Vector3(-28, 180, 0)
	sun.shadow_enabled = false


func _mood(bg: Color, ambient: Color, sun_color: Color, energy: float,
		seconds: float) -> void:
	var tween := create_tween().set_parallel(true)
	tween.tween_property(env, "background_color", bg, _sec(seconds))
	tween.tween_property(env, "ambient_light_color", ambient, _sec(seconds))
	tween.tween_property(sun, "light_color", sun_color, _sec(seconds))
	tween.tween_property(sun, "light_energy", energy, _sec(seconds))


func _activate(set_name: String) -> void:
	sets_root.activate(set_name)


func _cam_set(pos: Vector3, aim: Vector3, fov: float) -> void:
	if _camera_tween != null and _camera_tween.is_valid():
		_camera_tween.kill()
	camera.position = pos
	_aim.position = aim
	camera.fov = fov


func _cam_to(pos: Vector3, aim: Vector3, fov: float, seconds: float) -> void:
	if _camera_tween != null and _camera_tween.is_valid():
		_camera_tween.kill()
	var duration := _sec(seconds)
	_camera_tween = create_tween().set_parallel(true)
	_camera_tween.tween_property(camera, "position", pos, duration) \
			.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	_camera_tween.tween_property(_aim, "position", aim, duration) \
			.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	_camera_tween.tween_property(camera, "fov", fov, duration) \
			.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)


func _fade(alpha: float, seconds: float) -> void:
	bar.fade_to(alpha, _sec(seconds))


func _flash(alpha: float, seconds: float) -> void:
	if GameSettings.get_reduce_flash():
		bar.flash_white(0.25, maxf(_sec(seconds), 1.2))
	else:
		bar.flash_white(alpha, _sec(seconds))


func _set_shake(strength: float) -> void:
	_shake_strength = 0.0 if GameSettings.get_reduce_shake() else strength


func _cue(cue: StringName) -> void:
	music_cues.append(cue)
	music_cue.emit(cue)


func _narrate(index: int, delay: float, reveal_seconds: float) -> void:
	if narration == null or index < 0 or index >= narration.lines.size():
		return
	bar.show_block(narration.lines[index].text,
			_sec(reveal_seconds / TEXT_REVEAL_SPEED), _sec(delay))


func _bump_act() -> void:
	acts_done += 1


# --- Efeitos de cena ---------------------------------------------------------

func _destiny_touch(parent: Node3D, pos: Vector3, delay: float) -> void:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(GOLD.r, GOLD.g, GOLD.b, 0.0)
	var sphere := SphereMesh.new()
	sphere.radius = 0.13
	sphere.height = 0.26
	var node := MeshInstance3D.new()
	node.mesh = sphere
	node.material_override = mat
	node.position = pos
	parent.add_child(node)
	var tween := create_tween()
	tween.tween_interval(_sec(delay))
	tween.tween_property(mat, "albedo_color:a", 0.9, _sec(0.6))
	tween.tween_property(mat, "albedo_color:a", 0.3, _sec(0.4))


func _pulse_at(parent: Node3D, pos: Vector3, radius: float, delay: float,
		fade_in: float, fade_out: float) -> void:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(GOLD.r, GOLD.g, GOLD.b, 0.0)
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	var node := MeshInstance3D.new()
	node.mesh = sphere
	node.material_override = mat
	node.position = pos
	parent.add_child(node)
	var tween := create_tween()
	tween.tween_interval(_sec(delay))
	tween.tween_property(mat, "albedo_color:a", 0.9, _sec(fade_in))
	tween.tween_property(mat, "albedo_color:a", 0.0, _sec(fade_out))
	tween.tween_callback(node.queue_free)


# --- Roteiro -----------------------------------------------------------------

func _run() -> void:
	await _act_1()
	if _skip_requested:
		_finish()
		return
	_bump_act()
	await _act_2()
	if _skip_requested:
		_finish()
		return
	_bump_act()
	await _act_3()
	if _skip_requested:
		_finish()
		return
	_bump_act()
	await _act_4()
	if _skip_requested:
		_finish()
		return
	_bump_act()
	await _act_5()
	if _skip_requested:
		_finish()
		return
	_bump_act()
	_finish()


func _act_1() -> void:
	## 1.1 estrelas (0–4) · 1.2 crane (4–18) · 1.3 órbita (18–34).
	_activate("plateau")
	_mood(BG_COLD, AMBIENT_COLD, MOON_COLD, 0.55, 0.01)
	_cam_set(Vector3(0, 14, 24), Vector3(0, 1.5, 0), 40.0)
	_cue(&"music_intro")
	_narrate(0, 1.0, 20.0)
	if not await _wait(0.6):
		return
	_fade(0.0, 2.4)
	if not await _wait(3.4):
		return
	_cam_to(Vector3(0, 2.6, 10.5), Vector3(0, 1.2, 0), 35.0, 14.0)
	if not await _wait(14.0):
		return
	_cam_to(Vector3(9.5, 3.8, 7.2), Vector3(0, 1.2, 0), 35.0, 16.0)
	if not await _wait(16.0):
		return


func _act_2() -> void:
	## 2.1 tilt-up (0–10) · 2.2 toques do destino (10–24) · 2.3 juramento (24–32).
	_activate("plateau")
	_mood(BG_COLD, AMBIENT_COLD, MOON_COLD, 0.55, 0.8)
	_narrate(1, 2.0, 18.0)
	_cam_set(Vector3(0, 0.45, 9.5), Vector3(0, 1.5, 0), 50.0)
	_cam_to(Vector3(0, 0.7, 9.0), Vector3(0, 3.6, 0), 50.0, 10.0)
	if not await _wait(10.0):
		return
	var plateau := sets_root.get_set("plateau")
	var sages: Array = plateau.get_meta("sages")
	_cam_set(Vector3(4.8, 1.6, 5.2), Vector3(0, 1.2, -1.0), 40.0)
	for i in sages.size():
		var sage := sages[i] as Node3D
		_destiny_touch(plateau, sage.position + Vector3(0, 1.35, 0), i * 1.2)
	if not await _wait(14.0):
		return
	_cam_set(Vector3(0, 2.2, 12.5), Vector3(0, 1.5, 0), 45.0)
	for sage_variant in sages:
		var sage := sage_variant as Node3D
		var arm_l := sage.get_meta("arm_l") as Node3D
		var arm_r := sage.get_meta("arm_r") as Node3D
		var oath := create_tween().set_parallel(true)
		oath.tween_property(arm_l, "rotation:z", -2.6, _sec(1.6))
		oath.tween_property(arm_r, "rotation:z", 2.6, _sec(1.6))
	if not await _wait(8.0):
		return


func _act_3() -> void:
	## 3.1 criação (0–12) · 3.2 procissão (12–28) · 3.3 sucessão (28–44).
	_cue(&"music_legacy")
	_mood(BG_COLD, AMBIENT_COLD, MOON_COLD, 0.5, 1.0)
	_narrate(2, 1.0, 30.0)
	_activate("plateau")
	var plateau := sets_root.get_set("plateau")
	var sages: Array = plateau.get_meta("sages")
	var sage := sages[0] as Node3D
	var satchel := sets_root.make_satchel(
			plateau, sage.position + Vector3(0, 1.05, 0))
	satchel.scale = Vector3(0.01, 0.01, 0.01)
	_cam_set(Vector3(3.9, 1.55, 1.2), sage.position + Vector3(0, 1.35, 0), 30.0)
	var form := create_tween().set_parallel(true)
	form.tween_property(satchel, "scale", Vector3.ONE, _sec(4.0)) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	form.tween_property((satchel.get_meta("mat") as StandardMaterial3D),
			"albedo_color:a", 1.0, _sec(0.6))
	_cam_to(Vector3(4.3, 1.5, 0.9), sage.position + Vector3(0, 1.35, 0), 30.0, 12.0)
	if not await _wait(12.0):
		return

	_activate("procession")
	var procession := sets_root.get_set("procession")
	var walkers: Array = procession.get_meta("walkers")
	_cam_set(Vector3(0, 2.2, 9.5), Vector3(0, 1.2, 0), 45.0)
	for walker_variant in walkers:
		var walker := walker_variant as Node3D
		var walk := create_tween()
		walk.tween_property(walker, "position:x", walker.position.x + 27.0, _sec(16.0)) \
				.set_trans(Tween.TRANS_LINEAR)
	if not await _wait(16.0):
		return

	_activate("succession")
	var succession := sets_root.get_set("succession")
	var elder := succession.get_meta("elder") as Node3D
	var gen_a := succession.get_meta("gen_a") as Node3D
	var gen_b := succession.get_meta("gen_b") as Node3D
	var relic := succession.get_meta("satchel") as Node3D
	_cam_set(Vector3(3.0, 1.5, 4.6), Vector3(0, 1.2, 0), 40.0)
	_crossfade_alpha(elder, 1.0, 0.0, 2.0, 2.0)
	_crossfade_alpha(gen_a, 0.0, 1.0, 5.0, 2.0)
	_crossfade_alpha(gen_a, 1.0, 0.0, 9.0, 1.5)
	_crossfade_alpha(gen_b, 0.0, 1.0, 11.0, 2.0)
	var pulse := create_tween().set_loops(3)
	pulse.tween_property(relic, "scale", Vector3(1.08, 1.08, 1.08), _sec(1.2))
	pulse.tween_property(relic, "scale", Vector3.ONE, _sec(1.2))
	if not await _wait(16.0):
		return


func _crossfade_alpha(node: Node3D, from: float, to: float, delay: float,
		seconds: float) -> void:
	var mat := node.get_meta("mat") as StandardMaterial3D
	mat.albedo_color.a = from
	var tween := create_tween()
	tween.tween_interval(_sec(delay))
	tween.tween_property(mat, "albedo_color:a", to, _sec(seconds))


func _act_4() -> void:
	## 4.1 sachês na laje (0–8) · 4.2 crane (8–20) · 4.3 luta (20–34) ·
	## 4.4 recuo (34–42).
	_cue(&"music_war")
	_mood(BG_WAR, AMBIENT_WAR, SUN_WAR, 0.8, 1.2)
	_narrate(3, 2.0, 28.0)
	_activate("battlefield")
	var field := sets_root.get_set("battlefield")
	var fallen := field.get_meta("fallen_sage") as Node3D
	_cam_set(Vector3(0, 2.6, 5.4), Vector3(0, 0.8, -2.0), 35.0)
	_cam_to(Vector3(0, 1.8, 3.4), Vector3(0, 0.75, -2.0), 35.0, 8.0)
	if not await _wait(8.0):
		return
	_cam_set(Vector3(-2, 12, 20), Vector3(0, 1, -8), 55.0)
	_cam_to(Vector3(8, 10.5, 16), Vector3(0, 1, -10), 55.0, 12.0)
	_set_shake(0.02)
	if not await _wait(12.0):
		return
	_set_shake(0.015)
	_cam_set(Vector3(4.2, 1.4, 4.8), fallen.position + Vector3(0, 1.1, 0), 40.0)
	for i in 3:
		_pulse_at(field, fallen.position + Vector3(0.2, 1.2, 0.3),
				0.22, 2.0 + i * 3.0, 0.25, 0.35)
	var kneel := create_tween()
	kneel.tween_interval(_sec(10.0))
	kneel.tween_property(fallen, "rotation:x", 0.55, _sec(2.0)) \
			.set_ease(Tween.EASE_IN)
	kneel.parallel().tween_property(fallen, "position:y", fallen.position.y - 0.28,
			_sec(2.0))
	if not await _wait(14.0):
		return
	_set_shake(0.0)
	_cam_to(Vector3(6.5, 3.8, 9.5), fallen.position + Vector3(0, 0.7, 0), 45.0, 8.0)
	if not await _wait(6.8):
		return
	_fade(1.0, 1.2)
	if not await _wait(1.2):
		return


func _act_5() -> void:
	## 5.1 nove quedas (0–12) · 5.2 Sabu (12–22) · 5.3 Ryco (22–36) ·
	## 5.4 passo/pulso e corte (36–46).
	_cue(&"music_terror")
	_mood(BG_TERROR, AMBIENT_TERROR, SUN_TERROR, 0.4, 1.0)
	_narrate(4, 6.0, 32.0)
	_activate("ruined")
	_fade(0.0, 1.5)
	var ruined := sets_root.get_set("ruined")
	var orbs: Array = ruined.get_meta("orbs")
	var fallen: Array = ruined.get_meta("fallen")
	_cam_set(Vector3(0, 4.2, 12.0), Vector3(0, 1.1, 0), 45.0)
	for i in orbs.size():
		var orb := orbs[i] as MeshInstance3D
		var orb_mat := orb.material_override as StandardMaterial3D
		var fade := create_tween()
		fade.tween_interval(_sec(i * 1.15))
		fade.tween_property(orb_mat, "albedo_color:a", 0.0, _sec(0.5))
		if i < fallen.size():
			var sage := fallen[i] as Node3D
			var drop := create_tween()
			drop.tween_interval(_sec(i * 1.15 + 0.2))
			drop.tween_property(sage, "rotation:x", 1.45, _sec(1.1)) \
					.set_ease(Tween.EASE_IN)
			drop.parallel().tween_property(sage, "position:y", sage.position.y - 0.6,
					_sec(1.1))
	if not await _wait(12.0):
		return

	_cam_set(Vector3(2.6, 1.5, 4.8), Vector3(0, 1.2, 0), 40.0)
	_cam_to(Vector3(1.6, 1.35, 3.4), Vector3(0, 1.15, 0), 40.0, 10.0)
	if not await _wait(10.0):
		return

	_activate("tower")
	_mood(BG_TERROR, AMBIENT_TERROR, SUN_TERROR, 0.3, 1.0)
	_cam_set(Vector3(0, 0.7, 4.0), Vector3(0, 2.4, -7.5), 30.0)
	_cam_to(Vector3(0, 0.75, 2.8), Vector3(0, 2.6, -7.5), 30.0, 14.0)
	if not await _wait(14.0):
		return

	var tower := sets_root.get_set("tower")
	var ryco := tower.get_meta("ryco") as Node3D
	var step := create_tween()
	step.tween_interval(_sec(2.0))
	step.tween_property(ryco, "position:z", ryco.position.z + 0.8, _sec(1.2)) \
			.set_ease(Tween.EASE_IN)
	_set_shake(0.03)
	_flash(0.18, 1.6)
	if not await _wait(6.0):
		return
	_set_shake(0.0)
	_fade(1.0, 1.5)
	if not await _wait(4.0):
		return


func _finish() -> void:
	if _finished:
		return
	_finished = true
	finished_flag = true
	_skip_requested = true
	if _camera_tween != null and _camera_tween.is_valid():
		_camera_tween.kill()
	_shake_strength = 0.0
	_timeline_elapsed = total_duration
	progress_ratio = 1.0
	bar.set_progress_ratio(1.0)
	bar.complete_block()
	bar.hide_bar()
	_cue(&"music_outro")
	# AK-148: o mesmo fade roda também no caminho de pular.
	var fade_seconds := _sec(FINISH_FADE_SECONDS)
	bar.fade_to(1.0, fade_seconds)
	if _bg_music != null and is_instance_valid(_bg_music):
		_bg_music.fade_out()
	await get_tree().create_timer(fade_seconds).timeout
	finished.emit()
	if get_tree().current_scene == self:
		get_tree().change_scene_to_file(NEXT_SCENE)
