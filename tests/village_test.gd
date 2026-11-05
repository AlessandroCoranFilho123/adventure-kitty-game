extends Node

## Smoke test da vila do Reino 1 (TEST_PLAN.md 2.1).
## Execução: godot --headless --path . res://tests/village_test.tscn
## Roda em modo normal (com autoloads) porque valida SaveManager, respawn
## e roundtrip de save. Encerra com código de saída 0 (OK) ou 1 (falha).

const FRAMES_TO_RUN: int = 300


func _ready() -> void:
	_run()


func _run() -> void:
	print("=== Adventure Kitty — Smoke test da vila ===")
	var scene: PackedScene = load("res://scenes/world/village.tscn")
	if scene == null:
		_fail("vila não carregou")
		return
	var village: Node = scene.instantiate()
	add_child(village)
	await get_tree().process_frame

	# Tutorial de abertura (jogo novo): carrossel pausa o jogo; fechar despausa.
	var tutorial := village.get_node("Tutorial") as TutorialCarousel
	if tutorial == null:
		_fail("TutorialCarousel ausente na vila")
		return
	if not tutorial.visible or not get_tree().paused:
		_fail("tutorial não abriu/pausou no início de jogo novo")
		return
	tutorial.close()
	await get_tree().process_frame
	if tutorial.visible or get_tree().paused:
		_fail("tutorial não despausou ao ser fechado")
		return

	var player := village.get_node("Player") as Player
	if player == null:
		_fail("Player ausente na vila")
		return

	var npc_count := get_tree().get_nodes_in_group("npcs").size()
	var enemy_count := get_tree().get_nodes_in_group("enemies").size()
	print("NPCs: %d · Inimigos: %d" % [npc_count, enemy_count])
	if npc_count < 2:
		_fail("NPCs ausentes na vila")
		return
	if enemy_count < 3:
		_fail("inimigos ausentes no campo")
		return

	for i in range(FRAMES_TO_RUN):
		await get_tree().physics_frame

	if not player.health.is_dead and player.health.current_health < player.health.max_health:
		_fail("Neko levou dano no spawn — inimigos muito próximos")
		return

	# Roundtrip de save (usa o autoload SaveManager — modo normal de execução)
	if not SaveManager.save_slot(2, village.collect_save_data()):
		_fail("save_slot retornou false")
		return
	var loaded: Dictionary = SaveManager.load_slot(2)
	if loaded.is_empty() or str(loaded.get("location", "")) != "Aldeia (Reino 1)":
		_fail("roundtrip de save/load falhou")
		return
	SaveManager.delete_slot(2)

	# Respawn: mata o player e aguarda o timer de respawn
	player.health.take_damage(player.health.current_health)
	await get_tree().create_timer(CombatDefaults.RESPAWN_DELAY + 0.5).timeout
	if player.state == Player.State.DEAD or player.health.is_dead:
		_fail("respawn após morte não ocorreu")
		return
	if player.global_position != village.get_node("PlayerSpawn").global_position:
		_fail("respawn em posição incorreta")
		return

	var pos := player.global_position
	if absf(pos.x) > 400.0 or absf(pos.y) > 260.0:
		_fail("posição de Neko fora dos limites da vila")
		return

	# Caminho "Continuar": com pending_load, o tutorial NÃO abre.
	SaveManager.pending_load = {"player": {"x": 0.0, "y": -186.0, "health": 50.0}}
	var village2: Node = (load("res://scenes/world/village.tscn") as PackedScene).instantiate()
	add_child(village2)
	await get_tree().process_frame
	var tutorial2 := village2.get_node("Tutorial") as TutorialCarousel
	if tutorial2 == null or tutorial2.visible or get_tree().paused:
		_fail("tutorial não deveria abrir no caminho de load")
		return
	village2.queue_free()

	print("SMOKE OK: vila funcional, spawn seguro, save/load OK, respawn OK.")
	get_tree().quit(0)


func _fail(reason: String) -> void:
	printerr("SMOKE FALHOU: %s" % reason)
	get_tree().quit(1)
