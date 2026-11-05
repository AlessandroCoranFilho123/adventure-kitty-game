extends Node2D

## Arena de teste do protótipo (SCOPE.md 4.2 — ambiente de validação de combate).

@export var room_half_size: Vector2 = Vector2(480.0, 270.0)

@onready var player: Player = $Player
@onready var hud: CanvasLayer = $HUD


func _ready() -> void:
	hud.setup(player)
	_setup_camera_limits()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy is TestEnemy:
			(enemy as TestEnemy).set_player(player)
			(enemy as TestEnemy).combat_message.connect(hud.show_message)
	print("[arena] Protótipo carregado. Neko em ", player.global_position)


func _setup_camera_limits() -> void:
	var camera: Camera2D = player.camera
	camera.limit_left = int(-room_half_size.x)
	camera.limit_top = int(-room_half_size.y)
	camera.limit_right = int(room_half_size.x)
	camera.limit_bottom = int(room_half_size.y)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://scenes/main/main_menu.tscn")
