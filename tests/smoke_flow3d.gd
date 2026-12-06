extends Node

## Smoke test do fluxo completo do protótipo 3D (TEST_PLAN.md — camada de
## automação). Valida headless: menu principal, sistema de saves v2
## (3 slots, metadados, exclusão), cena da casa com diálogo, morte de
## inimigo com desativação de colisão, inventário e valores do O5.

const MAX_FRAMES: int = 600


func _ready() -> void:
	_run()


func _check(failures: Array[String], test_name: String, condition: bool) -> void:
	if not condition:
		failures.append("smoke_flow3d: %s" % test_name)


func _run() -> void:
	print("=== Adventure Kitty — Smoke test de fluxo (menu/saves/casa/inimigos) ===")
	var failures: Array[String] = []
	# L0/AK-036: a suíte usa diretório próprio; o save real fica intacto.
	SaveManager.save_dir = "user://test_saves"

	# 1. Menu principal carrega com os botões esperados.
	var menu_scene: PackedScene = load("res://scenes/ui3d/main_menu.tscn")
	_check(failures, "menu principal não carregou", menu_scene != null)
	var menu: Node = menu_scene.instantiate()
	add_child(menu)
	await get_tree().process_frame
	var buttons := menu.find_children("*", "Button", true, false)
	_check(failures, "menu sem 5 botões (tem %d)" % buttons.size(), buttons.size() == 5)
	var labels := PackedStringArray()
	for button in buttons:
		labels.append((button as Button).text)
	_check(failures, "menu sem botão Novo Jogo", labels.has("Novo Jogo"))
	_check(failures, "menu sem botão Continuar", labels.has("Continuar"))
	_check(failures, "menu sem botão Configurações", labels.has("Configurações"))
	menu.free()

	# 2. SaveManager v2: roundtrip com metadados e exclusão.
	# As suítes compartilham user://test_saves: limpar os três slots evita
	# que leftovers (saved_at com resolução de 1 s) venciam o empate em
	# most_recent_slot.
	for slot in SaveManager.SLOT_COUNT:
		SaveManager.delete_slot(slot)
	SaveManager.current_slot = 2
	SaveManager.start_session(30.0)
	var sample := {
		"meta": {
			"character": "Neko",
			"location": "Domínio de Kirigakure — arena de teste",
			"progress": "3 inimigos derrotados",
			"playtime_seconds": SaveManager.get_total_playtime(),
		},
		"player": {
			"pos": [1.0, 0.5, 2.0],
			"health": 8.0,
			"max_health": 10.0,
			"xp": 1500.0,
		},
	}
	_check(failures, "save_slot falhou", SaveManager.save_slot(2, sample))
	var loaded := SaveManager.load_slot(2)
	_check(failures, "load_slot retornou vazio", not loaded.is_empty())
	_check(failures, "localização não persistiu",
			str(loaded.get("meta", {}).get("location", "")) == "Domínio de Kirigakure — arena de teste")
	_check(failures, "XP não persistiu", float(loaded.get("player", {}).get("xp", 0.0)) == 1500.0)
	var info := SaveManager.slot_info(2)
	_check(failures, "slot_info sem personagem", str(info.get("character", "")) == "Neko")
	_check(failures, "slot_info sem tempo de jogo", str(info.get("playtime", "")) != "")
	_check(failures, "has_any_save deveria ser true", SaveManager.has_any_save())
	_check(failures, "most_recent_slot deveria achar o slot 2", SaveManager.most_recent_slot() == 2)
	SaveManager.delete_slot(2)
	_check(failures, "slot deveria estar vazio após exclusão",
			not SaveManager.slot_info(2).get("exists", false))

	# 3. Cena da casa carrega com diálogo de 10 linhas.
	var house_scene: PackedScene = load("res://scenes/world/house.tscn")
	_check(failures, "cena da casa não carregou", house_scene != null)
	var house: Node = house_scene.instantiate()
	add_child(house)
	await get_tree().process_frame
	var dialogue := house.get_node_or_null("DialogueBox") as DialogueBox
	_check(failures, "DialogueBox ausente na casa", dialogue != null)
	var sequence: DialogueSequence = load("res://data/dialogue/house_intro.tres")
	_check(failures, "diálogo da casa sem 10 linhas", sequence != null and sequence.lines.size() == 10)
	_check(failures, "primeira fala não é de Sabu", sequence != null and sequence.lines[0].speaker == "Sabu")
	var waited := 0
	while waited < 240 and dialogue != null and not dialogue.visible:
		await get_tree().process_frame
		waited += 1
	_check(failures, "caixa de diálogo deveria abrir após o fade inicial",
			dialogue != null and dialogue.visible)
	house.free()
	await get_tree().process_frame

	# 4. Morte de inimigo: sem colisão e remoção controlada do corpo.
	var enemy_scene: PackedScene = load("res://scenes/prototype3d/enemy_3d.tscn")
	var enemy: Enemy3D = enemy_scene.instantiate()
	add_child(enemy)
	await get_tree().physics_frame
	await get_tree().physics_frame
	enemy.health.take_damage(enemy.health.max_health)
	await get_tree().physics_frame
	_check(failures, "inimigo não entrou em DEAD", enemy.state == Enemy3D.State.DEAD)
	_check(failures, "corpo morto ainda tem colisão física", enemy.collision_layer == 0)
	_check(failures, "hurtbox de corpo morto ainda detectável", enemy.get_node("Hurtbox").monitorable == false)
	enemy.free()
	await get_tree().process_frame

	# 5. Inventário: adicionar, acumular, remover.
	var inventory := Inventory.new()
	add_child(inventory)
	inventory.add_item("item_test", "Item de Teste", "Descrição.", 2)
	inventory.add_item("item_test", "Item de Teste", "Descrição.", 1)
	_check(failures, "acúmulo de item falhou", inventory.get_item_count("item_test") == 3)
	_check(failures, "total de itens inválido", inventory.total_items() == 1)
	_check(failures, "remoção maior que estoque deveria falhar", not inventory.remove_item("item_test", 5))
	_check(failures, "remoção parcial falhou", inventory.remove_item("item_test", 3))
	_check(failures, "item deveria ser apagado ao zerar", inventory.total_items() == 0)
	inventory.free()

	# 6. Valores do O5 no jogador.
	var player_scene: PackedScene = load("res://scenes/prototype3d/player_3d.tscn")
	var player: Player3D = player_scene.instantiate()
	add_child(player)
	await get_tree().physics_frame
	_check(failures, "vida inicial deveria ser 10 meios-corações (5 corações)",
			player.health.max_health == 10.0 and player.health.current_health == 10.0)
	_check(failures, "postura inicial deveria ser 60", player.posture.max_posture == 60.0)
	player.grant_heart()
	_check(failures, "coração extra deveria somar +2 meios e curar",
			player.health.max_health == 12.0 and player.health.current_health == 12.0)
	player.add_xp(500.0)
	_check(failures, "XP acumulado falhou", player.xp_total == 500.0)
	# G22/G65 (06/12/2026): tabela PROVISÓRIA ligada — 500 XP sobe para o
	# nível 3 (100 + 250 consumidos; faltam 450 para o nível 4) e concede
	# 1 ponto de habilidade por nível.
	_check(failures, "500 XP deveria levar ao nível 3 (tabela PROVISÓRIA)",
			player.level == 3)
	_check(failures, "nível 3 deveria conceder 2 pontos de habilidade",
			player.skill_points == 2)

	# 7. Persistência do jogador (L4/AK-031): ponto único com sinais (AK-032).
	player.add_crunchies(1000.0)
	player.inventory.add_item("item_test", "Item de Teste", "Descrição.", 2)
	player.load_save_data({
		"health": 4.0, "max_health": 12.0, "xp": 750.0, "crunchies": 500.0,
		"inventory": {"outro": {"count": 1}}, "pos": [1.0, 0.5, 2.0],
	})
	_check(failures, "carga aplicou Crunchies via sinal", player.crunchies_total == 500.0)
	# G65: saves sem `level` são promovidos ao derivado do XP acumulado
	# (750 XP → nível 3 [100+250]; +2 pontos; sem rebaixar nível em saves
	# com nível maior já persistido).
	_check(failures, "carga promoveu o nível derivado do XP (G65)",
			player.level == 3 and player.skill_points == 2)
	_check(failures, "carga aplicou inventário", player.inventory.get_item_count("outro") == 1
			and player.inventory.get_item_count("item_test") == 0)
	_check(failures, "carga aplicou vida restaurada", player.health.current_health == 4.0)
	var snapshot := player.to_save_data()
	_check(failures, "snapshot inclui Crunchies e inventário",
			float(snapshot.get("crunchies", 0.0)) == 500.0
			and not (snapshot.get("inventory", {}) as Dictionary).is_empty())
	# Validação na fronteira (AK-034): valores absurdos são contidos.
	player.load_save_data({"max_health": 1.0e9, "health": -5.0,
			"pos": [NAN, 0.5, 2.0], "crunchies": -100.0})
	_check(failures, "max_health limitado ao teto (AK-034)",
			player.health.max_health == CombatDefaults.PLAYER_MAX_HEALTH_MAX)
	_check(failures, "Crunchies negativo rejeitado", player.crunchies_total == 0.0)
	player.free()
	await get_tree().process_frame

	if failures.is_empty():
		print("SMOKE OK: menu, saves v2, casa, morte de inimigo, inventário e O5 validados.")
		get_tree().quit(0)
	else:
		printerr("%d FALHA(S):" % failures.size())
		for failure in failures:
			printerr("  FALHOU: %s" % failure)
		get_tree().quit(1)
