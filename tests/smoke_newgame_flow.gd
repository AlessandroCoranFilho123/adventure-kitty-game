extends Node

## Teste de aceitação do fluxo de Novo Jogo (adendo crítico).
## Percorre o fluxo REAL com change_scene: menu → botão Novo Jogo →
## slot → cutscene (acelerada) → casa → diálogo (avançado) → arena.
## Qualquer SCRIPT ERROR no caminho aparece no stderr; as asserções
## validam cada etapa da tabela de aceitação.

const MAX_FRAMES: int = 3600


func _ready() -> void:
	_run()


func _check(failures: Array[String], test_name: String, condition: bool) -> void:
	if not condition:
		failures.append(test_name)


func _run() -> void:
	# Aguarda o término do setup da árvore antes de manipular a raiz.
	await get_tree().process_frame
	print("=== Adventure Kitty — Aceitação do fluxo de Novo Jogo ===")
	# L0/AK-036: a suíte usa diretório próprio (user://test_saves); o save
	# real fica intacto. Limpar para o fluxo ser determinístico (slot
	# ocupado dispararia a confirmação de sobrescrita e bloquearia o fluxo
	# automatizado).
	SaveManager.save_dir = "user://test_saves"
	for slot in SaveManager.SLOT_COUNT:
		SaveManager.delete_slot(slot)
	var failures: Array[String] = []

	# 1. Menu inicial.
	var menu_scene: PackedScene = load("res://scenes/ui3d/main_menu.tscn")
	var menu: Node = menu_scene.instantiate()
	var tree := get_tree()
	tree.root.add_child(menu)
	await tree.process_frame
	tree.current_scene = menu
	_check(failures, "menu inicial não aparece", tree.current_scene == menu)
	print("OK: menu inicial carregado")

	# 2. Acionar o botão Novo Jogo (fluxo real).
	var new_game_button := _find_button(menu, "Novo Jogo")
	_check(failures, "botão Novo Jogo não encontrado", new_game_button != null)
	new_game_button.pressed.emit()
	await tree.process_frame
	await tree.process_frame

	# 3. Tela de slots aparece como overlay do menu; acionar o slot 1
	# (vazio → inicia direto).
	var slots_ui := _find_save_slots(tree.root)
	_check(failures, "tela de slots não apareceu após Novo Jogo", slots_ui != null)
	if failures.is_empty():
		print("OK: tela de slots aberta")
	var slot_button := _find_button(slots_ui, "Iniciar novo jogo neste slot")
	_check(failures, "botão 'Iniciar novo jogo neste slot' não encontrado", slot_button != null)
	SaveManager.start_session(0.0)
	SaveManager.pending_load = {}
	if slot_button != null:
		slot_button.pressed.emit()
	# Spec 10/11/2026 (3.1): entrar no jogo (novo save ou save aberto) arma
	# o áudio de início — consumido pelo primeiro mundo que carregar.
	_check(failures, "áudio de início armado ao escolher slot",
			SaveManager.pending_start_audio)
	await tree.process_frame
	await tree.process_frame
	await tree.process_frame

	# 4. Cutscene deve ser a cena atual — acelerar para o teste.
	var cutscene := tree.current_scene as OpeningCutscene3D
	_check(failures, "cutscene não assumiu a cena após escolher o slot", cutscene != null)
	if failures.is_empty():
		print("OK: cutscene assumiu a cena")
		cutscene.playback_speed = 40.0
	var frames := 0
	while frames < 2400 and tree.current_scene is OpeningCutscene3D:
		await tree.process_frame
		frames += 1
	_check(failures, "cutscene não finalizou dentro do limite de frames", frames < 2400)

	# 5. Casa deve ser a cena atual, com Sabu e Neko presentes fisicamente.
	await tree.process_frame
	var house := tree.current_scene
	_check(failures, "casa não assumiu a cena após a cutscene",
			house != null and house.scene_file_path == "res://scenes/world/house.tscn")
	if failures.is_empty():
		print("OK: casa assumiu a cena após a cutscene")
	var sabu := house.get_node_or_null("Sabu")
	var neko := house.get_node_or_null("Neko")
	_check(failures, "Sabu não existe na casa", sabu != null)
	_check(failures, "Neko não existe na casa", neko != null)
	if sabu != null:
		var robe := sabu.get_node_or_null("Robe") as MeshInstance3D
		_check(failures, "manto roxo de Sabu ausente", robe != null)
	# Personagens apoiados no chão.
	if sabu != null and neko != null:
		_check(failures, "Sabu não está apoiado no chão (y=%.2f)" % sabu.position.y,
				sabu.position.y < 0.1 and sabu.position.y > -0.2)
		_check(failures, "Neko não está apoiado no chão (y=%.2f)" % neko.position.y,
				neko.position.y < 0.1 and neko.position.y > -0.2)

	# 6. Diálogo começa e avança até o fim.
	var dialogue := house.get_node_or_null("DialogueBox") as DialogueBox
	_check(failures, "caixa de diálogo ausente", dialogue != null)
	var waited := 0
	while waited < 240 and dialogue != null and not dialogue.visible:
		await tree.process_frame
		waited += 1
	_check(failures, "diálogo não começou", dialogue != null and dialogue.visible)
	if dialogue != null and dialogue.visible:
		print("OK: diálogo começou")
		var guard := 0
		while dialogue.visible and guard < 40:
			dialogue._advance()
			await tree.process_frame
			guard += 1
		_check(failures, "diálogo não terminou após avançar tudo", not dialogue.visible)
		print("OK: diálogo avançou e finalizou")

	# 7. Após o diálogo, a arena assumi (fade de 1 s) e o controle retorna.
	var arena_frames := 0
	var arena := tree.current_scene
	while arena_frames < 240 and (arena == null or arena.scene_file_path != "res://scenes/prototype3d/arena_3d.tscn"):
		await tree.process_frame
		arena_frames += 1
		arena = tree.current_scene
	_check(failures, "arena não assumiu a cena após o diálogo",
			arena != null and arena.scene_file_path == "res://scenes/prototype3d/arena_3d.tscn")
	if failures.is_empty():
		_check(failures, "áudio de início consumido ao entrar no mundo",
				SaveManager.pending_start_audio == false
				and arena.get_node_or_null("EventSfx") != null)
		print("OK: arena assumiu a cena (controle ao jogador)")
	var arena_player := arena.get_node_or_null("Player") as Player3D
	_check(failures, "jogador ausente na arena", arena_player != null)

	# 8. Reiniciar para o menu: fluxo continua funcionando.
	get_tree().paused = false
	tree.change_scene_to_file("res://scenes/ui3d/main_menu.tscn")
	await tree.process_frame
	await tree.process_frame
	_check(failures, "menu não reapareceu após reiniciar",
			tree.current_scene != null and tree.current_scene.scene_file_path == "res://scenes/ui3d/main_menu.tscn")
	if failures.is_empty():
		print("OK: reinício volta ao menu")

	# 9. Independência: o fluxo de novo jogo não salva automaticamente no
	# slot 0 (G30 — auto-save apenas nos pontos de descanso), então o slot
	# permanece vazio até um Salvar e Sair.
	_check(failures, "slot 0 vazio sem auto-save no fluxo (G30)",
			SaveManager.load_slot(0).is_empty())
	print("OK: slots independentes")

	# 10. Continuar campanha: save no slot 1 com posição própria é carregado.
	SaveManager.current_slot = 1
	SaveManager.start_session(0.0)
	SaveManager.save_slot(1, {
		"meta": {"character": "Neko", "location": "Domínio de Kirigakure — arena de teste",
			"progress": "teste de continuação", "playtime_seconds": 42.0},
		"player": {"pos": [3.0, 0.4, -5.0], "health": 8.0, "max_health": 12.0,
			"xp": 1000.0, "kibble": 1000.0},
	})
	# Simula fechar e reabrir o jogo: o menu é reconstruído e agora enxerga
	# o save do slot 1 (Continuar habilitado).
	tree.change_scene_to_file("res://scenes/ui3d/main_menu.tscn")
	await tree.process_frame
	await tree.process_frame
	var continue_button := _find_button(tree.current_scene, "Continuar")
	_check(failures, "botão Continuar não encontrado no menu", continue_button != null)
	_check(failures, "Continuar deveria estar habilitado com save existente",
			continue_button != null and not continue_button.disabled)
	if continue_button != null:
		continue_button.pressed.emit()
		await tree.process_frame
		await tree.process_frame
		await tree.process_frame
		var loaded_arena := tree.current_scene
		_check(failures, "Continuar não carregou a arena",
				loaded_arena != null and loaded_arena.scene_file_path == "res://scenes/prototype3d/arena_3d.tscn")
		if loaded_arena != null and loaded_arena.scene_file_path == "res://scenes/prototype3d/arena_3d.tscn":
			await tree.process_frame
			var loaded_player := loaded_arena.get_node_or_null("Player") as Player3D
			_check(failures, "jogador ausente ao continuar", loaded_player != null)
			if loaded_player != null:
				_check(failures, "posição do save não foi restaurada",
						loaded_player.global_position.distance_to(Vector3(3.0, 0.4, -5.0)) < 0.5)
				_check(failures, "vida do save não foi restaurada",
						loaded_player.health.current_health == 8.0 and loaded_player.health.max_health == 12.0)
				_check(failures, "XP do save não foi restaurado", loaded_player.xp_total == 1000.0)
				_check(failures, "Crunchies do save não foi restaurado (AK-031)",
						loaded_player.crunchies_total == 1000.0)
				# AK-032: a HUD reconstrói os corações a partir do sinal —
				# 12 meios = 6 corações (1 sprite por coração).
				var hud := loaded_arena.get_node_or_null("HUD")
				var hearts := hud.get_node_or_null("Hearts") if hud != null else null
				_check(failures, "HUD não refletiu os corações do save (AK-032)",
						hearts != null and hearts.get_child_count() == 6)
				var crunchies_label := _find_crunchies_label(tree.root)
				_check(failures, "HUD não refletiu o Crunchies do save (AK-032)",
						crunchies_label != null and crunchies_label.text == "1000")
				print("OK: Continuar restaurou posição, corações, Crunchies e XP do slot 1")

	if failures.is_empty():
		print("ACEITAÇÃO OK: fluxo de Novo Jogo completo sem quebras.")
		get_tree().quit(0)
	else:
		printerr("%d FALHA(S):" % failures.size())
		for failure in failures:
			printerr("  FALHOU: %s" % failure)
		get_tree().quit(1)


func _find_crunchies_label(root: Node) -> Label:
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node.name == "CrunchiesAmount" and node is Label:
			return node
		for child in node.get_children():
			stack.append(child)
	return null


func _find_save_slots(root: Node) -> Node:
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is SaveSlotsUi:
			return node
		for child in node.get_children():
			stack.append(child)
	return null


func _find_button(root: Node, text: String) -> Button:
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is Button and (node as Button).text == text:
			return node
		for child in node.get_children():
			stack.append(child)
	return null


func _run_placeholder() -> void:
	pass
