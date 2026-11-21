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
	var slot_button := _find_slot_button(slots_ui, 0)
	_check(failures, "slot 1 não encontrado na tela de slots (G45)", slot_button != null)
	SaveManager.start_session(0.0)
	SaveManager.pending_load = {}
	if slot_button != null:
		slot_button.pressed.emit()
		await tree.process_frame
	# G45: seleção por destaque — a jornada inicia no botão primário.
	var start_button := _find_button(slots_ui, "Iniciar Jornada")
	_check(failures, "botão 'Iniciar Jornada' não encontrado (G45)", start_button != null)
	if start_button != null:
		start_button.pressed.emit()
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

	# 7. Fim do diálogo: o controle começa DENTRO da casa (criador,
	# 15/11/2026) — Neko sem espada; a saída pela porta leva a Kirigakure.
	var house_player := house.get_node_or_null("Player") as Player3D
	_check(failures, "controle não começou dentro da casa (jogador ausente)",
			house_player != null)
	_check(failures, "Neko deveria estar sem espada dentro da casa",
			house_player != null and house_player.has_sword == false)
	_check(failures, "figuras do diálogo deveriam ter sido liberadas",
			house.get_node_or_null("Neko") == null)
	if failures.is_empty():
		print("OK: controle dentro da casa (sem espada)")
	# Sair pela porta: teleporta o jogador para o vão e aguarda a troca.
	if house_player != null:
		house_player.global_position = Vector3(-3.5, 0.5, -3.4)
	var arena_frames := 0
	var arena := tree.current_scene
	while arena_frames < 300 and (arena == null or arena.scene_file_path != "res://scenes/prototype3d/arena_3d.tscn"):
		await tree.process_frame
		arena_frames += 1
		arena = tree.current_scene
	_check(failures, "Kirigakure não assumiu a cena após sair pela porta",
			arena != null and arena.scene_file_path == "res://scenes/prototype3d/arena_3d.tscn")
	if failures.is_empty():
		_check(failures, "áudio de início consumido ao entrar no mundo",
			SaveManager.pending_start_audio == false
			and arena.get_node_or_null("EventSfx") != null)
		print("OK: Kirigakure assumiu a cena (saída pela porta)")
	var arena_player := arena.get_node_or_null("Player") as Player3D
	_check(failures, "jogador ausente na arena", arena_player != null)
	if failures.is_empty():
		# Fase de abertura: spawn na saída da casa, sem monstros, sem espada.
		_check(failures, "spawn da fase de abertura não é a saída da casa",
				arena_player.global_position.distance_to(Vector3(0.0, 0.5, 30.0)) < 3.0)
		_check(failures, "fase de abertura deveria estar sem monstros",
				get_tree().get_nodes_in_group("enemies").is_empty())
		_check(failures, "espada deveria estar bloqueada antes do baú",
				arena_player.has_sword == false)
		print("OK: fase de abertura (spawn na casa, sem monstros, sem espada)")

	# 7b. Baú da espada na mata: interação concede a Espada Comum, mostra o
	# banner e abre o tutorial carrossel (G11) com a frase oficial.
	var chest := arena.get_node_or_null("Chest") as Node3D
	_check(failures, "baú ausente na mata", chest != null)
	if chest != null and arena_player != null:
		_check(failures, "baú deveria estar na mata (fase de abertura)",
				chest.global_position.distance_to(Vector3(55.0, 0.02, -35.0)) < 1.0)
		arena_player.global_position = chest.global_position + Vector3(0.0, 0.4, 1.4)
		# Aguarda o InteractArea registrar a chegada (física + overlap).
		for wait_frame in 12:
			await tree.process_frame
		var press := InputEventAction.new()
		press.action = "interact"
		press.pressed = true
		Input.parse_input_event(press)
		await tree.process_frame
		await tree.process_frame
		_check(failures, "baú não abriu com interação", chest.get("_opened") == true)
		_check(failures, "Espada Comum não entrou no inventário",
				arena_player.inventory.get_item_count("weapon_common_sword") == 1)
		_check(failures, "espada não foi equipada após o baú",
				arena_player.has_sword == true)
		var tutorial: TutorialCarousel = null
		# Espera por TEMPO (3 s > banner 0,4+1,6+0,4 s) — headless não casa
		# contagem de frames com o relógio dos tweens.
		var timer := tree.create_timer(3.0)
		while tutorial == null and timer.time_left > 0.0:
			await tree.process_frame
			tutorial = tree.current_scene.get_node_or_null("TutorialCarousel") as TutorialCarousel
		_check(failures, "tutorial carrossel não abriu após o banner", tutorial != null)
		if tutorial != null:
			_check(failures, "tutorial deveria pausar o jogo", get_tree().paused == true)
			_check(failures, "primeira página não é a frase oficial do criador",
					tutorial.get("_text").text.begins_with("Muito bem! vejo que conseguiu sua primeira espada"))
			while get_tree().paused:
				var skip := InputEventAction.new()
				skip.action = "ui_accept"
				skip.pressed = true
				Input.parse_input_event(skip)
				await tree.process_frame
			_check(failures, "tutorial não encerrou ao avançar todas as páginas",
					tutorial.visible == false and get_tree().paused == false)
			print("OK: baú da espada, banner e tutorial carrossel")

	# 7b. Dica do banco (G36): 1,5 s após o carrossel surge a dica (não
	# obrigatória) e o banco de descanso perto do baú; sentar abre o
	# RestMenu e a PRIMEIRA interação desbloqueia o minimapa.
	var rest_hint: RestHint = null
	var hint_timer := tree.create_timer(3.0)
	while rest_hint == null and hint_timer.time_left > 0.0:
		await tree.process_frame
		rest_hint = tree.current_scene.get_node_or_null("RestHint") as RestHint
	_check(failures, "dica do banco não apareceu após o tutorial", rest_hint != null)
	if rest_hint != null:
		_check(failures, "dica deveria estar visível", rest_hint.visible)
		var close_hint := InputEventAction.new()
		close_hint.action = "interact"
		close_hint.pressed = true
		Input.parse_input_event(close_hint)
		await tree.process_frame
		await tree.process_frame
		_check(failures, "dica não fechou com E", rest_hint.visible == false)
		var bench := tree.current_scene.get_node_or_null("BenchRest") as Node3D
		_check(failures, "banco de descanso não surgiu perto do baú",
				bench != null and bench.global_position.distance_to(Vector3(57.0, 0.02, -33.0)) < 1.0)
		if bench != null and arena_player != null:
			arena_player.global_position = bench.global_position + Vector3(0.0, 0.4, 1.6)
			for bench_wait in 12:
				await tree.process_frame
			var sit_press := InputEventAction.new()
			sit_press.action = "interact"
			sit_press.pressed = true
			Input.parse_input_event(sit_press)
			await tree.process_frame
			await tree.process_frame
			_check(failures, "Neko não sentou no banco", arena_player.sitting)
			var rest_menu := tree.current_scene.get_node_or_null("RestMenu") as RestMenu
			_check(failures, "menu de descanso não abriu ao sentar",
					rest_menu != null and rest_menu.visible)
			var map_overlay := tree.current_scene.get_node_or_null("HUD/MinimapDisplay/MapOverlay")
			_check(failures, "minimapa não desbloqueou na primeira interação", map_overlay != null)
			if rest_menu != null and rest_menu.visible:
				var tree_button := _find_button(rest_menu, "Árvore de habilidades")
				_check(failures, "opção Árvore de habilidades ausente", tree_button != null)
				if tree_button != null:
					tree_button.pressed.emit()
					await tree.process_frame
					var tree_view := rest_menu.get_node_or_null("SkillTreeView") as SkillTreeView
					_check(failures, "visualizador da árvore não abriu",
							tree_view != null and tree_view.visible)
					var tree_view_after: SkillTreeView = null
					if tree_view != null and tree_view.visible:
						var tree_back := _find_button(tree_view, "Voltar (ESC)")
						if tree_back != null:
							tree_back.pressed.emit()
						await tree.process_frame
						tree_view_after = rest_menu.get_node_or_null("SkillTreeView") as SkillTreeView
					_check(failures, "visualizador não voltou ao menu de descanso",
							rest_menu.visible and tree_view_after != null
							and not tree_view_after.visible)
				# Viajar (G36 — ref. Sekiro): região à esquerda, pontos à
				# direita; o ponto atual aparece BLOQUEADO.
				var travel_button := _find_button(rest_menu, "Viajar")
				_check(failures, "opção Viajar ausente", travel_button != null)
				if travel_button != null:
					travel_button.pressed.emit()
					await tree.process_frame
					var travel_panel := rest_menu.get_node_or_null("TravelPanel")
					_check(failures, "painel de viagem não abriu", travel_panel != null and travel_panel.visible)
					var current_point := _find_button(rest_menu, "Floresta de Kirigakure (atual)")
					_check(failures, "ponto atual não apareceu bloqueado na lista",
							current_point != null and current_point.disabled)
					var esc := InputEventAction.new()
					esc.action = "ui_cancel"
					esc.pressed = true
					Input.parse_input_event(esc)
					await tree.process_frame
					_check(failures, "ESC não voltou do painel de viagem ao banco",
							rest_menu.visible and get_tree().paused)
				var exit_button := _find_button(rest_menu, "Sair")
				_check(failures, "opção Sair ausente", exit_button != null)
				if exit_button != null:
					exit_button.pressed.emit()
					await tree.process_frame
					await tree.process_frame
				_check(failures, "menu não fechou com Sair",
						rest_menu.visible == false and get_tree().paused == false)
				_check(failures, "Neko deveria estar de pé após Sair", arena_player.sitting == false)
				if failures.is_empty():
					print("OK: banco de descanso (dica, sentar, menu, árvore, minimapa, sair)")

	# 7c. Correr (G37): segurar Shift >= 0,25 s ativa o estado de corrida.
	if arena_player != null:
		arena_player.cancel_seat_tween()
		arena_player.global_position = Vector3(0.0, 0.6, 10.0)
		var run_started := false
		var run_stopped := false
		var run_hold := 0.0
		Input.action_press("move_up")
		Input.action_press("dodge")
		while run_hold < 1.0 and not run_started:
			await tree.process_frame
			run_hold += get_process_delta_time()
			run_started = arena_player.running
		_check(failures, "corrida não ativou com Shift segurado (G37)", run_started)
		Input.action_release("dodge")
		Input.action_release("move_up")
		var run_release := 0
		while run_release < 60 and arena_player.running:
			await tree.process_frame
			run_release += 1
		run_stopped = not arena_player.running
		_check(failures, "corrida não desativou ao soltar Shift (G37)", run_stopped)
		if failures.is_empty():
			print("OK: correr (G37) ativa com Shift segurado e para ao soltar")

	# 7d. Santuário (G38): entrada fecha, 3 inimigos, chave, porta 2,
	# miniboss, chave especial, porta do boss.
	var sanctuary_node := arena.get_node_or_null("Sanctuary") as Sanctuary
	_check(failures, "santuário ausente na arena", sanctuary_node != null)
	if sanctuary_node != null and arena_player != null:
		# Cura cheia: os inimigos do santuário podem matar o jogador ferido
		# dos testes anteriores (a morte reseta o santuário — G38).
		arena_player.health.heal(999.0)
		arena_player.cancel_seat_tween()
		arena_player.global_position = Vector3(0.0, 0.8, -87.5)
		var phase_wait := 0
		while phase_wait < 60 and sanctuary_node.state != Sanctuary.State.PHASE1:
			await tree.process_frame
			phase_wait += 1
		_check(failures, "santuário não fechou a entrada (fase 1)",
				sanctuary_node.state == Sanctuary.State.PHASE1)
		_check(failures, "santuário deveria ter 3 inimigos", _alive_in(sanctuary_node) == 3)
		var guards_killed := 0
		var kill_guard := 0
		while guards_killed < 3 and kill_guard < 30:
			for enemy_node in _spawned_enemies(sanctuary_node):
				(enemy_node as Enemy3D).health.take_damage(999.0)
				guards_killed += 1
			kill_guard += 1
			await tree.process_frame
		var chest_wait := 0
		var key_chest: Chest = null
		while chest_wait < 60 and key_chest == null:
			await tree.process_frame
			for spawned_node in sanctuary_node._spawned:
				if spawned_node is Chest:
					key_chest = spawned_node
			chest_wait += 1
		_check(failures, "baú da chave não surgiu (fase 1 limpa)", key_chest != null)
		if key_chest != null:
			arena_player.cancel_seat_tween()
			arena_player.global_position = key_chest.global_position + Vector3(0.0, 0.4, 1.4)
			var key_wait := 0
			while key_wait < 12:
				await tree.process_frame
				key_wait += 1
			var key_press := InputEventAction.new()
			key_press.action = "interact"
			key_press.pressed = true
			Input.parse_input_event(key_press)
			await tree.process_frame
			await tree.process_frame
			_check(failures, "chave não entrou no inventário",
					arena_player.inventory.get_item_count("key_kirigakure") == 1)
		var door2_wait := 0
		while door2_wait < 30 and sanctuary_node.state != Sanctuary.State.PHASE2:
			arena_player.cancel_seat_tween()
			arena_player.global_position = Vector3(0.0, 0.8, -96.0)
			var door_press := InputEventAction.new()
			door_press.action = "interact"
			door_press.pressed = true
			Input.parse_input_event(door_press)
			await tree.process_frame
			door2_wait += 1
		_check(failures, "porta 2 não abriu com a chave (fase 2)",
				sanctuary_node.state == Sanctuary.State.PHASE2)
		# PD-35 (21/11/2026): a chave é CONSUMIDA ao abrir a porta.
		_check(failures, "chave não foi consumida na porta 2",
				arena_player.inventory.get_item_count("key_kirigakure") == 0)
		arena_player.health.heal(999.0)
		_check(failures, "miniboss não surgiu na sala 2",
				_alive_in(sanctuary_node) == 1)
		var miniboss_killed := false
		var miniboss_guard := 0
		while not miniboss_killed and miniboss_guard < 30:
			for enemy_node in _spawned_enemies(sanctuary_node):
				(enemy_node as Enemy3D).health.take_damage(999.0)
				miniboss_killed = true
			miniboss_guard += 1
			await tree.process_frame
		var chest2_wait := 0
		var special_chest: Chest = null
		while chest2_wait < 60 and special_chest == null:
			await tree.process_frame
			for spawned_node in sanctuary_node._spawned:
				if spawned_node is Chest:
					special_chest = spawned_node
			chest2_wait += 1
		_check(failures, "baú da chave especial não surgiu", special_chest != null)
		if special_chest != null:
			arena_player.cancel_seat_tween()
			arena_player.global_position = special_chest.global_position + Vector3(0.0, 0.4, 1.4)
			var special_wait := 0
			while special_wait < 12:
				await tree.process_frame
				special_wait += 1
			var special_press := InputEventAction.new()
			special_press.action = "interact"
			special_press.pressed = true
			Input.parse_input_event(special_press)
			await tree.process_frame
			await tree.process_frame
			_check(failures, "chave especial não entrou no inventário",
					arena_player.inventory.get_item_count("key_kirigakure_special") == 1)
		var boss_wait := 0
		while boss_wait < 120 and sanctuary_node.state != Sanctuary.State.DONE:
			var boss_press := InputEventAction.new()
			boss_press.action = "interact"
			boss_press.pressed = true
			Input.parse_input_event(boss_press)
			await tree.process_frame
			boss_wait += 1
		_check(failures, "porta do boss não abriu com a chave especial (G38)",
				sanctuary_node.state == Sanctuary.State.DONE)
		if failures.is_empty():
			print("OK: santuário completo (2 fases, chaves, porta do boss)")

	# 7e. Configurações abre e FECHA liberando o overlay (regressão do
	# bug do overlay morto sobre o menu — 18/11/2026).
	var settings_button2 := _find_button(tree.current_scene, "Configurações")
	if settings_button2 != null:
		settings_button2.pressed.emit()
		await tree.process_frame
		var overlays := tree.current_scene.find_children("settings_menu", "Control", true, false)
		var overlay: Control = overlays[0] if overlays.size() > 0 else null
		_check(failures, "overlay de configurações não abriu", overlay != null)
		if overlay != null:
			overlay.closed.emit()
			await tree.process_frame
			await tree.process_frame
			_check(failures, "overlay de configurações não foi liberado ao fechar",
					not is_instance_valid(overlay))

	# 8. Reiniciar para o menu: fluxo continua funcionando.
	get_tree().paused = false
	tree.change_scene_to_file("res://scenes/ui3d/main_menu.tscn")
	await tree.process_frame
	await tree.process_frame
	_check(failures, "menu não reapareceu após reiniciar",
			tree.current_scene != null and tree.current_scene.scene_file_path == "res://scenes/ui3d/main_menu.tscn")
	if failures.is_empty():
		print("OK: reinício volta ao menu")

	# 8b. Correção do criador (15/11/2026): "Selecionar Jogo" → "Voltar"
	# deve FECHAR o overlay de slots e devolver o menu visível.
	var select_button := _find_button(tree.current_scene, "Selecionar Jogo")
	_check(failures, "botão Selecionar Jogo não encontrado", select_button != null)
	if select_button != null:
		select_button.pressed.emit()
		await tree.process_frame
		var slots := _find_save_slots(tree.current_scene)
		_check(failures, "tela de slots não abriu com Selecionar Jogo", slots != null)
		if slots != null:
			var back := _find_button(slots, "‹ Voltar")
			_check(failures, "botão Voltar não encontrado na tela de slots (G45)", back != null)
			if back != null:
				back.pressed.emit()
				await tree.process_frame
				await tree.process_frame
			_check(failures, "overlay de slots permaneceu após Voltar (bug visual)",
					_find_save_slots(tree.current_scene) == null)
			var new_game_after := _find_button(tree.current_scene, "Novo Jogo")
			_check(failures, "menu não voltou a ficar visível após Voltar",
					new_game_after != null and new_game_after.is_visible_in_tree())
			if failures.is_empty():
				print("OK: Selecionar Jogo → Voltar fecha os slots e devolve o menu")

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
			"xp": 1000.0, "crunchies": 1000.0},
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
				# Descansar no banco (G25/G36): cura até a vida máxima e
				# salva o slot atual. O banco é mobília fixa fora da
				# abertura.
				var loaded_bench := loaded_arena.get_node_or_null("BenchRest") as Node3D
				_check(failures, "banco de descanso ausente ao continuar", loaded_bench != null)
				if loaded_bench != null:
					loaded_player.health.apply_state(4.0, 12.0)
					loaded_player.global_position = loaded_bench.global_position + Vector3(0.0, 0.4, 1.6)
					for rest_wait in 12:
						await tree.process_frame
					var rest_press := InputEventAction.new()
					rest_press.action = "interact"
					rest_press.pressed = true
					Input.parse_input_event(rest_press)
					await tree.process_frame
					await tree.process_frame
					_check(failures, "Neko não sentou no banco ao continuar", loaded_player.sitting)
					var rest_button := _find_button(loaded_arena.get_node_or_null("RestMenu"), "Descansar")
					_check(failures, "opção Descansar ausente no menu", rest_button != null)
					if rest_button != null:
						rest_button.pressed.emit()
						await tree.process_frame
						await tree.process_frame
					_check(failures, "Descansar não restaurou a vida (G25)",
							loaded_player.health.current_health == 12.0)
					_check(failures, "auto-save do descanso não gravou o slot (G25)",
							not SaveManager.load_slot(1).is_empty())
					var reloaded: Dictionary = SaveManager.load_slot(1)
					_check(failures, "posse da espada não foi persistida (v3)",
							bool(reloaded.get("player", {}).get("has_sword", false)) == true)
					var reloaded_world: Dictionary = reloaded.get("world", {})
					_check(failures, "desbloqueio do mapa não foi persistido (v3)",
							bool(reloaded_world.get("map_unlocked", false)) == true)
					_check(failures, "ponto de descanso não foi persistido (v3)",
							"kirigakure_forest" in reloaded_world.get("rest_points", []))
					_check(failures, "Neko deveria estar de pé após descansar", loaded_player.sitting == false)
					if failures.is_empty():
						print("OK: Descansar restaurou a vida e salvou o slot")

	if failures.is_empty():
		print("ACEITAÇÃO OK: fluxo de Novo Jogo completo sem quebras.")
		get_tree().quit(0)
	else:
		printerr("%d FALHA(S):" % failures.size())
		for failure in failures:
			printerr("  FALHOU: %s" % failure)
		get_tree().quit(1)


func _alive_in(sanctuary_node: Sanctuary) -> int:
	var alive := 0
	for spawned_node in sanctuary_node._spawned:
		if spawned_node is Enemy3D and is_instance_valid(spawned_node) 				and not (spawned_node as Enemy3D).health.is_dead:
			alive += 1
	return alive


func _spawned_enemies(sanctuary_node: Sanctuary) -> Array:
	var found: Array = []
	for spawned_node in sanctuary_node._spawned:
		if spawned_node is Enemy3D and is_instance_valid(spawned_node) 				and not (spawned_node as Enemy3D).health.is_dead:
			found.append(spawned_node)
	return found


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


## G45: os slots são Buttons SEM texto (info em Labels) — achar pelo meta.
func _find_slot_button(root: Node, slot: int) -> Button:
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is Button and (node as Button).has_meta("slot_index") \
				and int((node as Button).get_meta("slot_index")) == slot:
			return node
		for child in node.get_children():
			stack.append(child)
	return null


