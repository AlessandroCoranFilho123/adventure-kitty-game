extends CanvasLayer

## HUD do protótipo 3D. Layout superior (spec do criador, 06/12/2026):
## indicador circular de NÍVEL (XpIndicator — 82×82, canto superior
## esquerdo); à sua direita, na metade superior, a vida em corações com
## sprites (O5) do criador (revisão pixel art 04/12/2026 + sprite de
## rachadura) — cheio, meio (metade esquerda) e vazio — HeartSlot/HeartsRow
## (scripts/ui3d/), com transição animada de dano no coração afetado;
## na metade inferior, o contador de CRUNCHIES (ícone + número, sem fundo)
## com "+N" flutuante a cada coleta. O máximo de corações é dinâmico
## (5→20, Q5) e a fileira cresce para a direita.
## Hotbar secundária (arco, canto superior direito). A hotbar principal
## (espada) foi REMOVIDA (06/12/2026) — a espada é visível no modelo de
## Neko; o inventário ganhará um seletor de equipados (spec pendente).
## Hotbars restantes: moldura e ícone do item são elementos independentes.
## Contador de Crunchies (nomenclatura oficial — D14) fica abaixo do círculo
## de nível, à direita dele. Postura permanece em barra: nenhum sprite de
## postura foi fornecido (dependência registrada na especificação de
## integração).

const MESSAGE_DURATION: float = 0.9
## Layout do topo-esquerdo (06/12/2026): o círculo de nível (14,14, 82×82)
## ancora a composição; corações na metade superior à direita dele;
## Crunchies na metade inferior.
const XP_ORIGIN := Vector2(14, 14)
const HEARTS_ORIGIN := Vector2(104, 26)
const CRUNCHIES_ORIGIN := Vector2(104, 60)
const POSTURE_ORIGIN := Vector2(14, 104)
const BREAK_LABEL_ORIGIN := Vector2(16, 124)
const CURE_GAP := 8.0
## "+N" flutuante sob o contador de Crunchies (06/12/2026): quanto coletado
## por vez, por quanto tempo e quão opaco.
const CRUNCHIES_POPUP_SECONDS: float = 1.5
const CRUNCHIES_POPUP_ALPHA: float = 0.8

## G41 — paleta das barras de postura (spec do criador, 21/11/2026).
const POSTURE_NEKO_TRACK := Color("1a1513")
const POSTURE_NEKO_FRAME := Color("c4924a")
const POSTURE_NEKO_FILL_A := Color("d97724")
const POSTURE_NEKO_FILL_B := Color("f5a642")
const POSTURE_NEKO_TEXT := Color("e8c58c")
const POSTURE_ENEMY_TRACK := Color("151211")
const POSTURE_ENEMY_FRAME := Color("2e2623")
const POSTURE_ENEMY_FILL_A := Color("c23b22")
const POSTURE_ENEMY_FILL_B := Color("e05338")
const POSTURE_ALERT := Color("ff4a36")
const POSTURE_BREAK_FLASH := Color("ffd452")
## Limiar de alerta (spec: >75% da postura) — PROVISÓRIO PR10.
const POSTURE_ALERT_THRESHOLD := 0.75

@onready var message_label: Label = $MessageLabel

var _message_tween: Tween
## G46 item 1 — banner de OBJETIVO (topo da tela, some após 2 s).
var _objective_panel: PanelContainer
var _objective_tween: Tween
var _hearts_row: HeartsRow
var _xp_indicator: XpIndicator
var _posture_frame: Panel
var _posture_fill: TextureProgressBar
var _posture_alert: ColorRect
var _break_label: Label
var _alert_tween: Tween
var _enemy_bar: Control
var _enemy_posture: TextureProgressBar
var _enemy_health: TextureProgressBar
var _enemy_bound_target: Node3D
var player: Player3D
var _crunchies_label: Label
var _crunchies_popup: Label
var _crunchies_popup_tween: Tween
## Baseline do último valor lido — delta > 0 dispara o "+N" flutuante.
var _crunchies_shown: float = -1.0
var _event_sfx: EventSfx
var _game_over_active: bool = false
var _banner_label: Label
var _banner_tween: Tween
var _cure_display: Control
var _cure_charges_label: Label


func _ready() -> void:
	_hearts_row = HeartsRow.new()
	_hearts_row.name = "Hearts"
	_hearts_row.position = HEARTS_ORIGIN
	_event_sfx = EventSfx.new()
	add_child(_event_sfx)
	add_child(_hearts_row)
	_xp_indicator = XpIndicator.new()
	_xp_indicator.name = "XpIndicator"
	_xp_indicator.position = XP_ORIGIN
	add_child(_xp_indicator)
	_build_posture_bar()
	_build_cure_display()
	_build_enemy_posture_bar()
	_build_hotbars()
	_build_crunchies_counter()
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
	self.player = player
	player.health.health_changed.connect(_on_health_changed)
	player.posture.posture_changed.connect(_on_posture_changed)
	player.posture.posture_broken.connect(_on_player_posture_broken)
	player.combat_message.connect(show_message)
	player.player_died.connect(_on_player_died)
	player.crunchies_changed.connect(_on_crunchies_changed)
	player.cure_changed.connect(_on_cure_changed)
	_xp_indicator.bind_player(player)
	_on_health_changed(player.health.current_health, player.health.max_health)
	_on_posture_changed(player.posture.current_posture, player.posture.max_posture)
	_on_cure_changed(player.cure_charges)
	_on_crunchies_changed(player.crunchies_total)


## G41 — barra de postura de Neko (sob o bloco círculo+corações): calha escura com
## marcas a cada 10 pontos, fill âmbar (gradiente), moldura bronze; alerta
## >75% (matiz + pulsação) e quebra com flash + shake (posture_broken).
## Sem texto numérico (criador, 21/11/2026).
func _build_posture_bar() -> void:
	_posture_frame = Panel.new()
	_posture_frame.name = "PostureBar"
	_posture_frame.position = POSTURE_ORIGIN
	_posture_frame.size = Vector2(210, 14)
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = POSTURE_NEKO_TRACK
	frame_style.border_color = POSTURE_NEKO_FRAME
	frame_style.set_border_width_all(2)
	frame_style.set_corner_radius_all(2)
	_posture_frame.add_theme_stylebox_override("panel", frame_style)
	_posture_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_posture_frame)

	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([POSTURE_NEKO_FILL_A, POSTURE_NEKO_FILL_B])
	gradient.offsets = PackedFloat32Array([0.0, 1.0])
	var grad_tex := GradientTexture2D.new()
	grad_tex.gradient = gradient
	grad_tex.fill_from = Vector2(0, 0)
	grad_tex.fill_to = Vector2(1, 0)
	grad_tex.width = 128
	grad_tex.height = 8

	_posture_fill = TextureProgressBar.new()
	_posture_fill.name = "PostureFill"
	_posture_fill.texture_progress = grad_tex
	_posture_fill.min_value = 0
	_posture_fill.max_value = 60
	_posture_fill.value = 0
	_posture_fill.position = Vector2(3, 3)
	_posture_fill.size = Vector2(204, 8)
	_posture_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_posture_frame.add_child(_posture_fill)

	# Marcas de escala a cada 10 pontos (5 divisórias internas).
	for i in range(1, 6):
		var tick := ColorRect.new()
		tick.color = Color(0, 0, 0, 0.45)
		tick.position = Vector2(204.0 * (i * 10.0 / 60.0), 0)
		tick.size = Vector2(1, 8)
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_posture_fill.add_child(tick)

	# Overlay do alerta (>75%): matiz vermelha + pulsação senoidal.
	_posture_alert = ColorRect.new()
	_posture_alert.color = POSTURE_ALERT
	_posture_alert.set_anchors_preset(Control.PRESET_FULL_RECT)
	_posture_alert.modulate.a = 0.0
	_posture_alert.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_posture_fill.add_child(_posture_alert)

	_break_label = Label.new()
	_break_label.name = "PostureBreakLabel"
	_break_label.text = "QUEBRA DE POSTURA!"
	_break_label.add_theme_font_override("font", UiTheme.get_body_font())
	_break_label.add_theme_font_size_override("font_size", 11)
	_break_label.add_theme_color_override("font_color", POSTURE_BREAK_FLASH)
	_break_label.add_theme_color_override("font_outline_color",
			Color(0, 0, 0, 0.9))
	_break_label.add_theme_constant_override("outline_size", 4)
	_break_label.position = BREAK_LABEL_ORIGIN
	_break_label.size = Vector2(200, 14)
	_break_label.modulate.a = 0.0
	_break_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_break_label)


## G41 — barra do inimigo em screen-space: aparece SOMENTE no lock-on,
## abaixo do nome do alvo (os nomes ainda não existem — catálogo OPEN),
## sem números; sub-barra de vida (spec §A.2 HealthBar_Sub).
func _build_enemy_posture_bar() -> void:
	_enemy_bar = Control.new()
	_enemy_bar.name = "EnemyPostureBar"
	_enemy_bar.size = Vector2(150, 16)
	_enemy_bar.visible = false
	_enemy_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = POSTURE_ENEMY_TRACK
	style.border_color = POSTURE_ENEMY_FRAME
	style.set_border_width_all(2)
	style.set_corner_radius_all(2)
	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_enemy_bar.add_child(panel)

	var posture_gradient := Gradient.new()
	posture_gradient.colors = PackedColorArray([
		POSTURE_ENEMY_FILL_A, POSTURE_ENEMY_FILL_B,
	])
	posture_gradient.offsets = PackedFloat32Array([0.0, 1.0])
	var posture_tex := GradientTexture2D.new()
	posture_tex.gradient = posture_gradient
	posture_tex.fill_from = Vector2(0, 0)
	posture_tex.fill_to = Vector2(1, 0)
	posture_tex.width = 128
	posture_tex.height = 6

	_enemy_posture = TextureProgressBar.new()
	_enemy_posture.name = "EnemyPostureFill"
	_enemy_posture.texture_progress = posture_tex
	_enemy_posture.min_value = 0
	_enemy_posture.max_value = 40
	_enemy_posture.value = 0
	_enemy_posture.position = Vector2(3, 3)
	_enemy_posture.size = Vector2(144, 6)
	_enemy_posture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_enemy_bar.add_child(_enemy_posture)

	var health_gradient := Gradient.new()
	health_gradient.colors = PackedColorArray([
		Color(0.62, 0.62, 0.62), Color(0.85, 0.85, 0.85),
	])
	health_gradient.offsets = PackedFloat32Array([0.0, 1.0])
	var health_tex := GradientTexture2D.new()
	health_tex.gradient = health_gradient
	health_tex.fill_from = Vector2(0, 0)
	health_tex.fill_to = Vector2(1, 0)
	health_tex.width = 128
	health_tex.height = 4

	_enemy_health = TextureProgressBar.new()
	_enemy_health.name = "EnemyHealthFill"
	_enemy_health.texture_progress = health_tex
	_enemy_health.min_value = 0
	_enemy_health.max_value = 30
	_enemy_health.value = 30
	_enemy_health.position = Vector2(3, 11)
	_enemy_health.size = Vector2(144, 3)
	_enemy_health.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_enemy_bar.add_child(_enemy_health)
	add_child(_enemy_bar)


func _process(_delta: float) -> void:
	_update_enemy_posture_bar()


## Posiciona/atualiza a barra do inimigo travado (G41): unproject do alvo
## (+2,2 m acima), visível só no lock-on; oculta as barras billboard do
## alvo travado (a barra de tela as substitui) e restaura ao soltar.
func _update_enemy_posture_bar() -> void:
	var target: Node3D = null
	if player != null and is_instance_valid(player) \
			and player.lock_on.has_target():
		target = player.lock_on.target
	var valid := target != null and is_instance_valid(target) \
			and target is Enemy3D
	if not valid:
		if _enemy_bound_target != null:
			_set_target_bars_visible(_enemy_bound_target, true)
			_unbind_target_signals(_enemy_bound_target)
			_enemy_bound_target = null
		_enemy_bar.visible = false
		return
	if _enemy_bound_target != target:
		if _enemy_bound_target != null and is_instance_valid(_enemy_bound_target):
			_set_target_bars_visible(_enemy_bound_target, true)
			_unbind_target_signals(_enemy_bound_target)
		_enemy_bound_target = target
		_set_target_bars_visible(target, false)
		_bind_target_signals(target)
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		_enemy_bar.visible = false
		return
	var screen := cam.unproject_position(
			target.global_position + Vector3(0, 2.3, 0))
	var viewport_size := get_viewport().get_visible_rect().size
	screen.x = clampf(screen.x - 75.0, 4.0, viewport_size.x - 154.0)
	screen.y = clampf(screen.y, 4.0, viewport_size.y - 40.0)
	_enemy_bar.position = screen
	_enemy_bar.visible = true


func _set_target_bars_visible(target: Node3D, shown: bool) -> void:
	var bars := target.get_node_or_null("Bars")
	if bars != null:
		bars.visible = shown


func _bind_target_signals(target: Node3D) -> void:
	var posture: PostureComponent = target.get("posture")
	var health: HealthComponent = target.get("health")
	if posture != null:
		posture.posture_changed.connect(_on_enemy_posture_changed)
		posture.posture_broken.connect(_on_enemy_posture_broken)
	if health != null:
		health.health_changed.connect(_on_enemy_health_changed)


func _unbind_target_signals(target: Node3D) -> void:
	var posture: PostureComponent = target.get("posture")
	var health: HealthComponent = target.get("health")
	if posture != null and posture.posture_changed.is_connected(
			_on_enemy_posture_changed):
		posture.posture_changed.disconnect(_on_enemy_posture_changed)
	if posture != null and posture.posture_broken.is_connected(
			_on_enemy_posture_broken):
		posture.posture_broken.disconnect(_on_enemy_posture_broken)
	if health != null and health.health_changed.is_connected(
			_on_enemy_health_changed):
		health.health_changed.disconnect(_on_enemy_health_changed)


func _on_enemy_posture_changed(current: float, maximum: float) -> void:
	_enemy_posture.max_value = maximum
	_enemy_posture.value = current


func _on_enemy_posture_broken() -> void:
	var tween := create_tween()
	tween.tween_property(_enemy_posture, "modulate",
			Color(1.6, 1.4, 1.0, 1.0), 0.08)
	tween.tween_property(_enemy_posture, "modulate", Color.WHITE, 0.08)


func _on_enemy_health_changed(current: float, maximum: float) -> void:
	_enemy_health.max_value = maximum
	_enemy_health.value = current


## Especificação 10/11/2026 (3.2) com a revisão de 06/12/2026: SOMENTE a
## hotbar secundária (arco, canto superior direito). A hotbar principal
## (espada) foi removida — Neko carrega a espada visível no modelo; o
## inventário ganhará um seletor de equipados (spec pendente do criador).
func _build_hotbars() -> void:
	# Especificação §4.1: moldura e ícone são elementos independentes.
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


## Contador de Crunchies (06/12/2026): canto inferior direito do bloco do
## círculo de nível, SEM fundo (o "backing" escuro foi removido). Ícone +
## número; "+N" flutuante aparece abaixo a cada coleta (1,5 s, alfa menor).
func _build_crunchies_counter() -> void:
	var root := Control.new()
	root.name = "CrunchiesDisplay"
	root.position = CRUNCHIES_ORIGIN
	root.size = Vector2(110, 30)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.texture = load(UiTheme.TEX_CRUNCHIES)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.position = Vector2(0, 1)
	icon.size = Vector2(28, 28)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(icon)

	_crunchies_label = Label.new()
	_crunchies_label.name = "CrunchiesAmount"
	_crunchies_label.text = "0"
	_crunchies_label.add_theme_font_override("font", UiTheme.get_body_font())
	_crunchies_label.add_theme_font_size_override("font_size", 17)
	_crunchies_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.75))
	_crunchies_label.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.02, 0.9))
	_crunchies_label.add_theme_constant_override("outline_size", 4)
	_crunchies_label.position = Vector2(34, 0)
	_crunchies_label.size = Vector2(74, 30)
	_crunchies_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_crunchies_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_crunchies_label)

	_crunchies_popup = Label.new()
	_crunchies_popup.name = "CrunchiesGainPopup"
	_crunchies_popup.text = "+0"
	_crunchies_popup.add_theme_font_override("font", UiTheme.get_body_font())
	_crunchies_popup.add_theme_font_size_override("font_size", 14)
	_crunchies_popup.add_theme_color_override("font_color", Color(1.0, 0.92, 0.75))
	_crunchies_popup.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.02, 0.85))
	_crunchies_popup.add_theme_constant_override("outline_size", 3)
	_crunchies_popup.position = Vector2(36, 28)
	_crunchies_popup.size = Vector2(74, 16)
	_crunchies_popup.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_crunchies_popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_crunchies_popup.modulate.a = 0.0
	root.add_child(_crunchies_popup)


## Distribui current/max em meios-corações pela fileira (HeartsRow): no
## dano, o coração afetado anima (tremor + rachadura). Sem lógica de
## saúde aqui - apenas a leitura dos valores reais.
func _on_health_changed(current: float, maximum: float) -> void:
	var total_hearts := int(round(maximum / 2.0))
	_hearts_row.update_units(int(floor(current)), total_hearts)
	_update_cure_display_position(total_hearts)


## Posiciona o display de cura na altura dos corações (à direita deles).
func _update_cure_display_position(total_hearts: int) -> void:
	if _cure_display == null:
		return
	var width := total_hearts * HeartsRow.HEART_SIZE.x + (total_hearts - 1) * HeartsRow.HEART_GAP
	_cure_display.position = Vector2(HEARTS_ORIGIN.x + width + CURE_GAP, HEARTS_ORIGIN.y - 2.0)


## Atualiza o contador e, se o saldo SUBIU, dispara o "+N" flutuante sob o
## contador (1,5 s, alfa menor — spec do criador, 06/12/2026). A primeira
## leitura (setup) apenas fixa a baseline, sem popup.
func _on_crunchies_changed(amount: float) -> void:
	var previous := _crunchies_shown
	_crunchies_shown = amount
	_crunchies_label.text = str(int(amount))
	if previous >= 0.0 and amount > previous:
		_show_crunchies_popup(int(amount - previous))


func _show_crunchies_popup(gained: int) -> void:
	if _crunchies_popup == null:
		return
	if _crunchies_popup_tween != null and _crunchies_popup_tween.is_valid():
		_crunchies_popup_tween.kill()
	_crunchies_popup.text = "+%d" % gained
	_crunchies_popup.position = Vector2(_crunchies_popup.position.x, 28.0)
	_crunchies_popup.modulate.a = CRUNCHIES_POPUP_ALPHA
	_crunchies_popup_tween = create_tween().set_parallel(true)
	_crunchies_popup_tween.tween_property(_crunchies_popup, "position:y", 40.0,
			CRUNCHIES_POPUP_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_crunchies_popup_tween.tween_property(_crunchies_popup, "modulate:a", 0.0,
			CRUNCHIES_POPUP_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


## G41/FASE 3: display da Pílula Curativa (ícone PLACEHOLDER refinado —
## cápsula procedural; o asset definitivo é do criador) + cargas restantes.
func _build_cure_display() -> void:
	var root := Control.new()
	root.name = "CureDisplay"
	root.size = Vector2(74, 20)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_cure_display = root
	_update_cure_display_position(
			int(round(CombatDefaults.PLAYER_MAX_HEALTH / 2.0)))
	var icon := TextureRect.new()
	icon.name = "PillIcon"
	icon.texture = load("res://assets/ui/hud/pill_placeholder.png")
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.position = Vector2(0, 0)
	icon.size = Vector2(18, 18)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(icon)
	_cure_charges_label = Label.new()
	_cure_charges_label.name = "CureCharges"
	_cure_charges_label.text = "x%d" % CombatDefaults.CURE_CHARGES_MAX
	_cure_charges_label.add_theme_font_override("font",
			UiTheme.get_body_font())
	_cure_charges_label.add_theme_font_size_override("font_size", 14)
	_cure_charges_label.add_theme_color_override("font_color",
			Color(0.55, 0.75, 0.45))
	_cure_charges_label.add_theme_color_override("font_outline_color",
			Color(0, 0, 0, 0.85))
	_cure_charges_label.add_theme_constant_override("outline_size", 3)
	_cure_charges_label.position = Vector2(22, 0)
	_cure_charges_label.size = Vector2(48, 18)
	_cure_charges_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_cure_charges_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_cure_charges_label)


func _on_cure_changed(charges: int) -> void:
	if _cure_charges_label != null:
		_cure_charges_label.text = "x%d" % charges


## G41: preenchimento com interpolação amortecida (0,15 s) e alerta >75%
## (matiz #FF4A36 + pulsação senoidal). Sem texto numérico (criador,
## 21/11/2026: remover "POSTURA X / 60" — a barra basta).
func _on_posture_changed(current: float, maximum: float) -> void:
	var ratio := current / maxf(maximum, 0.001)
	_posture_fill.max_value = maximum
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(_posture_fill, "value", current, 0.15)
	if ratio >= POSTURE_ALERT_THRESHOLD:
		tween.parallel().tween_property(_posture_fill, "tint_progress",
				POSTURE_ALERT, 0.1)
		_start_alert_pulse()
	else:
		tween.parallel().tween_property(_posture_fill, "tint_progress",
				Color.WHITE, 0.1)
		_stop_alert_pulse()


## Pulsação do alerta (spec: senoidal, ciclo de 0,6 s).
func _start_alert_pulse() -> void:
	if _alert_tween != null and _alert_tween.is_valid():
		return
	_alert_tween = create_tween().set_loops()
	_alert_tween.tween_property(_posture_alert, "modulate:a", 0.35, 0.3) \
			.set_trans(Tween.TRANS_SINE)
	_alert_tween.tween_property(_posture_alert, "modulate:a", 0.0, 0.3) \
			.set_trans(Tween.TRANS_SINE)


func _stop_alert_pulse() -> void:
	if _alert_tween != null and _alert_tween.is_valid():
		_alert_tween.kill()
	_alert_tween = null
	_posture_alert.modulate.a = 0.0


## G41 — quebra de postura: flash branco-dourado (3 ciclos de 0,05 s),
## tremedeira horizontal da barra e o rótulo "QUEBRA DE POSTURA!".
func _on_player_posture_broken() -> void:
	_stop_alert_pulse()
	var tween := create_tween()
	for i in 3:
		tween.tween_property(_posture_frame, "modulate",
				Color(1.8, 1.6, 1.1, 1.0), 0.05)
		tween.tween_property(_posture_frame, "modulate", Color.WHITE, 0.05)
	var original_pos := _posture_frame.position
	for i in 4:
		tween.tween_property(_posture_frame, "position",
				original_pos + Vector2(randf_range(-3, 3), 0), 0.04)
		tween.tween_property(_posture_frame, "position", original_pos, 0.04)
	tween.parallel().tween_property(_break_label, "modulate:a", 1.0, 0.1)
	tween.tween_interval(0.8)
	tween.parallel().tween_property(_break_label, "modulate:a", 0.0, 0.3)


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


## G46 item 1 — banner de OBJETIVO no topo da tela (padrões visuais das
## telas de menu: painel escuro, borda, Cinzel/Nunito). Aparece com fade,
## fica 2 s (o criador pediu 2 s) e some. Criado sob demanda.
func show_objective(text: String, duration: float = 2.0) -> void:
	if _objective_tween != null and _objective_tween.is_valid():
		_objective_tween.kill()
	if _objective_panel != null and is_instance_valid(_objective_panel):
		_objective_panel.queue_free()
	_objective_panel = PanelContainer.new()
	_objective_panel.name = "ObjectiveBanner"
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.075, 0.071, 0.063, 0.82)
	style.border_color = Color(0.863, 0.773, 0.616, 0.25)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	_objective_panel.add_theme_stylebox_override("panel", style)
	_objective_panel.anchor_left = 0.5
	_objective_panel.anchor_right = 0.5
	_objective_panel.anchor_top = 0.0
	_objective_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_objective_panel.grow_vertical = Control.GROW_DIRECTION_END
	_objective_panel.offset_top = 10.0
	_objective_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# G48 item 4: RichTextLabel ÚNICO — a mesma linha de baseline alinha
	# "OBJETIVO" (Cinzel) e o texto (Nunito) perfeitamente; dois Labels em
	# HBox desalinhavam pelas métricas diferentes das fontes.
	var rich := RichTextLabel.new()
	rich.bbcode_enabled = true
	rich.fit_content = true
	rich.scroll_active = false
	rich.autowrap_mode = TextServer.AUTOWRAP_OFF
	rich.custom_minimum_size = Vector2(0, 14)
	rich.text = "[font=res://assets/fontes/Cinzel/static/Cinzel-Bold.ttf][color=#ffb45e]OBJETIVO[/color][/font]  [color=#f5f1e9]%s[/color]" % text
	rich.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_objective_panel.add_child(rich)
	add_child(_objective_panel)
	_objective_panel.modulate.a = 0.0
	_objective_tween = create_tween()
	_objective_tween.tween_property(_objective_panel, "modulate:a", 1.0, 0.2)
	_objective_tween.tween_interval(duration)
	_objective_tween.tween_property(_objective_panel, "modulate:a", 0.0, 0.4)
	_objective_tween.tween_callback(_objective_panel.queue_free)
	_objective_panel = null
