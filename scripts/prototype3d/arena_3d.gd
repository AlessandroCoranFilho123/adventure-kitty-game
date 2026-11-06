extends Node3D

## Arena de teste 3D do protótipo (ADR-012) — ambiente de validação da
## fundação third-person: movimento, câmera, lock-on e combate.
## Responsável por wiring local (inimigos/HUD/câmera), captura do mouse e
## respawn simples após morte.

const SPAWN_POSITION := Vector3(0.0, 0.5, 8.0)

@onready var player: Player3D = $Player
@onready var hud: CanvasLayer = $HUD


func _ready() -> void:
	hud.setup(player)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy is Enemy3D:
			(enemy as Enemy3D).set_player(player)
			(enemy as Enemy3D).combat_message.connect(hud.show_message)
	player.player_died.connect(_on_player_died)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	print("[arena3d] Protótipo 3D carregado. Neko em ", player.global_position)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		# ESC alterna captura do mouse (sem menu de pausa no protótipo 3D).
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if \
				Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.is_pressed() \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_player_died() -> void:
	await get_tree().create_timer(CombatDefaults.RESPAWN_DELAY).timeout
	if is_instance_valid(player):
		player.respawn(SPAWN_POSITION)
