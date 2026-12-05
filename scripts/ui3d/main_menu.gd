extends Control

## Tela inicial do Adventure Kitty (G40 — especificação do criador em
## assets/temp/index.html, 18/11/2026): imagem oficial cobrindo a tela com
## vinheta/blur respirando; título "Adventure / Kitty" sobre placa cinza
## translúcida à esquerda; opções SOMENTE TEXTO à direita, centralizadas,
## MENORES, com hover = cor amarela + som (sem glow); tema entra com
## fade-in e toca em loop por inteiro.

const SAVE_SLOTS_SCENE := "res://scenes/ui3d/save_slots.tscn"
const SETTINGS_SCENE := "res://scenes/ui3d/settings_menu.tscn"
const CUTSCENE_SCENE := "res://scenes/cinematics3d/opening_cutscene_3d.tscn"
const ARENA_SCENE := "res://scenes/prototype3d/arena_3d.tscn"
const MENU_THEME := "res://assets/audio/music/main_menu_theme.wav"
const BACKGROUND_IMAGE := "res://assets/ui/main_screen.png"
const BACKGROUND_SHADER := "res://assets/shaders/menu_background.gdshader"
const HOVER_SFX := "res://assets/audio/sfx/ui/ui_hover.mp3"

## Volume alvo do tema do menu (G40: "mais baixa") — PROVISÓRIO, ajuste fino.
const THEME_TARGET_DB: float = -8.0
## G40: fade-in de 1,5–2 s começando zerado.
const THEME_FADE_SECONDS: float = 1.8

## Cores do index.html do criador (spec visual).
const MENU_WHITE := Color("fffaf0")
const MENU_HOVER := Color("ffd166")
const TITLE_ORANGE := Color("ff941f")

var _ui: CanvasLayer
## AK-100: guarda contra abertura dupla da tela de slots.
var _slots_open: bool = false
## AK-100: raiz da UI do menu, escondida enquanto os slots estao abertos.
var _ui_root: Control
## AK-204: guarda da tela de configurações (overlay).
var _settings_open: bool = false
var _settings_ui: Control
var _continue_button: Button
var _settings_button: Button
var _hover_sfx: AudioStreamPlayer
## Guarda para o som de hover não disparar no assentamento inicial.
var _sounds_armed: bool = false


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = false
	# Boot de configurações: cria os buses Music/SFX e aplica vídeo/áudio
	# salvos antes de qualquer player rotear.
	GameSettings.apply_all()
	_build_ui()
	_setup_menu_theme()


## Imagem oficial cobrindo a tela com o shader de vinheta/blur respirando.
func _build_background() -> void:
	var background := TextureRect.new()
	background.name = "BackgroundImage"
	background.texture = load(BACKGROUND_IMAGE)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	var shader_mat := ShaderMaterial.new()
	shader_mat.shader = load(BACKGROUND_SHADER)
	background.material = shader_mat
	_ui.add_child(background)


## Tema do menu (novo tema do criador, 18/11/2026): começa ZERADO e sobe
## até o volume alvo em ~1,8 s (G40); loop toca a faixa POR INTEIRO.
func _setup_menu_theme() -> void:
	var stream: AudioStream = load(MENU_THEME)
	if stream == null:
		push_warning("main_menu: tema do menu ausente (%s)" % MENU_THEME)
		return
	if stream is AudioStreamMP3:
		stream.loop = true
	elif stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = stream.data.size() >> 1  # mono 16-bit: amostras = bytes/2
	var player := AudioStreamPlayer.new()
	player.name = "MenuTheme"
	player.stream = stream
	player.volume_db = -60.0
	player.bus = "Music" if AudioServer.get_bus_index("Music") != -1 else "Master"
	add_child(player)
	player.play()
	var fade := player.create_tween()
	fade.tween_property(player, "volume_db", THEME_TARGET_DB, THEME_FADE_SECONDS)


func _build_ui() -> void:
	_ui = CanvasLayer.new()
	add_child(_ui)
	# Imagem oficial COBERTA pela UI: dentro do CanvasLayer os anchors
	# resolvem no viewport (o root Control da cena tem tamanho zero).
	_build_background()
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = UiTheme.get_theme()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(root)
	_ui_root = root

	# Título "Adventure / Kitty" sobre PLACA CINZA TRANSLÚCIDA à esquerda
	# (spec index.html: left 12.5vw, top 47%, raio 10, fundo 45%).
	var brand := PanelContainer.new()
	var brand_style := StyleBoxFlat.new()
	brand_style.bg_color = Color(0.5, 0.5, 0.5, 0.45)
	brand_style.set_corner_radius_all(5)
	brand_style.content_margin_left = 9.0
	brand_style.content_margin_right = 9.0
	brand_style.content_margin_top = 6.0
	brand_style.content_margin_bottom = 6.0
	brand.add_theme_stylebox_override("panel", brand_style)
	brand.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	brand.anchor_top = 0.47
	brand.anchor_bottom = 0.47
	brand.offset_left = 80
	brand.offset_right = 196
	brand.offset_top = -38
	brand.offset_bottom = 38
	brand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(brand)
	var brand_box := VBoxContainer.new()
	brand_box.add_theme_constant_override("separation", 0)
	brand.add_child(brand_box)
	var title_font := UiTheme.get_title_font()
	var line1 := Label.new()
	line1.text = "Adventure"
	if title_font != null:
		line1.add_theme_font_override("font", title_font)
	line1.add_theme_font_size_override("font_size", 26)
	line1.add_theme_color_override("font_color", Color.WHITE)
	line1.add_theme_constant_override("outline_size", 0)
	brand_box.add_child(line1)
	var line2 := Label.new()
	line2.text = "Kitty"
	if title_font != null:
		line2.add_theme_font_override("font", title_font)
	line2.add_theme_font_size_override("font_size", 28)
	line2.add_theme_color_override("font_color", TITLE_ORANGE)
	line2.add_theme_constant_override("outline_size", 0)
	# margin-left 18 px do HTML ≈ 9 design px de recuo próprio.
	line2.offset_left = 9.0
	brand_box.add_child(line2)

	# G40 (18/11, spec index.html): opções à direita, fundo transparente,
	# TEXTO MAIOR (criador, 21/11/2026) e a coluna CENTRADA no meio vertical
	# exato — "Selecionar Jogo" (opção central de 5) fica em 50% da tela
	# (criador, 21/11/2026): retângulo de altura zero na âncora central,
	# com o conteúdo expandindo simetricamente (grow BOTH).
	var buttons := VBoxContainer.new()
	buttons.anchor_left = 1.0
	buttons.anchor_right = 1.0
	buttons.anchor_top = 0.5
	buttons.anchor_bottom = 0.5
	buttons.offset_left = -224
	buttons.offset_right = -58
	buttons.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	buttons.grow_vertical = Control.GROW_DIRECTION_BOTH
	buttons.add_theme_constant_override("separation", 2)
	root.add_child(buttons)

	_hover_sfx = AudioStreamPlayer.new()
	_hover_sfx.name = "HoverSfx"
	_hover_sfx.stream = load(HOVER_SFX)
	_hover_sfx.volume_db = -6.0
	_hover_sfx.bus = "SFX" if AudioServer.get_bus_index("SFX") != -1 else "Master"
	add_child(_hover_sfx)

	_add_button(buttons, "Novo Jogo", _on_new_game)
	_continue_button = _add_button(buttons, "Continuar", _on_continue)
	_continue_button.disabled = not SaveManager.has_any_save()
	_add_button(buttons, "Selecionar Jogo", _on_select_game)
	_settings_button = _add_button(buttons, "Configurações", _on_settings)
	_add_button(buttons, "Sair", _on_quit)

	# Sem grab_focus inicial: NENHUMA opção nasce com aparência de
	# selecionada; o foco (teclado/gamepad) pinta amarelo como o hover
	# (spec :focus-visible do index.html).
	get_tree().create_timer(0.4).timeout.connect(func() -> void:
		_sounds_armed = true)


## Botão da spec index.html: fundo transparente, texto CENTRALIZADO,
## sombra leve, hover = amarelo (#ffd166) + som. Sem glow, sem fundo.
func _add_button(parent: Container, text: String, handler: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 13)
	var empty := StyleBoxEmpty.new()
	for state: String in ["normal", "hover", "pressed", "hover_pressed",
			"focus", "disabled"]:
		button.add_theme_stylebox_override(state, empty)
	button.add_theme_color_override("font_color", MENU_WHITE)
	button.add_theme_color_override("font_hover_color", MENU_HOVER)
	button.add_theme_color_override("font_pressed_color", MENU_HOVER)
	# O amarelo é EXCLUSIVO do hover (criador, 21/11/2026): foco (clique
	# residual ou grab_focus ao fechar overlays) fica na cor normal — sem
	# opção "pintada" sem o mouse por cima.
	button.add_theme_color_override("font_focus_color", MENU_WHITE)
	button.add_theme_color_override("font_hover_pressed_color", MENU_HOVER)
	button.add_theme_color_override("font_disabled_color",
			Color(MENU_WHITE.r, MENU_WHITE.g, MENU_WHITE.b, 0.4))
	# Sombra leve sob o texto (legibilidade sobre o cenário claro).
	button.add_theme_color_override("font_shadow_color",
			Color(0.12, 0.10, 0.18, 0.38))
	button.add_theme_constant_override("shadow_offset_x", 0)
	button.add_theme_constant_override("shadow_offset_y", 1)
	button.pressed.connect(handler)
	button.mouse_entered.connect(_on_option_hovered.bind(button))
	parent.add_child(button)
	return button


## Feedback de hover: troca da fonte para amarelo + som — SEM glow.
func _on_option_hovered(button: Button) -> void:
	if _slots_open or _settings_open:
		return
	if _sounds_armed:
		_hover_sfx.play()


func _on_new_game() -> void:
	_open_slots(SaveSlotsUi.Mode.NEW)


func _on_continue() -> void:
	var slot := SaveManager.most_recent_slot()
	if slot == -1:
		return
	_load_slot(slot)


func _on_select_game() -> void:
	_open_slots(SaveSlotsUi.Mode.MANAGE)


func _on_settings() -> void:
	# AK-204: configurações abre como overlay (sem trocar de cena).
	if _slots_open or _settings_open:
		return
	_settings_open = true
	_settings_ui = (load(SETTINGS_SCENE) as PackedScene).instantiate()
	_ui.add_child(_settings_ui)
	_ui_root.visible = false
	_settings_ui.closed.connect(_on_settings_closed)


func _on_settings_closed() -> void:
	_settings_open = false
	# BUG (correção 18/11/2026): como nas telas de slots (AK-100), o
	# overlay precisa ser LIBERADO aqui — sem isto a tela morta ficava
	# sobre o menu restaurado.
	if _settings_ui != null and is_instance_valid(_settings_ui):
		_settings_ui.queue_free()
	_settings_ui = null
	_ui_root.visible = true
	if _settings_button != null:
		_settings_button.grab_focus()


func _on_quit() -> void:
	get_tree().quit()


func _open_slots(mode: int) -> void:
	# AK-100: a tela de slots ganha layer propria (acima do menu), o menu
	# e escondido/bloqueado por baixo e abertura dupla e guardada.
	if _slots_open:
		return
	_slots_open = true
	var slots_ui: SaveSlotsUi = (load(SAVE_SLOTS_SCENE) as PackedScene).instantiate()
	slots_ui.mode = mode
	slots_ui.layer = 10
	_ui.add_child(slots_ui)
	_ui_root.visible = false
	slots_ui.canceled.connect(_on_slots_canceled.bind(slots_ui))
	slots_ui.slot_chosen.connect(_on_slot_chosen.bind(mode))


## Correção do criador (15/11/2026): "Voltar"/Esc na tela de slots apenas
## emitiam `canceled` — ninguém fechava o overlay, que permanecia sobre o
## menu (com _ui_root oculto). Fechar é responsabilidade do menu, que é
## quem instanciou o overlay.
func _on_slots_canceled(slots_ui: SaveSlotsUi) -> void:
	if not _slots_open or slots_ui == null or not is_instance_valid(slots_ui):
		return
	_slots_open = false
	slots_ui.queue_free()
	_ui_root.visible = true
	_refresh_continue()
	if _continue_button != null:
		_continue_button.grab_focus()


func _refresh_continue() -> void:
	# AK-204/AK-145: atualiza o estado do botão no lugar — sem recarregar
	# a cena inteira (flash e perda de foco).
	_slots_open = false
	_ui_root.visible = true
	if _continue_button != null:
		_continue_button.disabled = not SaveManager.has_any_save()


func _on_slot_chosen(slot: int, mode: int) -> void:
	SaveManager.pending_start_audio = true
	SaveManager.current_slot = slot
	match mode:
		SaveSlotsUi.Mode.NEW:
			SaveManager.start_session(0.0)
			SaveManager.pending_load = {}
			get_tree().change_scene_to_file(CUTSCENE_SCENE)
		SaveSlotsUi.Mode.LOAD, SaveSlotsUi.Mode.MANAGE:
			_load_slot(slot)


func _load_slot(slot: int) -> void:
	SaveManager.pending_start_audio = true
	var data := SaveManager.load_slot(slot)
	if data.is_empty():
		return
	SaveManager.current_slot = slot
	var meta: Dictionary = data.get("meta", {})
	SaveManager.start_session(float(meta.get("playtime_seconds", 0.0)))
	SaveManager.pending_load = data
	get_tree().change_scene_to_file(ARENA_SCENE)
