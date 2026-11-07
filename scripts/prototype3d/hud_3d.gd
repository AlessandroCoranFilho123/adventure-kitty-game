extends CanvasLayer

## HUD provisória do protótipo 3D. Vida em corações com metades (O5):
## cada coração é desenhado como dois retângulos (meios), em grade
## reconstruída a cada mudança. Postura permanece em barra (máxima 60 — O5).

const BAR_MAX_WIDTH: float = 206.0
const MESSAGE_DURATION: float = 0.9
const HALF_SIZE := Vector2(7, 14)
const HEART_GAP: float = 2.0
const HEART_FILLED := Color(0.85, 0.25, 0.25)
const HEART_EMPTY := Color(0.16, 0.16, 0.16, 0.8)

@onready var posture_fill: ColorRect = $PostureFill
@onready var message_label: Label = $MessageLabel

var _message_tween: Tween
var _hearts_root: Control


func _ready() -> void:
	_hearts_root = Control.new()
	_hearts_root.name = "Hearts"
	_hearts_root.position = Vector2(8, 8)
	_hearts_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hearts_root)


func setup(player: Player3D) -> void:
	player.health.health_changed.connect(_on_health_changed)
	player.posture.posture_changed.connect(_on_posture_changed)
	player.combat_message.connect(show_message)
	player.player_died.connect(_on_player_died)
	_on_health_changed(player.health.current_health, player.health.max_health)
	_on_posture_changed(player.posture.current_posture, player.posture.max_posture)


## Reconstrói a grade de corações (O5): a vida é medida em meios-corações;
## coração cheio = 2 metades vermelhas; coração vazio = metades escuras.
func _on_health_changed(current: float, maximum: float) -> void:
	for child in _hearts_root.get_children():
		child.queue_free()
	var total_hearts := int(round(maximum / 2.0))
	var filled_halves := int(floor(current))
	for i in total_hearts:
		for half in 2:
			var rect := ColorRect.new()
			rect.size = HALF_SIZE
			rect.position = Vector2(
				i * (HALF_SIZE.x * 2.0 + HEART_GAP) + half * HALF_SIZE.x, 0)
			rect.color = HEART_FILLED if i * 2 + half < filled_halves else HEART_EMPTY
			rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_hearts_root.add_child(rect)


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
