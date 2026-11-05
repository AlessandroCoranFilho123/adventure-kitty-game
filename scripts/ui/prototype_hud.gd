extends CanvasLayer

## HUD provisória do protótipo (UI_UX.md seção 4 — layout não definitivo).
## Mostra vida, postura de Neko e mensagens contextuais de combate.

const BAR_MAX_WIDTH: float = 206.0
const MESSAGE_DURATION: float = 0.9

@onready var health_fill: ColorRect = $HealthFill
@onready var posture_fill: ColorRect = $PostureFill
@onready var message_label: Label = $MessageLabel

var _message_tween: Tween


func setup(player: Player) -> void:
	player.health.health_changed.connect(_on_health_changed)
	player.posture.posture_changed.connect(_on_posture_changed)
	player.combat_message.connect(show_message)
	player.player_died.connect(_on_player_died)
	_on_health_changed(player.health.current_health, player.health.max_health)
	_on_posture_changed(player.posture.current_posture, player.posture.max_posture)


func _on_health_changed(current: float, maximum: float) -> void:
	var ratio := current / maxf(maximum, 0.001)
	health_fill.size = Vector2(BAR_MAX_WIDTH * ratio, health_fill.size.y)


func _on_posture_changed(current: float, maximum: float) -> void:
	var ratio := current / maxf(maximum, 0.001)
	posture_fill.size = Vector2(BAR_MAX_WIDTH * ratio, posture_fill.size.y)
	# Barra fica vermelha quando a postura está perto da quebra.
	posture_fill.color = Color(0.9, 0.3, 0.2) if ratio > 0.7 else Color(0.9, 0.75, 0.25)


func show_message(message: String) -> void:
	message_label.text = message
	message_label.modulate = Color.WHITE
	if _message_tween != null and _message_tween.is_valid():
		_message_tween.kill()
	_message_tween = create_tween()
	_message_tween.tween_interval(MESSAGE_DURATION)
	_message_tween.tween_property(message_label, "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.25)


func _on_player_died() -> void:
	message_label.text = "Neko caiu..."
	message_label.modulate = Color(1.0, 0.4, 0.4)
