extends CanvasLayer

## HUD provisória do protótipo 3D. Vida em corações com metades (O5):
## cada coração é desenhado como dois retângulos (meios), em grade
## reconstruída a cada mudança. Postura permanece em barra (máxima 60 — O5).
## Contador de Kibble no canto inferior direito (G23), com o ícone oficial.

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
var _kibble_label: Label


func _ready() -> void:
	# Tipografia da HUD (AK-043): Nunito nas mensagens e no contador.
	_hearts_root = Control.new()
	_hearts_root.name = "Hearts"
	_hearts_root.position = Vector2(8, 8)
	_hearts_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hearts_root)
	_build_kibble_counter()
	message_label.add_theme_font_override("font", UiTheme.get_body_font())


## Contador de Kibble no canto inferior direito (G23): ícone + quantidade.
func _build_kibble_counter() -> void:
	var root := Control.new()
	root.name = "KibbleCounter"
	root.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	root.anchor_left = 1.0
	root.anchor_right = 1.0
	root.anchor_top = 1.0
	root.anchor_bottom = 1.0
	root.offset_left = -110
	root.offset_right = -10
	root.offset_top = -42
	root.offset_bottom = -10
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# Fundo discreto para legibilidade sobre o cenário.
	var backing := ColorRect.new()
	backing.set_anchors_preset(Control.PRESET_FULL_RECT)
	backing.color = Color(0, 0, 0, 0.45)
	backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(backing)

	var icon := TextureRect.new()
	icon.texture = load(UiTheme.TEX_KIBBLE)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.position = Vector2(8, 4)
	icon.size = Vector2(24, 24)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(icon)

	_kibble_label = Label.new()
	_kibble_label.name = "KibbleAmount"
	_kibble_label.text = "0"
	_kibble_label.add_theme_font_override("font", UiTheme.get_body_font())
	_kibble_label.add_theme_font_size_override("font_size", 16)
	_kibble_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.75))
	_kibble_label.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.02, 0.9))
	_kibble_label.add_theme_constant_override("outline_size", 4)
	_kibble_label.position = Vector2(38, 5)
	_kibble_label.size = Vector2(58, 24)
	_kibble_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_kibble_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_kibble_label)


func setup(player: Player3D) -> void:
	player.health.health_changed.connect(_on_health_changed)
	player.posture.posture_changed.connect(_on_posture_changed)
	player.combat_message.connect(show_message)
	player.player_died.connect(_on_player_died)
	player.kibble_changed.connect(_on_kibble_changed)
	_on_health_changed(player.health.current_health, player.health.max_health)
	_on_posture_changed(player.posture.current_posture, player.posture.max_posture)
	_on_kibble_changed(player.kibble_total)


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


func _on_kibble_changed(amount: float) -> void:
	_kibble_label.text = str(int(amount))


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
