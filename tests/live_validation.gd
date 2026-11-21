extends Node

## Validação ao vivo do Adventure Kitty: roda o jogo real (janela com
## renderização), injeta input de verdade (ações e eventos de mouse),
## verifica o estado do jogo em cada etapa da tabela de aceitação e
## salva screenshots em build/captures/live/ para inspeção visual.
## Execução: godot --path . res://tests/live_validation.tscn

const SHOT_DIR := "build/captures/live"
const MAX_WAIT: int = 900

var report: Array[String] = []
var failed: Array[String] = []
var shot_index: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute(SHOT_DIR)
	_run()


func _check(name: String, ok: bool, detail: String = "") -> void:
	var line := "%s %s%s" % ["✓" if ok else "✗", name, (" — " + detail if detail != "" else "")]
	report.append(line)
	if not ok:
		failed.append(name)
	print(line)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(name: String) -> void:
	shot_index += 1
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("%s/%02d_%s.png" % [SHOT_DIR, shot_index, name])
	print("[shot] %02d_%s" % [shot_index, name])


func _wait_until(pred: Callable, max_frames: int = MAX_WAIT) -> bool:
	var waited := 0
	while waited < max_frames:
		if pred.call():
			return true
		await get_tree().process_frame
		waited += 1
	return pred.call()


func _find_button(root: Node, text: String) -> Button:
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is Button and (node as Button).text == text and (node as Button).is_visible_in_tree():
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


func _find_by_instance(root: Node, sought: Variant) -> Node:
	# `sought` é a classe (script) — ex.: chamada com InventoryUi direto.
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if is_instance_valid(node) and is_instance_of(node, sought):
			return node
		for child in node.get_children():
			stack.append(child)
	return null


func _action_event(action: String) -> InputEventAction:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	return ev


func _find_chest(root: Node) -> Chest:
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is Chest:
			return node
		for child in node.get_children():
			stack.append(child)
	return null


func _crunchies_label_text() -> String:
	var stack: Array[Node] = [get_tree().root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node.name == "CrunchiesAmount" and node is Label:
			return (node as Label).text
		for child in node.get_children():
			stack.append(child)
	return "?"


func _nearest_enemy(player: Player3D) -> Enemy3D:
	var best: Enemy3D = null
	var best_d := INF
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy3D
		if enemy == null or not enemy.is_lockable():
			continue
		var d: float = enemy.global_position.distance_to(player.global_position)
		if d < best_d:
			best_d = d
			best = enemy
	return best


func _run() -> void:
	await get_tree().process_frame
	print("=== Adventure Kitty — Validação ao vivo (input real + screenshots) ===")

	# L0/AK-036: a suíte usa diretório próprio; o save real fica intacto.
	# Limpar para o fluxo ser determinístico.
	SaveManager.save_dir = "user://test_saves"
	for slot in SaveManager.SLOT_COUNT:
		SaveManager.delete_slot(slot)

	# 1. Menu principal.
	var menu: Node = (load("res://scenes/ui3d/main_menu.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(menu)
	await _frames(3)
	get_tree().current_scene = menu
	_check("menu inicial aparece", get_tree().current_scene == menu)
	_check("botão Continuar desabilitado sem save", _find_button(menu, "Continuar").disabled)
	await _shot("menu")

	# 1b. AK-204: Configurações abre como overlay e volta sem recarregar
	# a cena (a instância do menu sobrevive).
	(_find_button(menu, "Configurações") as Button).pressed.emit()
	await _frames(3)
	# G43: a aba padrão de Configurações é VÍDEO (OptionButton de resolução);
	# os sliders ficam nas abas Áudio/Controle.
	var option: Control = null
	for node in get_tree().root.find_children("*", "OptionButton", true, false):
		if node.is_visible_in_tree():
			option = node
	_check("Configurações abre como overlay (AK-204)", option != null)
	if option != null:
		(_find_button(menu, "← Voltar") as Button).pressed.emit()
		await _frames(3)
		var novo := _find_button(menu, "Novo Jogo")
		_check("Voltar retorna ao menu sem recarregar a cena (AK-204)",
				get_tree().current_scene == menu and novo != null
				and novo.is_visible_in_tree())

	# 2. Novo Jogo → slots (G45: selecionar o slot 1 e iniciar jornada).
	(_find_button(menu, "Novo Jogo") as Button).pressed.emit()
	await _frames(3)
	var slots := _find_by_instance(get_tree().root, SaveSlotsUi)
	_check("tela de slots abre", slots != null)
	await _shot("slots")
	var slot_button := _find_slot_button(slots, 0)
	var start_button := _find_button(slots, "Iniciar Jornada")
	_check("slot 1 e 'Iniciar Jornada' presentes (G45)",
			slot_button != null and start_button != null)
	SaveManager.current_slot = 0
	SaveManager.start_session(0.0)
	SaveManager.pending_load = {}
	if slot_button != null:
		slot_button.pressed.emit()
		await _frames(2)
	if start_button != null:
		start_button.pressed.emit()
	var is_cutscene := func() -> bool: return get_tree().current_scene is OpeningCutscene3D
	_check("cutscene assume após escolher slot", await _wait_until(is_cutscene, 300))
	await _frames(10)
	await _shot("cutscene")

	# 3. Pular a cutscene com ESC (input real de evento).
	var skip := InputEventAction.new()
	skip.action = "ui_cancel"
	skip.pressed = true
	Input.parse_input_event(skip)
	var is_house := func() -> bool:
		return get_tree().current_scene != null \
			and get_tree().current_scene.scene_file_path == "res://scenes/world/house.tscn"
	_check("casa assume após pular a cutscene", await _wait_until(is_house, 300))
	await _frames(100)
	await _shot("casa")
	var house := get_tree().current_scene
	_check("Sabu presente na casa", house.get_node_or_null("Sabu") != null)
	_check("Neko presente na casa", house.get_node_or_null("Neko") != null)

	# 4. Diálogo: avança com E (interact) — input real de evento.
	var dialogue := house.get_node_or_null("DialogueBox") as DialogueBox
	var dlg_open := func() -> bool: return dialogue != null and dialogue.visible
	_check("diálogo começa", await _wait_until(dlg_open, 300))
	await _shot("dialogo")
	var taps := 0
	while dialogue != null and dialogue.visible and taps < 80:
		var ev := InputEventAction.new()
		ev.action = "interact"
		ev.pressed = true
		Input.parse_input_event(ev)
		await _frames(25)
		var up := InputEventAction.new()
		up.action = "interact"
		up.pressed = false
		Input.parse_input_event(up)
		await _frames(10)
		taps += 1
	_check("diálogo avança com E até o fim", dialogue == null or not dialogue.visible,
			"%d toques" % taps)
	await _shot("dialogo_fim")

	# 4b. Controle dentro da casa (criador, 15/11/2026): o jogador assume
	# Neko; a saída pela porta leva a Kirigakure. Teleporta para o vão da
	# porta — o gatilho da casa faz a transição.
	var house_player := get_tree().current_scene.get_node_or_null("Player") as Player3D
	_check("controle começa dentro da casa", house_player != null)
	if house_player != null:
		house_player.global_position = Vector3(-3.5, 0.5, -3.4)

	# 5. Arena assume.
	var is_arena := func() -> bool:
		return get_tree().current_scene != null \
			and get_tree().current_scene.scene_file_path == "res://scenes/prototype3d/arena_3d.tscn"
	_check("arena assume após a casa", await _wait_until(is_arena, 300))
	await _frames(5)
	var arena := get_tree().current_scene
	var player := arena.get_node("Player") as Player3D
	_check("jogador ativo na arena", player != null)
	await _shot("arena_inicio")

	# 5b. RE-ANCORAGEM (Sessão C 2.7 — mundo G35/G38): a fase de abertura
	# exige baú da espada → banner → tutorial carrossel ANTES de qualquer
	# seção de combate/UI (os inimigos só retornam depois do tutorial e o
	# carrossel pausa o jogo). Cada âncora daqui em diante pressupõe o gate
	# concluído — posições justificadas: baú na mata (55, 0.02, −35).
	var gate_chest := arena.get_node_or_null("Chest") as Node3D
	if gate_chest != null:
		player.global_position = gate_chest.global_position \
				+ Vector3(0.0, 0.4, 1.4)
		for wait_frame in 12:
			await get_tree().physics_frame
		var gate_chest_press := InputEventAction.new()
		gate_chest_press.action = "interact"
		gate_chest_press.pressed = true
		Input.parse_input_event(gate_chest_press)
		await get_tree().physics_frame
		await get_tree().physics_frame
		var gate_tutorial_wait := get_tree().create_timer(3.0)
		var gate_tutorial: TutorialCarousel = null
		while gate_tutorial == null and gate_tutorial_wait.time_left > 0.0:
			await get_tree().physics_frame
			gate_tutorial = get_tree().current_scene.get_node_or_null(
					"TutorialCarousel") as TutorialCarousel
		if gate_tutorial != null:
			while get_tree().paused:
				var gate_skip := InputEventAction.new()
				gate_skip.action = "ui_accept"
				gate_skip.pressed = true
				Input.parse_input_event(gate_skip)
				await get_tree().physics_frame

	# 6. Movimento (WASD — input real via action press).
	# 2.7: terreno livre — o gate deixa Neko junto ao baú da mata.
	player.global_position = Vector3(0, 0.5, 30)
	await _frames(3)
	var start := player.global_position
	Input.action_press("move_up")
	for i in 25:
		await get_tree().physics_frame
	Input.action_release("move_up")
	var moved := player.global_position - start
	_check("movimento WASD desloca Neko", moved.length() > 1.0, "%.2f m" % moved.length())
	await _shot("movimento")

	# 7. Câmera com mouse (delta real sintetizado).
	var yaw_before := player.camera_rig.rotation.y
	var mouse_ev := InputEventMouseMotion.new()
	mouse_ev.relative = Vector2(120, 0)
	Input.parse_input_event(mouse_ev)
	await _frames(3)
	_check("mouse gira a câmera", absf(player.camera_rig.rotation.y - yaw_before) > 0.05)
	await _shot("camera")

	# 8. Ataque: aproxima do inimigo mais próximo e ataca com o botão do mouse.
	var target := _nearest_enemy(player)
	_check("inimigo próximo disponível", target != null)
	if target != null:
		player.global_position = target.global_position + Vector3(0, 0.4, 2.0)
		var to_target := target.global_position - player.global_position
		player.rotation.y = atan2(-to_target.x, -to_target.z)
		await _frames(2)
		var enemy_hp := target.health.current_health
		Input.action_press("attack")
		await _frames(3)
		Input.action_release("attack")
		await get_tree().create_timer(0.5).timeout
		_check("ataque (botão esquerdo) acerta o inimigo",
				target.health.current_health < enemy_hp or target.state == Enemy3D.State.DEAD)
		await _shot("ataque")
		# Crunchies (G23): matar o inimigo credita XP×2 e o contador da HUD atualiza.
		var crunchies_before := player.crunchies_total
		target.health.take_damage(target.health.max_health)
		await _frames(3)
		_check("Crunchies = XP × 2 creditado na morte (Q8: 10 XP → 20)", player.crunchies_total >= crunchies_before + 20.0)
		_check("contador da HUD mostra o Crunchies atual",
				_crunchies_label_text() == str(int(player.crunchies_total)),
				"HUD: %s" % _crunchies_label_text())
		await _shot("crunchies")

	# 9. Lock-on (Q).
	Input.action_press("lock_on")
	await _frames(2)
	Input.action_release("lock_on")
	_check("lock-on adquire alvo (Q)", player.lock_on.has_target())
	await _shot("lockon")

	# 9b. D5/Q11: roda do mouse alterna alvos; Tab abre o resumo SEM trocar
	# o alvo. Posiciona Neko entre os dois inimigos vivos mais próximos
	# para garantir 2 candidatos no raio do lock-on.
	var living: Array[Node3D] = []
	for node in get_tree().get_nodes_in_group("enemies"):
		var e := node as Enemy3D
		if e != null and e.is_lockable():
			living.append(e)
	if living.size() >= 2:
		var m1: Node3D = living[0]
		var m2: Node3D = living[1]
		player.global_position = (m1.global_position + m2.global_position) / 2.0 + Vector3(0, 0.4, 3)
		player.lock_on.acquire()
	if player.lock_on.has_target():
		var target_before_wheel := player.lock_on.target
		var wheel := InputEventMouseButton.new()
		wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
		wheel.pressed = true
		Input.parse_input_event(wheel)
		await get_tree().process_frame
		Input.parse_input_event(wheel)
		await _frames(3)
		_check("roda do mouse alterna o alvo (D5)",
				player.lock_on.target != target_before_wheel)
		var target_before_tab := player.lock_on.target
		Input.parse_input_event(_action_event("open_summary"))
		await _frames(3)
		var summary_tab := _find_by_instance(get_tree().root, SummaryUi)
		_check("Tab abre o resumo com o lock ativo (AK-020)",
				summary_tab != null and summary_tab.visible)
		_check("Tab não troca o alvo do lock-on (AK-020)",
				player.lock_on.target == target_before_tab)
		if summary_tab != null and summary_tab.visible:
			Input.parse_input_event(_action_event("open_summary"))
			await _frames(3)
		_check("resumo fecha e despausa (AK-020)", not get_tree().paused)

	# 9b. Minimapa (D6/G29): visível por padrão; M alterna.
	var minimap := arena.get_node("HUD/MinimapDisplay") as Control
	_check("minimapa visível por padrão", minimap != null and minimap.visible)
	Input.parse_input_event(_action_event("open_map"))
	await _frames(3)
	_check("M oculta o minimapa", minimap != null and not minimap.visible)
	Input.parse_input_event(_action_event("open_map"))
	await _frames(3)
	_check("M exibe o minimapa novamente", minimap != null and minimap.visible)
	await _shot("minimapa")

	# 9c. Baú (spec 3.3): interação E abre, anima e concede o item.
	# 2.7: baú de TESTE dedicado (o baú da mata foi aberto pelo gate e o
	# resto dos baús do mundo têm recompensas próprias — G38).
	var test_chest: Chest = (load("res://scenes/prototype3d/chest.tscn")
			as PackedScene).instantiate()
	test_chest.reward_id = "chest_reward"
	test_chest.reward_name = "Recompensa de Teste"
	test_chest.position = player.global_position + Vector3(0, 0, 2.0)
	add_child(test_chest)
	await _frames(5)
	player.global_position = test_chest.global_position + Vector3(0, 0.4, 1.2)
	await _frames(12)
	var ev_e := InputEventAction.new()
	ev_e.action = "interact"
	ev_e.pressed = true
	Input.parse_input_event(ev_e)
	await _frames(10)
	_check("baú abre com E e concede o item",
			test_chest._opened
			and player.inventory.get_item_count("chest_reward") == 1)

	# 9d. Fim de Jogo (spec 3.2): overlay animado no lugar do texto antigo.
	player.health.take_damage(player.health.max_health)
	await _frames(25)
	var game_over := arena.get_node("HUD").get_node_or_null("GameOver")
	var go_label := arena.get_node("HUD").get_node_or_null("GameOver/GameOverLabel") as Label
	_check("morte exibe Fim de Jogo centralizado (sem 'Neko caiu...')",
			game_over != null and go_label != null and go_label.text == "Fim de Jogo")
	for i in 120:
		await get_tree().physics_frame
	_check("apresentação dissolve ao renascer",
			arena.get_node("HUD").get_node_or_null("GameOver") == null or arena.get_node("HUD")._game_over_active == false)

	# 9c. Colisão de tronco: caminhar contra uma árvore não atravessa.
	var trunk: Node3D = null
	for node in arena.get_node("Environment/Trees").get_children():
		var tb: Node = node.get_node_or_null("TrunkBody")
		if tb != null:
			trunk = tb
			break
	_check("tronco com colisão presente", trunk != null)
	if trunk != null:
		var tpos: Vector3 = trunk.global_position
		player.global_position = Vector3(tpos.x, 0.4, tpos.z + 1.5)
		player.rotation.y = 0.0
		arena.get_node("Player/CameraRig").rotation.y = 0.0
		var antes := player.global_position
		Input.action_press("move_up")
		for i in 30:
			await get_tree().physics_frame
		Input.action_release("move_up")
		var desloc := player.global_position - antes
		var dist_tronco: float = Vector2(player.global_position.x - tpos.x,
				player.global_position.z - tpos.z).length()
		_check("caminhar contra a árvore é bloqueado",
				desloc.length() < 1.2 and dist_tronco > 0.35,
				"desloc=%.2f dist_tronco=%.2f" % [desloc.length(), dist_tronco])
		await _frames(3)

	# 10. Defesa segurada (botão direito): entra em BLOCKING; longe dos
	# inimigos, não consome postura.
	player.global_position = Vector3(-20, 0.4, -20)
	player.camera_rig.global_position = player.global_position + Vector3(0, 1.5, 0)
	await _frames(3)
	Input.action_press("block")
	await _frames(30)
	_check("defesa segurada entra em BLOCKING",
			player.get_defense_state() == CombatResolver.DefenseState.BLOCKING)
	_check("defesa sem ataques não consome postura", player.posture.current_posture <= 0.001)
	Input.action_release("block")
	await _frames(5)

	# 11. Esquiva/dash (Shift): deslocamento + i-frames + cooldown.
	start = player.global_position
	Input.action_press("dodge")
	await _frames(2)
	await _frames(2)
	Input.action_release("dodge")
	_check("esquiva entra em DODGING", player.state == Player3D.State.DODGING)
	_check("i-frames ativos na esquiva", player.is_invulnerable())
	await _shot("esquiva")
	for i in 20:
		await get_tree().physics_frame
	var dodge_moved := player.global_position - start
	_check("esquiva desloca Neko", dodge_moved.length() > 1.0, "%.2f m" % dodge_moved.length())
	var second := player.global_position
	Input.action_press("dodge")
	await _frames(2)
	Input.action_release("dodge")
	_check("cooldown impede esquiva imediata",
			player.global_position.distance_to(second) < 0.3 or player.state != Player3D.State.DODGING)
	Input.action_release("dodge")

	# 12. Inventário (R): abre, pausa, fecha.
	Input.parse_input_event(_action_event("open_inventory"))
	await _frames(3)
	var inv := _find_by_instance(get_tree().root, InventoryUi)
	_check("inventário abre com R", inv != null and inv.visible)
	_check("jogo pausado com inventário aberto", get_tree().paused)
	await _shot("inventario")
	if inv != null and inv.visible:
		inv.close()
		await _frames(3)
	_check("inventário fecha e despausa", not get_tree().paused)

	# 13. Resumo (Tab).
	Input.parse_input_event(_action_event("open_summary"))
	await _frames(3)
	var summary := _find_by_instance(get_tree().root, SummaryUi)
	_check("resumo abre com Tab", summary != null and summary.visible)
	_check("resumo pausa o jogo", get_tree().paused)
	await _shot("resumo")
	if summary != null and summary.visible:
		Input.parse_input_event(_action_event("open_summary"))
		await _frames(3)
	_check("resumo fecha e despausa", summary == null or not summary.visible)
	_check("jogo despausado após o resumo", not get_tree().paused)

	# 13b. Gamepad (D6): RT ataca, B esquiva, Start abre/fecha a pausa.
	var pad_target := _nearest_enemy(player)
	if pad_target != null:
		player.global_position = pad_target.global_position + Vector3(0, 0.4, 2.0)
		var to_pad := pad_target.global_position - player.global_position
		player.rotation.y = atan2(-to_pad.x, -to_pad.z)
		await _frames(2)
		var pad_hp := pad_target.health.current_health
		var rt := InputEventJoypadMotion.new()
		rt.axis = JOY_AXIS_TRIGGER_RIGHT
		rt.axis_value = 1.0
		Input.parse_input_event(rt)
		await _frames(4)
		var rt_up := InputEventJoypadMotion.new()
		rt_up.axis = JOY_AXIS_TRIGGER_RIGHT
		rt_up.axis_value = 0.0
		Input.parse_input_event(rt_up)
		# D6 valida que o gamepad DISPARA o ataque: nos passos 10–13 os
		# inimigos alcançam o jogador (sem de-agro — AK-007) e a reação ao
		# dano (AK-003) cancela o swing, então dano no alvo aqui seria
		# corrida; o dano em inimigo é coberto pelo passo 8 (mouse).
		_check("gamepad RT dispara o ataque (D6)",
				player.state == Player3D.State.ATTACKING or player._attack_buffer_left > 0.0)
		await _frames(40)
		var b_btn := InputEventJoypadButton.new()
		b_btn.button_index = JOY_BUTTON_B
		b_btn.pressed = true
		Input.parse_input_event(b_btn)
		await _frames(3)
		var b_up := InputEventJoypadButton.new()
		b_up.button_index = JOY_BUTTON_B
		b_up.pressed = false
		Input.parse_input_event(b_up)
		_check("gamepad B esquiva (D6)", player.state == Player3D.State.DODGING)
		for i in 20:
			await get_tree().physics_frame
	var start_btn := InputEventJoypadButton.new()
	start_btn.button_index = JOY_BUTTON_START
	start_btn.pressed = true
	Input.parse_input_event(start_btn)
	await _frames(3)
	var start_up := InputEventJoypadButton.new()
	start_up.button_index = JOY_BUTTON_START
	start_up.pressed = false
	Input.parse_input_event(start_up)
	var pause_gp := _find_by_instance(get_tree().root, PauseMenu)
	_check("gamepad Start abre a pausa (D6)", pause_gp != null and pause_gp.visible)
	Input.parse_input_event(_action_event("ui_cancel"))
	await _frames(3)
	_check("gamepad: Esc/B fecha a pausa aberta", pause_gp != null and not pause_gp.visible)

	# 14. Pausa (ação pause) + Esc fecha (AK-021) + foco (AK-023) + Salvar e Sair.
	var pause := _find_by_instance(get_tree().root, PauseMenu)
	Input.parse_input_event(_action_event("pause"))
	await _frames(3)
	_check("pausa abre com a ação pause (Esc/Start)", pause != null and pause.visible)
	var pause_was_open: bool = pause != null and pause.visible
	var focus := get_viewport().gui_get_focus_owner()
	_check("pausa coloca o foco em um botão (AK-023)",
			focus != null and pause != null and pause.is_ancestor_of(focus))
	await _shot("pausa")
	Input.parse_input_event(_action_event("ui_cancel"))
	await _frames(3)
	_check("Esc fecha a pausa (AK-021)",
			pause_was_open and pause != null and not pause.visible and not get_tree().paused)
	Input.parse_input_event(_action_event("pause"))
	await _frames(3)

	# AK-205 (Resumo sobre a pausa) foi SUPERADO pela G43: o botão "Resumo"
	# saiu da pausa (Retomar/Configurações/Salvar e Sair); o Resumo segue
	# acessível via Tab no gameplay (testado acima, AK-020).

	var save_exit := _find_button(pause, "Salvar e Sair")
	_check("Salvar e Sair presente e habilitado", save_exit != null and not save_exit.disabled)
	if save_exit != null:
		save_exit.pressed.emit()
	var is_menu := func() -> bool:
		return get_tree().current_scene != null \
			and get_tree().current_scene.scene_file_path == "res://scenes/ui3d/main_menu.tscn"
	_check("Salvar e Sair volta ao menu com o jogo salvo", await _wait_until(is_menu, 300))
	var saved := SaveManager.slot_info(SaveManager.current_slot)
	_check("save persistido no slot da sessão", saved.get("exists", false))
	await _shot("menu_salvo")

	# Relatório.
	print("=== RELATÓRIO DA VALIDAÇÃO AO VIVO ===")
	for line in report:
		print(line)
	print("RESULTADO: %d ok, %d falha(s)" % [report.size() - failed.size(), failed.size()])
	await _frames(5)
	get_tree().quit(0 if failed.is_empty() else 1)
