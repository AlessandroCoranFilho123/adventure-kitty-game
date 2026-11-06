extends SceneTree

## Smoke test da cutscene de abertura (TEST_PLAN.md — camada de automação).
## Execução: godot --headless --path . --script res://tests/smoke_cutscene3d.gd
## Roda a cutscene inteira em velocidade acelerada e valida: carregamento,
## progressão pelos 8 atos, conclusão sem erros de runtime e sinal de fim.

const MAX_FRAMES: int = 2400
const SPEED: float = 40.0


func _initialize() -> void:
	_run()


func _run() -> void:
	print("=== Adventure Kitty — Smoke test da cutscene de abertura ===")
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
		printerr("SMOKE FALHOU: cutscene não concluiu em %d frames (atos: %d)." % [frames, cutscene.acts_done])
		quit(1)
		return
	if cutscene.acts_done < 8:
		printerr("SMOKE FALHOU: apenas %d de 8 atos concluídos." % cutscene.acts_done)
		quit(1)
		return
	print("SMOKE OK: 8 atos concluídos em %d frames (speed %.0fx)." % [frames, SPEED])
	quit(0)
