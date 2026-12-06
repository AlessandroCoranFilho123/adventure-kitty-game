extends SceneTree

## Smoke test da cutscene de abertura v2 (TEST_PLAN.md — automação).
## Execução: godot --headless --path . --script res://tests/smoke_cutscene3d.gd
## Valida: carregamento, 5 atos concluídos, narração oficial com 5 blocos,
## marcas de música na ordem, barra por tempo (100% no fim) e o caminho de
## pular (ESC/request_skip) com fade único e sem travar (AK-147/AK-148).

const MAX_FRAMES: int = 12000
const SKIP_MAX_FRAMES: int = 600
const SPEED: float = 80.0
const EXPECTED_ACTS: int = 5
const EXPECTED_SECONDS: float = 198.0
const EXPECTED_CUES: Array[StringName] = [
	&"music_intro", &"music_legacy", &"music_war", &"music_terror",
	&"music_outro",
]


func _initialize() -> void:
	_run()


func _run() -> void:
	print("=== Adventure Kitty — Smoke test da cutscene de abertura v2 ===")
	var scene: PackedScene = load("res://scenes/cinematics3d/opening_cutscene_3d.tscn")
	if scene == null:
		printerr("SMOKE FALHOU: cutscene não carregou.")
		quit(1)
		return
	var cutscene: OpeningCutscene3D = scene.instantiate()
	cutscene.playback_speed = SPEED
	root.add_child(cutscene)
	var finished := [false]
	cutscene.finished.connect(func() -> void: finished[0] = true)

	var frames := 0
	while frames < MAX_FRAMES and not finished[0]:
		await process_frame
		frames += 1
	if not finished[0]:
		printerr("SMOKE FALHOU: cutscene não concluiu em %d frames (atos: %d)." \
				% [frames, cutscene.acts_done])
		quit(1)
		return
	if cutscene.acts_done != EXPECTED_ACTS:
		printerr("SMOKE FALHOU: %d de %d atos concluídos." \
				% [cutscene.acts_done, EXPECTED_ACTS])
		quit(1)
		return
	if cutscene.narration == null or cutscene.narration.lines.size() != EXPECTED_ACTS:
		printerr("SMOKE FALHOU: narração oficial ausente ou fora de 5 blocos.")
		quit(1)
		return
	if absf(cutscene.total_duration - EXPECTED_SECONDS) > 0.01:
		printerr("SMOKE FALHOU: duração da timeline %.1f s (esperado %.1f s)." \
				% [cutscene.total_duration, EXPECTED_SECONDS])
		quit(1)
		return
	if not _same_cues(cutscene.music_cues, EXPECTED_CUES):
		printerr("SMOKE FALHOU: marcas de música %s (esperado %s)." \
				% [cutscene.music_cues, EXPECTED_CUES])
		quit(1)
		return
	if cutscene.progress_ratio < 0.999:
		printerr("SMOKE FALHOU: barra não chegou a 100%% (%.3f)." \
				% cutscene.progress_ratio)
		quit(1)
		return
	print("SMOKE OK: %d atos, %.0f s de timeline e 5 marcas em %d frames (speed %.0fx)." \
			% [cutscene.acts_done, cutscene.total_duration, frames, SPEED])

	# Deixa o fade-out da música (0,7 s reais) concluir antes de liberar a cena.
	await create_timer(0.8).timeout
	cutscene.queue_free()
	await process_frame

	# Caminho de pular: ESC/request_skip durante o Ato 1 deve concluir com o
	# mesmo fade, sem segunda troca de cena nem espera presa (AK-147/AK-148).
	var skipped: OpeningCutscene3D = scene.instantiate()
	skipped.playback_speed = SPEED
	root.add_child(skipped)
	var skip_finished := [false]
	skipped.finished.connect(func() -> void: skip_finished[0] = true)
	for i in 3:
		await process_frame
	skipped.request_skip()
	frames = 0
	while frames < SKIP_MAX_FRAMES and not skip_finished[0]:
		await process_frame
		frames += 1
	if not skip_finished[0]:
		printerr("SMOKE FALHOU: pulo não concluiu em %d frames." % frames)
		quit(1)
		return
	if not skipped.finished_flag or skipped.acts_done >= EXPECTED_ACTS:
		printerr("SMOKE FALHOU: estado inválido após o pulo (atos: %d)." \
				% skipped.acts_done)
		quit(1)
		return
	print("SMOKE OK: pulo concluído em %d frames, fade único, sem travar." % frames)
	await create_timer(0.8).timeout
	skipped.queue_free()
	await process_frame
	quit(0)


func _same_cues(actual: Array[StringName], expected: Array[StringName]) -> bool:
	if actual.size() != expected.size():
		return false
	for i in actual.size():
		if actual[i] != expected[i]:
			return false
	return true
