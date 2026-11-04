extends SceneTree

## Smoke test de integração do protótipo (TEST_PLAN.md 3.3/2.1).
## Execução: godot --headless --path . --script res://tests/smoke_combat.gd
## Valida, em execução real da cena: carregamento da arena, IA do inimigo
## (detectar → perseguir → telegraph → ataque), resolução de combate via
## CombatResolver e aplicação de dano em Neko; e posição válida do jogador.

const FRAMES_TO_RUN: int = 600


func _initialize() -> void:
	_run_smoke()


func _run_smoke() -> void:
	print("=== Adventure Kitty — Smoke test de combate ===")
	var scene: PackedScene = load("res://scenes/main/prototype_arena.tscn")
	if scene == null:
		printerr("SMOKE FALHOU: arena não carregou.")
		quit(1)
		return

	var arena: Node = scene.instantiate()
	root.add_child(arena)
	# A árvore ainda está sendo inicializada durante _initialize: aguardar um
	# frame garante que _ready/groupos foram processados antes das verificações.
	await process_frame

	var player := arena.get_node("Player") as Player
	if player == null:
		printerr("SMOKE FALHOU: Player ausente na arena.")
		quit(1)
		return

	var enemies := get_nodes_in_group("enemies")
	print("Inimigos na arena: %d" % enemies.size())
	if enemies.size() == 0:
		printerr("SMOKE FALHOU: nenhum inimigo na arena.")
		quit(1)
		return

	var initial_hp := player.health.current_health
	for i in range(FRAMES_TO_RUN):
		await physics_frame
	var final_hp := player.health.current_health

	print("HP de Neko: inicial %.0f → após ~%d frames de IA ativa: %.0f" % [initial_hp, FRAMES_TO_RUN, final_hp])

	if final_hp >= initial_hp:
		printerr("SMOKE FALHOU: nenhum ataque inimigo aplicou dano a Neko.")
		quit(1)
		return

	var pos := player.global_position
	if absf(pos.x) > 480.0 or absf(pos.y) > 270.0:
		printerr("SMOKE FALHOU: posição de Neko fora dos limites da arena: %s" % pos)
		quit(1)
		return

	print("SMOKE OK: cadeia de combate IA→telegraph→hitbox→resolver→dano funcionou; posição válida.")
	quit(0)
