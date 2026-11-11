extends Node3D

## Arena de teste 3D do protótipo (ADR-012) — ambiente de validação da
## fundação third-person: movimento, câmera, lock-on e combate.
## Integra as interfaces de sessão: pausa (Esc/Start), inventário (R/Y),
## resumo (Tab) e persistência no slot atual.

const MAIN_MENU_SCENE := "res://scenes/ui3d/main_menu.tscn"
const SPAWN_POSITION := Vector3(0.0, 0.5, 8.0)
## Meio-extensão jogável (chão 55×55, muros em ±27): limite do clamp de
## carga para saves fora da área construída não teleportarem (AK-035).
const PLAYABLE_HALF_EXTENT: float = 26.0

@onready var player: Player3D = $Player
@onready var hud: CanvasLayer = $HUD

var pause_menu: PauseMenu
var inventory_ui: InventoryUi
var summary_ui: SummaryUi
var enemies_defeated: int = 0
var _event_sfx: EventSfx
var _mouse_captured: bool = true


func _ready() -> void:
	_event_sfx = EventSfx.new()
	_event_sfx.name = "EventSfx"
	add_child(_event_sfx)
	hud.setup(player)
	_build_ambience()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy is Enemy3D:
			(enemy as Enemy3D).set_player(player)
			(enemy as Enemy3D).combat_message.connect(hud.show_message)
			(enemy as Enemy3D).enemy_died.connect(_on_enemy_died)
	player.player_died.connect(_on_player_died)
	pause_menu = PauseMenu.new()
	add_child(pause_menu)
	pause_menu.resumed.connect(func() -> void: _mouse_captured = true)
	pause_menu.summary_requested.connect(_open_summary)
	pause_menu.menu_requested.connect(func() -> void:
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
	var chest: Node3D = (load("res://scenes/prototype3d/chest.tscn") as PackedScene).instantiate()
	chest.position = Vector3(2.0, 0.0, 4.0)
	add_child(chest)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	print("[arena3d] Protótipo 3D carregado. Neko em ", player.global_position)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("open_summary") and not pause_menu.visible 			and not inventory_ui.visible:
		summary_ui.open(_summary_data())
		get_tree().paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_viewport().set_input_as_handled()
		return
	# D6/G29: M/dpad↑ alterna o minimapa (fora de telas abertas).
	if event.is_action_pressed("open_map") and not pause_menu.visible 			and not inventory_ui.visible and not summary_ui.visible:
		hud.toggle_minimap()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("open_inventory"):
		if not pause_menu.visible and not summary_ui.visible:
			_mouse_captured = false
			inventory_ui.toggle(player.inventory)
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
	var want_captured: bool = _mouse_captured and not pause_menu.visible \
			and not inventory_ui.visible and not summary_ui.visible
	var expected := Input.MOUSE_MODE_CAPTURED if want_captured else Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode != expected:
		Input.mouse_mode = expected


func _on_enemy_died() -> void:
	enemies_defeated += 1


## Ambientação da arena expandida: platô com rampa, rochas, árvores,
## tufos de grama e caminhos de terra — composição com semente fixa
## (determinística), evitando o centro (spawn/trilha) e as áreas de combate.
func _build_ambience() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261106
	var container := Node3D.new()
	container.name = "Ambience"
	add_child(container)

	# Platô elevado com rampa de acesso (variação de altura).
	var plateau_mat := StandardMaterial3D.new()
	plateau_mat.albedo_color = Color(0.3, 0.36, 0.26)
	var plateau := MeshInstance3D.new()
	var plateau_mesh := BoxMesh.new()
	plateau_mesh.size = Vector3(9, 1.4, 9)
	plateau.mesh = plateau_mesh
	plateau.material_override = plateau_mat
	plateau.position = Vector3(-13, 0.7, -13)
	container.add_child(plateau)
	var plateau_body := StaticBody3D.new()
	plateau_body.position = plateau.position
	container.add_child(plateau_body)
	var plateau_shape := CollisionShape3D.new()
	var plateau_shape_mesh := BoxShape3D.new()
	plateau_shape_mesh.size = Vector3(9, 1.4, 9)
	plateau_shape.shape = plateau_shape_mesh
	plateau_body.add_child(plateau_shape)
	var ramp := MeshInstance3D.new()
	var ramp_mesh := BoxMesh.new()
	ramp_mesh.size = Vector3(5, 0.3, 5.4)
	ramp.mesh = ramp_mesh
	ramp.material_override = plateau_mat
	ramp.position = Vector3(-13, 0.55, -6.2)
	ramp.rotation.x = -0.26
	container.add_child(ramp)
	var ramp_body := StaticBody3D.new()
	ramp_body.position = ramp.position
	ramp_body.rotation = ramp.rotation
	container.add_child(ramp_body)
	var ramp_shape := CollisionShape3D.new()
	var ramp_shape_mesh := BoxShape3D.new()
	ramp_shape_mesh.size = Vector3(5, 0.3, 5.4)
	ramp_shape.shape = ramp_shape_mesh
	ramp_body.add_child(ramp_shape)
	for side in [-1.0, 1.0]:
		var wall := MeshInstance3D.new()
		var wall_mesh := BoxMesh.new()
		wall_mesh.size = Vector3(9, 1.2, 0.5)
		wall.mesh = wall_mesh
		wall.material_override = plateau_mat
		wall.position = Vector3(-13 + side * 4.75, 0.6, -17.25)
		container.add_child(wall)
		var wall_body := StaticBody3D.new()
		wall_body.position = wall.position
		container.add_child(wall_body)
		var wall_shape := CollisionShape3D.new()
		var wall_shape_mesh := BoxShape3D.new()
		wall_shape_mesh.size = Vector3(9, 1.2, 0.5)
		wall_shape.shape = wall_shape_mesh
		wall_body.add_child(wall_shape)

	var rock_mat := StandardMaterial3D.new()
	rock_mat.albedo_color = Color(0.34, 0.34, 0.37)
	var tree_mat := StandardMaterial3D.new()
	tree_mat.albedo_color = Color(0.2, 0.34, 0.18)
	var trunk_mat := StandardMaterial3D.new()
	trunk_mat.albedo_color = Color(0.3, 0.22, 0.15)
	var grass_mat := StandardMaterial3D.new()
	grass_mat.albedo_color = Color(0.28, 0.45, 0.2)
	var rock_mesh := CylinderMesh.new()
	rock_mesh.top_radius = 0.0
	rock_mesh.bottom_radius = 0.55
	rock_mesh.height = 0.8
	var rock_shape := CylinderShape3D.new()
	rock_shape.radius = 0.5
	rock_shape.height = 0.8
	var tree_top := CylinderMesh.new()
	tree_top.top_radius = 0.0
	tree_top.bottom_radius = 0.75
	tree_top.height = 1.6
	var tree_trunk := CylinderMesh.new()
	tree_trunk.top_radius = 0.09
	tree_trunk.bottom_radius = 0.12
	tree_trunk.height = 0.9
	var tree_shape := CylinderShape3D.new()
	tree_shape.radius = 0.16
	tree_shape.height = 2.0
	var grass_mesh := CylinderMesh.new()
	grass_mesh.top_radius = 0.0
	grass_mesh.bottom_radius = 0.09
	grass_mesh.height = 0.22

	# Área ocupada: centro (caminho), platô, pontos de inimigos e spawn.
	var occupied := [
		Vector2(0, 0), Vector2(-13, -13), Vector2(0, -2), Vector2(-2, 3),
		Vector2(4, -4), Vector2(0, 8), Vector2(200, 200),
	]
	var tries: int = 0
	var placed_rocks := 0
	while placed_rocks < 10 and tries < 200:
		tries += 1
		var p := Vector2(rng.randf_range(-25, 25), rng.randf_range(-25, 25))
		if p.distance_to(Vector2(-13, -13)) < 7.0:
			continue
		var blocked := false
		for o in occupied:
			if p.distance_to(o) < 5.5:
				blocked = true
				break
		if blocked:
			continue
		occupied.append(p)
		var rock := MeshInstance3D.new()
		rock.mesh = rock_mesh
		rock.material_override = rock_mat
		rock.position = Vector3(p.x, 0.4, p.y)
		rock.rotation.y = rng.randf_range(0, TAU)
		rock.scale = Vector3.ONE * rng.randf_range(0.8, 1.6)
		container.add_child(rock)
		var rock_body := StaticBody3D.new()
		rock_body.position = rock.position
		rock_body.rotation.y = rock.rotation.y
		container.add_child(rock_body)
		var shape := CollisionShape3D.new()
		shape.shape = rock_shape
		rock_body.add_child(shape)
		placed_rocks += 1

	tries = 0
	var placed_trees := 0
	while placed_trees < 14 and tries < 300:
		tries += 1
		var p := Vector2(rng.randf_range(-25, 25), rng.randf_range(-25, 25))
		if p.distance_to(Vector2(-13, -13)) < 7.0:
			continue
		var blocked := false
		for o in occupied:
			if p.distance_to(o) < 5.0:
				blocked = true
				break
		if blocked:
			continue
		occupied.append(p)
		var tree := Node3D.new()
		tree.position = Vector3(p.x, 0, p.y)
		container.add_child(tree)
		var trunk := MeshInstance3D.new()
		trunk.mesh = tree_trunk
		trunk.material_override = trunk_mat
		trunk.position = Vector3(0, 0.45, 0)
		tree.add_child(trunk)
		var top := MeshInstance3D.new()
		top.mesh = tree_top
		top.material_override = tree_mat
		top.position = Vector3(0, 1.5, 0)
		tree.add_child(top)
		var tree_body := StaticBody3D.new()
		tree_body.position = tree.position
		container.add_child(tree_body)
		var shape := CollisionShape3D.new()
		shape.shape = tree_shape
		shape.position = Vector3(0, 1.0, 0)
		tree_body.add_child(shape)
		placed_trees += 1

	tries = 0
	var placed_grass := 0
	while placed_grass < 26 and tries < 400:
		tries += 1
		var p := Vector2(rng.randf_range(-26, 26), rng.randf_range(-26, 26))
		var blocked := false
		for o in occupied:
			if p.distance_to(o) < 3.0:
				blocked = true
				break
		if blocked:
			continue
		occupied.append(p)
		var tuft := MeshInstance3D.new()
		tuft.mesh = grass_mesh
		tuft.material_override = grass_mat
		tuft.position = Vector3(p.x, 0.11, p.y)
		container.add_child(tuft)
		placed_grass += 1

	# Caminho de terra ligando o spawn ao campo de combate.
	var path := MeshInstance3D.new()
	var path_mesh := BoxMesh.new()
	path_mesh.size = Vector3(3, 0.05, 22)
	path.mesh = path_mesh
	var path_mat := StandardMaterial3D.new()
	path_mat.albedo_color = Color(0.42, 0.34, 0.24)
	path.material_override = path_mat
	path.position = Vector3(0, 0.03, 2)
	container.add_child(path)


func _on_player_died() -> void:
	await get_tree().create_timer(CombatDefaults.RESPAWN_DELAY).timeout
	if is_instance_valid(player):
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
		"world": {"enemies_defeated": enemies_defeated},
	}


func _apply_pending_load() -> void:
	if SaveManager.pending_load.is_empty():
		return
	var data := SaveManager.pending_load
	player.load_save_data(data.get("player", {}))
	var world: Variant = data.get("world", {})
	if typeof(world) == TYPE_DICTIONARY:
		enemies_defeated = maxi(int(world.get("enemies_defeated", 0)), 0)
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
		"location": "Domínio de Kirigakure — arena de teste",
		"progress": "%d inimigos derrotados" % enemies_defeated,
		"items": player.inventory.total_items(),
		"enemies_defeated": enemies_defeated,
	}


func _open_summary() -> void:
	summary_ui.open(_summary_data())


func _format_playtime(seconds: float) -> String:
	var total := int(seconds)
	return "%02d:%02d" % [total / 3600, (total / 60) % 60]
