extends Control

## Tela inicial do Adventure Kitty (G40 — criador, 17/11/2026): a imagem
## OFICIAL do jogo (main_screen.png) cobre a tela com vinheta/blur nas
## bordas "respirando" (shader), e a interface é minimalista — botões
## SOMENTE TEXTO na lateral direita, hover com glow suave partindo do
## meio + som de hover (ui_hover.mp3). Tema do menu entra com fade-in.

const SAVE_SLOTS_SCENE := "res://scenes/ui3d/save_slots.tscn"
const SETTINGS_SCENE := "res://scenes/ui3d/settings_menu.tscn"
const CUTSCENE_SCENE := "res://scenes/cinematics3d/opening_cutscene_3d.tscn"
const ARENA_SCENE := "res://scenes/prototype3d/arena_3d.tscn"
const MENU_THEME := "res://assets/audio/music/main_menu_theme.mp3"
const BACKGROUND_IMAGE := "res://assets/ui/main_screen.png"
const BACKGROUND_SHADER := "res://assets/shaders/menu_background.gdshader"
const HOVER_SFX := "res://assets/audio/sfx/ui/ui_hover.mp3"

## Volume alvo do tema do menu (G40: "mais baixa") — PROVISÓRIO, ajuste fino.
const THEME_TARGET_DB: float = -8.0
## G40: fade-in de 1,5–2 s começando zerado.
const THEME_FADE_SECONDS: float = 1.8

const TEXT_COLOR := Color(0.96, 0.94, 0.90)
const TEXT_HOVER_COLOR := Color(1.0, 0.84, 0.30)
const GLOW_COLOR := Color(1.0, 0.80, 0.35)

var _ui: CanvasLayer
## AK-100: guarda contra abertura dupla da tela de slots.
var _slots_open: bool = false
## AK-100: raiz da UI do menu, escondida enquanto os slots estao abertos.
var _ui_root: Control
## AK-204: guarda da tela de configurações (overlay).
var _settings_open: bool = false
var _continue_button: Button
var _settings_button: Button
var _settings_ui: Control
var _hover_sfx: AudioStreamPlayer
## Guarda para o som de hover não disparar no grab_focus inicial.
var _sounds_armed: bool = false


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = false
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


## Tema do menu (asset do criador): começa ZERADO e sobe até o volume alvo
## em ~1,8 s (G40); toca em loop até a troca de cena encerrar o nó.
func _setup_menu_theme() -> void:
	var stream: AudioStreamMP3 = load(MENU_THEME)
	if stream == null:
		push_warning("main_menu: tema do menu ausente (%s)" % MENU_THEME)
		return
	stream.loop = true
	var player := AudioStreamPlayer.new()
	player.name = "MenuTheme"
	player.stream = stream
	player.volume_db = -60.0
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

	# Título em duas linhas (G40 — criador, 18/11/2026): "Adventure"
	# branco e "Kitty" laranja, segunda linha com recuo diferente, SEM
	# contorno preto, menor e com margem maior.
	var title_font := UiTheme.get_title_font()
	var line1 := Label.new()
	line1.text = "Adventure"
	line1.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	if title_font != null:
		line1.add_theme_font_override("font", title_font)
	line1.add_theme_font_size_override("font_size", 30)
	line1.add_theme_color_override("font_color", TEXT_COLOR)
	line1.add_theme_constant_override("outline_size", 0)
	line1.set_anchors_preset(Control.PRESET_TOP_LEFT)
	line1.offset_left = 88
	line1.offset_right = 520
	line1.offset_top = 52
	line1.offset_bottom = 104
	root.add_child(line1)
	var line2 := Label.new()
	line2.text = "Kitty"
	line2.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	if title_font != null:
		line2.add_theme_font_override("font", title_font)
	line2.add_theme_font_size_override("font_size", 30)
	line2.add_theme_color_override("font_color", Color(0.91, 0.54, 0.17))
	line2.add_theme_constant_override("outline_size", 0)
	line2.set_anchors_preset(Control.PRESET_TOP_LEFT)
	line2.offset_left = 132
	line2.offset_right = 520
	line2.offset_top = 100
	line2.offset_bottom = 148
	root.add_child(line2)
	# Sublinhado do título (G40 — criador, 18/11/2026).
	var underline := ColorRect.new()
	underline.color = Color(0.96, 0.94, 0.90, 0.55)
	underline.set_anchors_preset(Control.PRESET_TOP_LEFT)
	underline.offset_left = 92
	underline.offset_right = 300
	underline.offset_top = 156
	underline.offset_bottom = 160
	root.add_child(underline)

	# G40: opções SOMENTE TEXTO na lateral direita, verticalmente centradas.
	var buttons := VBoxContainer.new()
	buttons.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	buttons.anchor_left = 1.0
	buttons.anchor_right = 1.0
	buttons.anchor_top = 0.5
	buttons.anchor_bottom = 0.5
	buttons.offset_left = -392
	buttons.offset_right = -88
	buttons.offset_top = -158
	buttons.offset_bottom = 158
	buttons.add_theme_constant_override("separation", 14)
	root.add_child(buttons)

	_hover_sfx = AudioStreamPlayer.new()
	_hover_sfx.name = "HoverSfx"
	_hover_sfx.stream = load(HOVER_SFX)
	_hover_sfx.volume_db = -6.0
	add_child(_hover_sfx)

	_add_button(buttons, "Novo Jogo", _on_new_game)
	_continue_button = _add_button(buttons, "Continuar", _on_continue)
	_continue_button.disabled = not SaveManager.has_any_save()
	_add_button(buttons, "Selecionar Jogo", _on_select_game)
	_settings_button = _add_button(buttons, "Configurações", _on_settings)
	_add_button(buttons, "Sair", _on_quit)

	# G40 (criador, 18/11/2026): NENHUMA opção nasce com aparência de
	# selecionada — sem grab_focus inicial; o foco só existe quando o
	# jogador navega por teclado/gamepad (Tab/setas focam o primeiro).
	# Arma o som de hover após o assentamento inicial.
	get_tree().create_timer(0.4).timeout.connect(func() -> void:
		_sounds_armed = true)


## Botão minimalista (G40): sem background, texto alinhado à direita,
## glow radial partindo do meio no hover/foco + som de hover.
func _add_button(parent: Container, text: String, handler: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 26)
	var empty := StyleBoxEmpty.new()
	for state: String in ["normal", "hover", "pressed", "hover_pressed",
			"focus", "disabled"]:
		button.add_theme_stylebox_override(state, empty)
	button.add_theme_color_override("font_color", TEXT_COLOR)
	button.add_theme_color_override("font_hover_color", TEXT_HOVER_COLOR)
	button.add_theme_color_override("font_pressed_color", TEXT_HOVER_COLOR)
	# Foco (teclado/gamepad) NÃO pinta a opção (G40: "Novo Jogo" não nasce
	# selecionado) — o feedback visual de seleção é do mouse.
	button.add_theme_color_override("font_focus_color", TEXT_COLOR)
	button.add_theme_color_override("font_hover_pressed_color", TEXT_HOVER_COLOR)
	button.add_theme_color_override("font_disabled_color",
			Color(TEXT_COLOR.r, TEXT_COLOR.g, TEXT_COLOR.b, 0.4))
	button.pressed.connect(handler)

	# Glow radial atrás do texto (mostra no hover/foco com fade curto).
	var glow := TextureRect.new()
	glow.name = "Glow"
	glow.texture = _make_glow_texture()
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	glow.offset_left = -70
	glow.offset_right = 24
	glow.offset_top = -14
	glow.offset_bottom = 14
	glow.modulate = Color(GLOW_COLOR.r, GLOW_COLOR.g, GLOW_COLOR.b, 0.0)
	glow.show_behind_parent = true
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(glow)

	button.mouse_entered.connect(_on_option_hovered.bind(button))
	parent.add_child(button)
	return button


func _make_glow_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([
		Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.12), Color(1, 1, 1, 0.0),
	])
	gradient.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 256
	tex.height = 96
	return tex


## Feedback mínimo da opção sob o cursor/foco: glow partindo do meio
## (fade curto) + som de hover — sem mover o texto nem trocar layout.
func _on_option_hovered(button: Button) -> void:
	if _slots_open or _settings_open:
		return
	if _sounds_armed:
		_hover_sfx.play()
	var glow := button.get_node_or_null("Glow") as TextureRect
	if glow == null:
		return
	var tween := glow.create_tween()
	tween.tween_property(glow, "modulate:a", 0.5, 0.14)
	button.mouse_exited.connect(_on_option_unhovered.bind(button), CONNECT_ONE_SHOT)
	button.focus_exited.connect(_on_option_unhovered.bind(button), CONNECT_ONE_SHOT)


func _on_option_unhovered(button: Button) -> void:
	# Só apaga se o botão perdeu hover E foco de verdade (mouse out pode
	# acontecer com foco ainda ativo — a opção fica acesa nesse caso).
	if button.has_focus() or button.is_hovered():
		return
	var glow := button.get_node_or_null("Glow") as TextureRect
	if glow == null:
		return
	var tween := glow.create_tween()
	tween.tween_property(glow, "modulate:a", 0.0, 0.22)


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
