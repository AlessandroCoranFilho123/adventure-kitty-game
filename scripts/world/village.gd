extends Node2D

## Aldeia inicial do Reino 1 (temática Japão — decisão do criador, 04/11/2026).
## Spawn da campanha: Neko nasce no torii, com NPCs e inimigos no campo além
## das cercas. Responsável por respawn, pausa e coleta de dados de save.

@export var room_half_size: Vector2 = Vector2(400.0, 260.0)

@onready var player: Player = $Player
@onready var hud: CanvasLayer = $HUD
@onready var pause_menu: CanvasLayer = $PauseMenu
@onready var tutorial: TutorialCarousel = $Tutorial
@onready var spawn_point: Marker2D = $PlayerSpawn


func _ready() -> void:
	hud.setup(player)
	_setup_camera_limits()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy is TestEnemy:
			(enemy as TestEnemy).set_player(player)
			(enemy as TestEnemy).combat_message.connect(hud.show_message)
	player.player_died.connect(_on_player_died)
	var is_new_game := SaveManager.pending_load.is_empty()
	_apply_pending_load()
	if is_new_game:
		# Jogo novo: tutorial carrossel (pulável). Loads de save não repetem.
		tutorial.open()
	print("[village] Aldeia do Reino 1 carregada. Neko em ", player.global_position)


func _apply_pending_load() -> void:
	if SaveManager.pending_load.is_empty():
		return
	var player_data: Dictionary = SaveManager.pending_load.get("player", {})
	player.global_position = Vector2(
		float(player_data.get("x", 0.0)), float(player_data.get("y", 0.0)))
	player.health.current_health = clampf(
		float(player_data.get("health", player.health.max_health)),
		1.0, player.health.max_health)
	SaveManager.pending_load = {}
	hud.show_message("Jogo carregado")


func _setup_camera_limits() -> void:
	var camera: Camera2D = player.camera
	camera.limit_left = int(-room_half_size.x)
	camera.limit_top = int(-room_half_size.y)
	camera.limit_right = int(room_half_size.x)
	camera.limit_bottom = int(room_half_size.y)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		pause_menu.open()
		get_viewport().set_input_as_handled()


func _on_player_died() -> void:
	await get_tree().create_timer(CombatDefaults.RESPAWN_DELAY).timeout
	if is_instance_valid(player):
		player.respawn(spawn_point.global_position)


## Dados persistidos pelo menu de pausa (SaveManager).
func collect_save_data() -> Dictionary:
	return {
		"location": "Aldeia (Reino 1)",
		"player": {
			"x": player.global_position.x,
			"y": player.global_position.y,
			"health": player.health.current_health,
		},
	}
