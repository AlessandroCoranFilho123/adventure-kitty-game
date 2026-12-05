extends Node3D

## Arena de teste 3D do protótipo (ADR-012) — ambiente de validação da
## fundação third-person: movimento, câmera, lock-on e combate.
## Integra as interfaces de sessão: pausa (Esc/Start), inventário (R/Y),
## resumo (Tab) e persistência no slot atual.

const MAIN_MENU_SCENE := "res://scenes/ui3d/main_menu.tscn"
const SPAWN_POSITION := Vector3(0.0, 0.5, 8.0)
## Fase de abertura (criador, 15/11/2026): o jogador sai da casa de Sabu
## direto para o mundo — sem monstros e sem espada até o baú da mata.
const HOUSE_EXIT_SPAWN := Vector3(0.0, 0.5, 30.0)
const CHEST_FOREST_POSITION := Vector3(55.0, 0.02, -35.0)
## Banco de descanso (G36 — criador, 16/11/2026): perto do baú, surge junto
## com a dica pós-tutorial. Assento = centro do banco + altura do assento.
const BENCH_POSITION := Vector3(57.0, 0.02, -33.0)
const BENCH_SEAT_OFFSET := Vector3(0.0, 0.35, 0.0)
## Parkour ao sul (G38): pedras flutuando sobre a água; queda = respawn no
## início do percurso (provisório — comportamento da água segue OPEN).
const PARKOUR_START := Vector3(0.0, 1.9, 50.5)
## Miniboss oeste (G38 — 1 dos 2 minibosses de Kirigakure, Q18): guarda o
## baú de 50 Crunchies.
const WEST_MINIBOSS_POSITION := Vector3(-75.0, 0.4, -20.0)
## Monstros do descanso (G25 — inimigos comuns reaparecem no descanso):
## 3 monstros surgem no spawn após o PRIMEIRO descanso, guardando um baú
## com 15 Crunchies que desespawna 3 s após aberto.
const REST_GUARD_SPAWNS: Array[Vector3] = [
	Vector3(-3.0, 0.4, 27.0), Vector3(0.0, 0.4, 29.0), Vector3(3.0, 0.4, 26.0),
]
const REST_CHEST_POSITION := Vector3(4.0, 0.02, 27.0)
## Meio-extensão jogável (chão 220×220, muros em ±110): limite do clamp de
## carga para saves fora da área construída não teleportarem (AK-035).
const PLAYABLE_HALF_EXTENT: float = 108.0

@onready var player: Player3D = $Player
@onready var hud: CanvasLayer = $HUD

var pause_menu: PauseMenu
var inventory_ui: InventoryUi
var summary_ui: SummaryUi
var enemies_defeated: int = 0
var _event_sfx: EventSfx
var _mouse_captured: bool = true
## Fase de abertura ativa: sem inimigos, espada bloqueada até o baú da mata
## com banner + tutorial (G11). Consumida ao pegar a espada.
var kingdom_objectives := KingdomObjectives.new()   # G59: objetivos + mapas
var _intro_phase: bool = false
var _rest_hint_active: bool = false
var _bench_map_unlocked: bool = false
var _rest_monsters_spawned: bool = false
var _rest_guards_left: int = 0
var _chest_rest: Chest
var sanctuary: Sanctuary
## IDs de pontos de descanso desbloqueados (persistidos — world.rest_points,
## v3/G36); a rede de fast travel do RestMenu só lista estes.
var _unlocked_rest_points: Array[String] = []
## Transforms originais dos inimigos da arena, guardados na abertura para o
## pós-tutorial recriá-los (G36: sem monstros até a espada/tutorial).
var _enemy_spawns: Array = []
var rest_menu: RestMenu
var region_music: RegionMusic


func _ready() -> void:
	_event_sfx = EventSfx.new()
	_event_sfx.name = "EventSfx"
	add_child(_event_sfx)
	hud.setup(player)
	_setup_region_theme()
	rest_menu = RestMenu.new()
	rest_menu.name = "RestMenu"
	add_child(rest_menu)
	rest_menu.rested.connect(_on_rest)
	rest_menu.closed.connect(func() -> void:
		if player != null and player.sitting:
			player.stand())
	sanctuary = Sanctuary.new()
	sanctuary.name = "Sanctuary"
	add_child(sanctuary)
	sanctuary.setup(player, hud)
	# G59: baús do santuário (Chave/Chave Especial) e miniboss entram no
	# registro via sinais — o santuário não conhece ids de objetivo.
	sanctuary.chest_opened.connect(_on_sanctuary_objective_chest)
	# G59/1B-d: Ignis entra como objetivo PENDENTE (100% só com ele). A
	# sala do boss existe; o chefe em si é entrega futura — posição
	# provisória no fundo do santuário até o cenário defini-la.
	kingdom_objectives.set_objective_position("boss_kirigakure_01",
			Vector3(0.0, 0.67, -104.0))
	# G59/1B-c: o objetivo do miniboss do santuário conclui SOMENTE quando o
	# baú da Chave Especial é aberto (morte no santuário reseta tudo — G38).
	kingdom_objectives.set_objective_position("miniboss_kirigakure_02",
			sanctuary.miniboss_position())
	player.player_died.connect(func() -> void: sanctuary.reset())
	# Overlay de debug de combate (G57) — só com AK_DEBUG=1 no ambiente;
	# nunca aparece no jogo normal (TOOLBOX §3).
	if OS.get_environment("AK_DEBUG") == "1":
		add_child(CombatDebugHud.new(player))
	# Baús estáticos do mundo (G38): banner de Crunchies e o desbloqueio
	# do baú oeste quando o miniboss cai.
	# G59: baús estáticos do mundo → registro de objetivos (ids estáveis;
	# posições REAIS dos nós — nada digitado à mão).
	const WORLD_CHEST_OBJECTIVE_IDS := {
		"Environment/PropsMisc/Parkour/ParkEnd/ChestParkour": "chest_kirigakure_01",
		"Environment/PropsMisc/ChestHouse": "chest_kirigakure_02",
		"Environment/PropsMisc/ChestWest": "chest_kirigakure_03",
	}
	for chest_path in ["Environment/PropsMisc/Parkour/ParkEnd/ChestParkour",
			"Environment/PropsMisc/ChestHouse", "Environment/PropsMisc/ChestWest"]:
		var world_chest := get_node_or_null(NodePath(chest_path)) as Chest
		if world_chest != null:
			world_chest.opened.connect(_on_world_chest_opened.bind(world_chest))
			var objective_id: String = WORLD_CHEST_OBJECTIVE_IDS.get(
					chest_path, "")
			world_chest.objective_id = objective_id
			kingdom_objectives.set_objective_position(objective_id,
					world_chest.global_position)
			world_chest.opened.connect(func(_n: String) -> void:
				kingdom_objectives.mark_completed(objective_id))
	_intro_phase = SaveManager.pending_intro_phase
	SaveManager.pending_intro_phase = false
	if _intro_phase:
		# Fase de abertura: sem monstros perto (não há espada ainda) e Neko
		# surge na saída da casa de Sabu, sem espada equipada. As posições
		# originais dos inimigos são guardadas para o pós-tutorial (G36).
		_hide_intro_enemies()
		player.global_position = HOUSE_EXIT_SPAWN
		player.has_sword = false
	else:
		for enemy in get_tree().get_nodes_in_group("enemies"):
			if enemy is Enemy3D:
				(enemy as Enemy3D).set_player(player)
				(enemy as Enemy3D).combat_message.connect(hud.show_message)
				(enemy as Enemy3D).enemy_died.connect(_on_enemy_died)
	player.player_died.connect(_on_player_died)
	pause_menu = PauseMenu.new()
	add_child(pause_menu)
	pause_menu.resumed.connect(func() -> void: _mouse_captured = true)
	pause_menu.menu_requested.connect(func() -> void:
		region_music.fade_out()
		await get_tree().create_timer(0.8).timeout
		get_tree().change_scene_to_file(MAIN_MENU_SCENE))
	inventory_ui = InventoryUi.new()
	add_child(inventory_ui)
	inventory_ui.closed.connect(func() -> void: _mouse_captured = true)
	summary_ui = SummaryUi.new()
	add_child(summary_ui)
	summary_ui.closed.connect(_on_summary_closed)
	_apply_pending_load()
	# Spec 10/11/2026 (3.1): áudio de início ao entrar no jogo (save
	# aberto ou novo jogo) — nunca na abertura do executável/menu.
	if SaveManager.pending_start_audio:
		SaveManager.pending_start_audio = false
		_event_sfx.play(load("res://assets/audio/sfx/events/game_start.mp3"))
	# G48 item 5: o baú da espada tem que EXISTIR sempre que Neko está SEM
	# espada — inclusive ao CONTINUAR um save anterior à espada (softlock
	# real: o save do criador ficou sem baú e sem espada). O baú genérico
	# de teste só existe quando a espada já foi obtida.
	var chest: Node3D = (load("res://scenes/prototype3d/chest.tscn") as PackedScene).instantiate()
	if not player.has_sword:
		# Baú da espada: escondido na mata ao redor, longe da trilha.
		chest.position = CHEST_FOREST_POSITION
		chest.reward_id = "weapon_common_sword"
		chest.reward_name = "Espada Comum"
		chest.reward_desc = "Uma espada simples encontrada na mata de Kirigakure."
		chest.reward_color = Color(0.75, 0.72, 0.68)
		chest.opened.connect(_on_sword_chest_opened)
		# G59: o baú da espada é objetivo persistente (estado no registro —
		# sobrevive à recriação do nó enquanto Neko não tem espada, G48).
		chest.objective_id = "chest_kirigakure_04"
		kingdom_objectives.set_objective_position("chest_kirigakure_04",
				chest.position)
		chest.opened.connect(func(_n: String) -> void:
			kingdom_objectives.mark_completed("chest_kirigakure_04"))
		# Objetivo reaparece também no load sem espada (G46 item 1) e os
		# inimigos seguem escondidos até o pós-tutorial.
		hud.show_objective("Encontre uma espada")
		inventory_ui.set_objective("Encontre uma espada na mata de Kirigakure")
		if not _intro_phase:
			_hide_intro_enemies()
			_intro_phase = true
	else:
		chest.position = Vector3(2.0, 0.0, 4.0)
	# Fora da abertura o banco já é mobília fixa do mundo (G36); na
	# abertura ele surge junto com a dica pós-tutorial.
	if not _intro_phase:
		var bench: BenchRest = (load("res://scenes/prototype3d/bench_rest.tscn") as PackedScene).instantiate()
		bench.name = "BenchRest"
		bench.position = BENCH_POSITION
		add_child(bench)
		bench.interacted.connect(_on_bench_interacted)
	add_child(chest)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	print("[arena3d] Protótipo 3D carregado. Neko em ", player.global_position)

	# Vegetação decorativa em massa (MultiMesh): converte os 49 Smalls em 13
	# MultiMeshInstance3D (um por tipo de mesh), preservando densidade e
	# distribuição visual (posições determinísticas do tscn original).
	var vegetation = get_node("Environment/Vegetation")
	if vegetation != null:
		var bake = load("res://scripts/world/vegetation_bake.gd")
		vegetation.set_script(bake)
		vegetation.bake(vegetation)


## G48 item 5: fase de abertura — remove os inimigos do mundo (guardando
## as posições para o pós-tutorial, G36) enquanto Neko não tem espada.
func _hide_intro_enemies() -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy is Node3D:
			_enemy_spawns.append({
				"position": (enemy as Node3D).global_position,
				"rotation_y": (enemy as Node3D).rotation.y,
			})
		enemy.queue_free()


## Tema da região de Kirigakure (asset do criador, 16/11/2026): toca a
## faixa inteira com fade-in, cooldown de 30 s e recomeço (criador,
## 21/11/2026), em volume menor (-6 dB). Ao sair do mundo,
## `region_music.fade_out()` desce o volume antes da troca de cena (G36).
func _setup_region_theme() -> void:
	region_music = RegionMusic.new()
	region_music.name = "RegionTheme"
	add_child(region_music)
	region_music.play("res://assets/audio/music/japanese.wav", -12.0)
	# G51 item 6: nova música de Kirigakure (japanese.mp3) em -12 dB
	# (volume normalizado — a anterior "estava muito alta").


## Abertura do baú da espada (fase de abertura): concede a espada, mostra o
## banner "Espada Comum Encontrada" e abre o tutorial carrossel do Sabu
## (G11) com a frase oficial — na sequência do banner.
func _on_sword_chest_opened(reward_name: String) -> void:
	if not _intro_phase:
		return
	_intro_phase = false
	player.gain_sword()
	hud.show_item_banner("%s Encontrada" % reward_name, func() -> void:
		var tutorial := TutorialCarousel.new()
		tutorial.name = "TutorialCarousel"
		add_child(tutorial)
		tutorial.finished.connect(_after_combat_tutorial)
		tutorial.start())


## Após o carrossel de combate (G36 — criador, 16/11/2026): os inimigos
## retornam às suas posições originais (a espada já foi obtida), 1,5 s
## depois surge a dica do banco (não obrigatória — fecha com E) e o banco
## de descanso aparece perto do baú.
func _after_combat_tutorial() -> void:
	_spawn_combat_enemies()
	sanctuary.armed = true
	_spawn_west_miniboss()
	await get_tree().create_timer(1.5).timeout
	if not is_inside_tree():
		return
	var hint := RestHint.new()
	hint.name = "RestHint"
	add_child(hint)
	hint.finished.connect(func() -> void: _rest_hint_active = false)
	hint.show_hint()
	_rest_hint_active = true
	var bench: BenchRest = (load("res://scenes/prototype3d/bench_rest.tscn") as PackedScene).instantiate()
	bench.name = "BenchRest"
	bench.position = BENCH_POSITION
	add_child(bench)
	bench.interacted.connect(_on_bench_interacted)


## Recria os inimigos nas transforms originais da arena (fase pós-tutorial).
func _spawn_combat_enemies() -> void:
	var scene: PackedScene = load("res://scenes/prototype3d/enemy_3d.tscn")
	for spawn: Dictionary in _enemy_spawns:
		var enemy: Enemy3D = scene.instantiate()
		enemy.position = spawn["position"]
		enemy.rotation.y = spawn["rotation_y"]
		add_child(enemy)
		enemy.set_player(player)
		enemy.combat_message.connect(hud.show_message)
		enemy.enemy_died.connect(_on_enemy_died)


## Interação com o banco: Neko senta (animação rápida), a PRIMEIRA
## interação desbloqueia o ponto na rede de fast travel e o mapa no
## minimapa, e o RestMenu abre.
func _on_bench_interacted(seated_player: Player3D) -> void:
	if _rest_hint_active:
		return
	seated_player.sit(BENCH_POSITION + BENCH_SEAT_OFFSET)
	if not (_unlocked_rest_points.has("kirigakure_forest")):
		_unlocked_rest_points.append("kirigakure_forest")
	if not _bench_map_unlocked:
		_bench_map_unlocked = true
		hud.show_message("Mapa de Kirigakure desbloqueado")
	rest_menu.set_travel_state(_unlocked_rest_points, "kirigakure_forest")
	rest_menu.open()


## Viagem rápida (G36 — ref. Sekiro): levanta Neko direto no ponto de
## destino; o RestMenu só oferece pontos desbloqueados e bloqueia o atual.
func _spawn_rest_guards() -> void:
	var scene: PackedScene = load("res://scenes/prototype3d/enemy_3d.tscn")
	for pos: Vector3 in REST_GUARD_SPAWNS:
		var enemy: Enemy3D = scene.instantiate()
		enemy.position = pos
		add_child(enemy)
		enemy.set_player(player)
		enemy.combat_message.connect(hud.show_message)
		enemy.enemy_died.connect(_on_rest_guard_died.bind(enemy))
		_rest_guards_left += 1
	var chest: Chest = (load("res://scenes/prototype3d/chest.tscn") as PackedScene).instantiate()
	chest.name = "ChestRest"
	chest.position = REST_CHEST_POSITION
	chest.reward_crunchies = 15
	chest.reward_name = "Crunchies"
	chest.banner_text = "15 Crunchies Encontrados"
	chest.locked = true
	chest.locked_prompt = "Trancado — os monstros guardam este baú"
	add_child(chest)
	chest.opened.connect(_on_rest_chest_opened.bind(chest))
	# G59: desespawna 3 s após aberto (G38) — a conclusão vive no registro.
	chest.objective_id = "chest_kirigakure_05"
	kingdom_objectives.set_objective_position("chest_kirigakure_05",
			chest.position)
	chest.opened.connect(func(_n: String) -> void:
		kingdom_objectives.mark_completed("chest_kirigakure_05"))
	_chest_rest = chest
	hud.show_message("Monstros surgiram no acampamento!")


func _on_rest_guard_died(enemy: Node) -> void:
	_rest_guards_left = maxi(_rest_guards_left - 1, 0)
	if _rest_guards_left == 0 and _chest_rest != null and is_instance_valid(_chest_rest):
		_chest_rest.unlock()
		hud.show_message("O baú foi destrancado!")


func _on_rest_chest_opened(_reward_name: String, chest: Chest) -> void:
	# G38: aberto, o baú desespawna após 3 segundos; se não abrir, continua.
	await get_tree().create_timer(3.0).timeout
	if chest != null and is_instance_valid(chest):
		chest.queue_free()
	if _chest_rest == chest:
		_chest_rest = null


## Miniboss oeste (G38 — 1 dos 2 minibosses de Kirigakure, Q18): guarda o
## baú de 50 Crunchies (trancado até a derrota dele).
func _spawn_west_miniboss() -> void:
	var miniboss: Enemy3D = (load("res://scenes/prototype3d/enemy_3d.tscn") as PackedScene).instantiate()
	miniboss.name = "WestMiniboss"
	miniboss.position = WEST_MINIBOSS_POSITION
	add_child(miniboss)
	miniboss.set_miniboss()
	miniboss.set_player(player)
	miniboss.combat_message.connect(hud.show_message)
	miniboss.enemy_died.connect(_on_west_miniboss_died.bind(miniboss))
	kingdom_objectives.set_objective_position("miniboss_kirigakure_01",
			WEST_MINIBOSS_POSITION)
	miniboss.enemy_died.connect(func() -> void:
		kingdom_objectives.mark_completed("miniboss_kirigakure_01"))


## G59: baú do santuário → objetivo via reward_id estável do código.
func _on_sanctuary_objective_chest(chest: Chest) -> void:
	var objective_id: String = KingdomObjectives.REWARD_ID_TO_OBJECTIVE.get(
			chest.reward_id, "")
	if objective_id.is_empty():
		return
	kingdom_objectives.set_objective_position(objective_id,
			chest.global_position)
	kingdom_objectives.mark_completed(objective_id)
	# G59/1B-c: obter a Chave Especial implica o miniboss derrotado (a
	# morte no santuário reseta tudo — G38 —, então a morte em si não conta).
	if objective_id == "chest_kirigakure_07":
		kingdom_objectives.mark_completed("miniboss_kirigakure_02")


func _on_world_chest_opened(_reward_name: String, chest: Chest) -> void:
	if chest.reward_crunchies > 0:
		hud.show_item_banner("%d Crunchies Encontrados" % chest.reward_crunchies)
	else:
		hud.show_item_banner("%s Encontrada" % chest.reward_name)


func _on_west_miniboss_died(miniboss: Node) -> void:
	var west_chest := get_node_or_null("Environment/PropsMisc/ChestWest") as Chest
	if west_chest != null and is_instance_valid(west_chest):
		west_chest.unlock()
		hud.show_message("Um baú foi destrancado a oeste!")


func _on_travel_requested(point: Dictionary) -> void:
	if player == null:
		return
	var pos: Vector3 = point["position"]
	player.stand_at(Vector3(pos.x, 0.5, pos.z + 1.5))
	hud.show_message("Viajou para %s" % point["name"])


## Descansar (G25): vida restaurada (cargas da cura: nada a restaurar
## enquanto a Pílula Curativa não existe no jogo) e auto-save no slot
## atual da sessão.
func _on_rest() -> void:
	if player != null:
		player.health.heal(player.health.max_health)
		player.restore_cure_charges()
		player.stand()
		# FASE 3 3.1 (Q6): o descanso vira o ponto de respawn da morte.
		player.last_rest_position = player.global_position
		player.has_last_rest = true
		_respawn_common_enemies()
	if SaveManager.current_slot >= 0:
		SaveManager.save_slot(SaveManager.current_slot, collect_save_data())
		hud.show_message("Descansou. Progresso salvo.")
	else:
		hud.show_message("Descansou.")
	# G38: o PRIMEIRO descanso traz 3 monstros ao spawn — derrotando libera
	# o baú com 15 Crunchies (que desespawna 3 s após aberto).
	if not _rest_monsters_spawned:
		_rest_monsters_spawned = true
		_spawn_rest_guards()


## FASE 3 3.1 (G25): os inimigos COMUNS mortos reaparecem nos pontos
## originais ao descansar; especiais/minibosses derrotados permanecem.
func _respawn_common_enemies() -> void:
	if _enemy_spawns.is_empty():
		return
	for record: Dictionary in _enemy_spawns:
		var enemy: Enemy3D = (load("res://scenes/prototype3d/enemy_3d.tscn")
				as PackedScene).instantiate()
		enemy.position = record["position"]
		enemy.rotation.y = record["rotation_y"]
		add_child(enemy)
		enemy.set_player(player)
		enemy.combat_message.connect(hud.show_message)
		enemy.enemy_died.connect(_on_enemy_died)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("open_summary") and not pause_menu.visible 			and not inventory_ui.visible:
		summary_ui.open(_summary_data())
		get_tree().paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("open_inventory"):
		if not pause_menu.visible and not summary_ui.visible:
			_mouse_captured = false
			# G46 item 4: o jogador é passado para o mapa da aba do inventário.
			inventory_ui.set_map_context(kingdom_objectives,
					_unlocked_rest_points, player)
			inventory_ui.toggle(player)
		get_viewport().set_input_as_handled()
		return
	# D6/AK-022: abrir a pausa usa a ação dedicada (Esc/Start) — o
	# ui_cancel fica para cancelar menus (B no gamepad, contextual).
	if event.is_action_pressed("pause") and not inventory_ui.visible:
		if summary_ui.visible:
			summary_ui.visible = false
			_mouse_captured = true
		elif pause_menu.visible:
			pause_menu._resume()
		else:
			_mouse_captured = false
			pause_menu.open(SaveManager.current_slot, collect_save_data)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.is_pressed() and not _mouse_captured \
			and not pause_menu.visible and not inventory_ui.visible and not summary_ui.visible:
		_mouse_captured = true
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(_delta: float) -> void:
	# Parkour ao sul (G38): cair na água devolve o jogador ao início do
	# percurso (provisório — o comportamento da água/natação segue OPEN).
	if player != null and player.global_position.y < -0.6 			and player.global_position.z > 45.0 			and player.global_position.z < 96.0:
		player.global_position = PARKOUR_START
		player.velocity = Vector3.ZERO
		hud.show_message("Você caiu na água")
	var want_captured: bool = _mouse_captured and not pause_menu.visible \
			and not inventory_ui.visible and not summary_ui.visible
	var expected := Input.MOUSE_MODE_CAPTURED if want_captured else Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode != expected:
		Input.mouse_mode = expected


func _on_enemy_died() -> void:
	enemies_defeated += 1
	# G16: qualquer abate reduz em 50% a pressão acumulada de Neko.
	if player != null:
		player.posture.reduce_half()


## Ambientação da arena expandida: platô com rampa, rochas, árvores,
## tufos de grama e caminhos de terra — composição com semente fixa
## (determinística), evitando o centro (spawn/trilha) e as áreas de combate.
func _on_player_died() -> void:
	await get_tree().create_timer(CombatDefaults.RESPAWN_DELAY).timeout
	if is_instance_valid(player):
		if player.has_last_rest:
			player.respawn(player.last_rest_position)
		else:
			player.respawn(SPAWN_POSITION)
		hud.dismiss_game_over()


## Dados de save coletados pelo menu de pausa (slot atual da sessão).
## O jogador entra pelo ponto único de serialização (L4/AK-031).
func collect_save_data() -> Dictionary:
	return {
		"meta": {
			"character": "Neko",
			"location": "Domínio de Kirigakure — arena de teste",
			"progress": "%d inimigos derrotados" % enemies_defeated,
			"playtime_seconds": SaveManager.get_total_playtime(),
		},
		"player": player.to_save_data(),
		"world": {
			"enemies_defeated": enemies_defeated,
			"map_unlocked": _bench_map_unlocked,       # v3 (G36)
			"rest_points": _unlocked_rest_points,      # v3 (G36)
			"objectives": kingdom_objectives.to_save_data(),  # v6 (G59)
		},
	}


func _apply_pending_load() -> void:
	if SaveManager.pending_load.is_empty():
		return
	var data := SaveManager.pending_load
	player.load_save_data(data.get("player", {}))
	var world: Variant = data.get("world", {})
	if typeof(world) == TYPE_DICTIONARY:
		enemies_defeated = maxi(int(world.get("enemies_defeated", 0)), 0)
		# v3 (G36): desbloqueios de mapa e pontos de descanso persistidos.
		if bool(world.get("map_unlocked", false)) and not _bench_map_unlocked:
			_bench_map_unlocked = true
		for point_id: Variant in world.get("rest_points", []):
			if not (str(point_id) in _unlocked_rest_points):
				_unlocked_rest_points.append(str(point_id))
		# v6 (G59): objetivos concluídos e mapas possuídos.
		var objectives_data: Variant = world.get("objectives", {})
		if typeof(objectives_data) == TYPE_DICTIONARY:
			kingdom_objectives.from_save_data(objectives_data)
	# Mantém a posição dentro da área jogável e acopla a câmera sem a
	# varrida do lerp (AK-035).
	player.global_position = Vector3(
		clampf(player.global_position.x, -PLAYABLE_HALF_EXTENT, PLAYABLE_HALF_EXTENT),
		maxf(player.global_position.y, 0.4),
		clampf(player.global_position.z, -PLAYABLE_HALF_EXTENT, PLAYABLE_HALF_EXTENT))
	player.camera_rig.global_position = player.global_position \
			+ Vector3(0.0, CombatDefaults.CAMERA_PIVOT_HEIGHT, 0.0)
	SaveManager.pending_load = {}
	hud.show_message("Jogo carregado")


func _on_summary_closed() -> void:
	# Fechado por Tab/Esc durante o gameplay: retoma. Aberto pela pausa:
	# a pausa continua visível por baixo.
	if not pause_menu.visible:
		get_tree().paused = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		_mouse_captured = true


func _summary_data() -> Dictionary:
	return {
		"hearts_current": int(player.health.current_health / 2.0),
		"hearts_max": int(player.health.max_health / 2.0),
		"xp": player.xp_total,
		"playtime": _format_playtime(SaveManager.get_total_playtime()),
		# G50: somente o NOME DO REINO na localização do resumo.
		"location": "Domínio de Kirigakure",
		"progress": "%d inimigos derrotados" % enemies_defeated,
		"items": player.inventory.total_items(),
		"enemies_defeated": enemies_defeated,
	}


func _open_summary() -> void:
	summary_ui.open(_summary_data())


func _format_playtime(seconds: float) -> String:
	var total := int(seconds)
	return "%02d:%02d" % [total / 3600, (total / 60) % 60]
