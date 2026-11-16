extends CanvasLayer

## HUD do protótipo 3D. Vida em corações com sprites (O5): cheio, meio
## (metade esquerda preenchida) e vazio — uma instância por estado, em
## escala uniforme 0,5 (32→16 px) para caber até 20 corações.
## Hotbars (spec de integração 10/11/2026): moldura e ícone do item são
## elementos independentes, canto superior direito. Contador de Crunchies
## (nomenclatura oficial — D14) no canto inferior direito, ícone + número
## dinâmico. Postura permanece em barra: nenhum sprite de postura foi
## fornecido (dependência registrada na especificação de integração).

const BAR_MAX_WIDTH: float = 206.0
const MESSAGE_DURATION: float = 0.9
const HEART_SIZE := Vector2(16, 16)  # sprite 32 px em escala 0,5 (pixel art)
const HEART_GAP: float = 2.0

@onready var posture_fill: ColorRect = $PostureFill
@onready var message_label: Label = $MessageLabel

var _message_tween: Tween
var _hearts_root: Control
var _crunchies_label: Label
var minimap: Control
var _map_overlay: MinimapMapOverlay
var _event_sfx: EventSfx
var _game_over_active: bool = false
var _banner_label: Label
var _banner_tween: Tween


func _ready() -> void:
	_hearts_root = Control.new()
	_hearts_root.name = "Hearts"
	_hearts_root.position = Vector2(8, 8)
	_hearts_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_event_sfx = EventSfx.new()
	add_child(_event_sfx)
	add_child(_hearts_root)
	_build_hotbars()
	_build_crunchies_counter()
	_build_minimap()
	_build_item_banner()


## Banner de item encontrado (criador, 15/11/2026): nome do item em destaque
## (ex.: "Espada Comum Encontrada") no topo da tela, com fade.
func _build_item_banner() -> void:
	_banner_label = UiTheme.make_title("", 26)
	_banner_label.name = "ItemBanner"
	_banner_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_banner_label.anchor_left = 0.5
	_banner_label.anchor_right = 0.5
	_banner_label.anchor_top = 0.0
	_banner_label.offset_left = -220.0
	_banner_label.offset_right = 220.0
	_banner_label.offset_top = 54.0
	_banner_label.offset_bottom = 92.0
	_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_label.add_theme_color_override("font_color", Color(0.95, 0.88, 0.6))
	_banner_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	_banner_label.add_theme_constant_override("shadow_offset_y", 2)
	_banner_label.modulate.a = 0.0
	_banner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_banner_label)


## Exibe "«item» Encontrada" com fade in/out; chama `callback` ao terminar
## (usado para abrir o tutorial após o banner da espada).
func show_item_banner(text: String, callback: Callable = Callable()) -> void:
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_label.text = text
	_banner_tween = create_tween()
	_banner_tween.tween_property(_banner_label, "modulate:a", 1.0, 0.4)
	_banner_tween.tween_interval(1.6)
	_banner_tween.tween_property(_banner_label, "modulate:a", 0.0, 0.4)
	if callback.is_valid():
		_banner_tween.tween_callback(callback)


func setup(player: Player3D) -> void:
	player.health.health_changed.connect(_on_health_changed)
	player.posture.posture_changed.connect(_on_posture_changed)
	player.combat_message.connect(show_message)
	player.player_died.connect(_on_player_died)
	player.crunchies_changed.connect(_on_crunchies_changed)
	_on_health_changed(player.health.current_health, player.health.max_health)
	_on_posture_changed(player.posture.current_posture, player.posture.max_posture)
	_on_crunchies_changed(player.crunchies_total)


## Minimapa (ui_map_locked.png) no canto inferior esquerdo — pergaminho
## base 512×512 em escala uniforme 4:1 (128 px). O conteúdo descoberto
## (G28) será desenhado sobre ele quando o sistema de mapa existir.
func _build_minimap() -> void:
	minimap = Control.new()
	minimap.name = "MinimapDisplay"
	minimap.anchor_top = 1.0
	minimap.anchor_bottom = 1.0
	minimap.offset_left = 6.0
	minimap.offset_right = 134.0
	minimap.offset_top = -134.0
	minimap.offset_bottom = -6.0
	minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(minimap)
	var frame := TextureRect.new()
	frame.name = "MapFrame"
	frame.texture = load(UiTheme.TEX_MAP_LOCKED)
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_SCALE
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	minimap.add_child(frame)


## Desbloqueio do mapa no minimapa (G36 — criador, 16/11/2026): a primeira
## interação com o banco de descanso libera a vista 2D de topo com o ponto
## laranja de Neko sobre o pergaminho. Estado de sessão (persistência:
## lacuna G30 — mapa).
func unlock_minimap(player: Player3D) -> void:
	if _map_overlay != null:
		return
	_map_overlay = MinimapMapOverlay.new()
	_map_overlay.name = "MapOverlay"
	_map_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map_overlay.tracked_player = player
	_map_overlay.visible = false
	minimap.add_child(_map_overlay)


## D6/G29: M/dpad↑ alterna a exibição do minimapa.
func toggle_minimap() -> void:
	minimap.visible = not minimap.visible


func _build_hotbars() -> void:
	# Especificação §4.1: moldura e ícone são elementos independentes.
	# Secundária (80) na borda direita; principal (96) à sua esquerda.
	var secondary := Control.new()
	secondary.name = "SecondaryHotbar"
	secondary.anchor_left = 1.0
	secondary.anchor_right = 1.0
	secondary.offset_left = -86.0
	secondary.offset_right = -6.0
	secondary.offset_top = 6.0
	secondary.offset_bottom = 86.0
	secondary.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(secondary)
	_add_frame_with_icon(secondary, UiTheme.TEX_HOTBAR_SECONDARY, UiTheme.TEX_ITEM_BOW)

	var primary := Control.new()
	primary.name = "PrimaryHotbar"
	primary.anchor_left = 1.0
	primary.anchor_right = 1.0
	primary.offset_left = -186.0
	primary.offset_right = -90.0
	primary.offset_top = 6.0
	primary.offset_bottom = 102.0
	primary.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(primary)
	_add_frame_with_icon(primary, UiTheme.TEX_HOTBAR_PRIMARY, UiTheme.TEX_ITEM_SWORD)


func _add_frame_with_icon(parent: Control, frame_tex: String, icon_tex: String) -> void:
	var frame := TextureRect.new()
	frame.name = "Frame"
	frame.texture = load(frame_tex)
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_SCALE
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(frame)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(center)
	var icon := TextureRect.new()
	icon.name = "ItemIcon"
	icon.texture = load(icon_tex)
	icon.custom_minimum_size = Vector2(64, 64)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(icon)


func _build_crunchies_counter() -> void:
	var root := Control.new()
	root.name = "CrunchiesDisplay"
	root.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	root.anchor_left = 1.0
	root.anchor_right = 1.0
	root.anchor_top = 1.0
	root.anchor_bottom = 1.0
	root.offset_left = -118
	root.offset_right = -10
	root.offset_top = -46
	root.offset_bottom = -6
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var backing := ColorRect.new()
	backing.set_anchors_preset(Control.PRESET_FULL_RECT)
	backing.color = Color(0, 0, 0, 0.45)
	backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(backing)

	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.texture = load(UiTheme.TEX_CRUNCHIES)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.position = Vector2(4, 4)
	icon.size = Vector2(32, 32)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(icon)

	_crunchies_label = Label.new()
	_crunchies_label.name = "CrunchiesAmount"
	_crunchies_label.text = "0"
	_crunchies_label.add_theme_font_override("font", UiTheme.get_body_font())
	_crunchies_label.add_theme_font_size_override("font_size", 16)
	_crunchies_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.75))
	_crunchies_label.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.02, 0.9))
	_crunchies_label.add_theme_constant_override("outline_size", 4)
	_crunchies_label.position = Vector2(42, 8)
	_crunchies_label.size = Vector2(64, 24)
	_crunchies_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_crunchies_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_crunchies_label)


## Reconstrói a fileira de corações (O5): current/max em meios-corações;
## cheio (2 meios), meio (sprite próprio — metade esquerda preenchida) e
## vazio. Sem lógica de saúde aqui — apenas a leitura dos valores reais.
func _on_health_changed(current: float, maximum: float) -> void:
	for child in _hearts_root.get_children():
		child.queue_free()
	var total_hearts := int(round(maximum / 2.0))
	for i in total_hearts:
		var tex: String = UiTheme.TEX_HEART_EMPTY
		if current >= i * 2 + 2.0:
			tex = UiTheme.TEX_HEART_FULL
		elif current >= i * 2 + 1.0:
			tex = UiTheme.TEX_HEART_HALF
		var heart := TextureRect.new()
		heart.name = "Heart%d" % i
		heart.texture = load(tex)
		heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart.stretch_mode = TextureRect.STRETCH_SCALE
		heart.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		heart.size = HEART_SIZE
		heart.position = Vector2(i * (HEART_SIZE.x + HEART_GAP), 0)
		heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hearts_root.add_child(heart)


func _on_crunchies_changed(amount: float) -> void:
	_crunchies_label.text = str(int(amount))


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


## Spec 10/11/2026 (3.2): a morte tem apresentação própria — overlay
## escuro animado com "Fim de Jogo" centralizado e áudio de game over.
## O texto "Neko caiu..." foi removido.
func _on_player_died() -> void:
	if _game_over_active:
		return
	_game_over_active = true
	_event_sfx.play(load("res://assets/audio/sfx/events/game_over.mp3"))
	var overlay := ColorRect.new()
	overlay.name = "GameOver"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.02, 0.01, 0.02, 0.0)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	var label := Label.new()
	label.name = "GameOverLabel"
	label.text = "Fim de Jogo"
	label.add_theme_font_override("font", UiTheme.get_title_font())
	label.add_theme_font_size_override("font_size", 44)
	label.add_theme_color_override("font_color", Color(0.85, 0.22, 0.18))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	label.add_theme_constant_override("outline_size", 8)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.modulate.a = 0.0
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(label)
	var tween := create_tween()
	tween.tween_property(overlay, "color:a", 0.82, 0.6)
	tween.parallel().tween_property(label, "modulate:a", 1.0, 0.9)


## Chamado pela arena quando Neko renasce: dissolve a apresentação.
func dismiss_game_over() -> void:
	if not _game_over_active:
		return
	_game_over_active = false
	var overlay := get_node_or_null("GameOver")
	if overlay != null:
		var tween := create_tween()
		tween.tween_property(overlay, "color:a", 0.0, 0.4)
		tween.tween_callback(overlay.queue_free)
