class_name PauseMenu
extends CanvasLayer

## Menu de pausa — réplica EXATA do spec pause.html do criador
## (21/11/2026, G46): painel escuro central ("Pausado" em Cinzel +
## "A jornada está em espera"), Retomar (primária laranja), Configurações,
## separador e Salvar e Sair; dica "ESC · Voltar ao jogo". Sem assets de
## madeira (StyleBoxFlat; escala = HTML px ÷ 2, base 640×360). A música da
## região segue tocando ABAFADA (dip + passe-baixa no bus Music via
## GameSettings). Processa com a árvore pausada (PROCESS_MODE_ALWAYS).

signal resumed
signal menu_requested

const SETTINGS_SCENE := "res://scenes/ui3d/settings_menu.tscn"

const PANEL_BG := Color(0.075, 0.071, 0.063, 0.88)         # rgba(19,18,16,.88)
const BORDER := Color(0.863, 0.773, 0.616, 0.25)           # rgba(220,197,157,.25)
const BUTTON_BG := Color(1.0, 1.0, 1.0, 0.035)
const BUTTON_HOVER_BG := Color(1.0, 0.580, 0.122, 0.08)    # rgba(255,148,31,.08)
const WHITE := Color("f5f1e9")
const MUTED := Color("bdb6a9")
const ORANGE := Color("ff941f")
const ORANGE_LIGHT := Color("ffb45e")
const PRIMARY_TEXT := Color("21170d")

var collect_save_data: Callable = Callable()
var current_slot: int = -1

var _root: Control
var _message: Label
var _save_exit_button: Button
var _resume_button: Button
var _buttons_ready: bool = false
## AK-141: Configurações a partir da pausa (overlay, mesmo idioma do menu).
var _settings_open: bool = false
var _settings_ui: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.theme = UiTheme.get_theme()
	add_child(_root)
	# Véu do pause.html (gradiente .55→.72, aproximado).
	var veil := ColorRect.new()
	veil.color = Color(0.031, 0.027, 0.024, 0.64)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(veil)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -108
	panel.offset_right = 108
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = PANEL_BG
	panel_style.border_color = BORDER
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(4)
	panel_style.content_margin_left = 21.0
	panel_style.content_margin_right = 21.0
	panel_style.content_margin_top = 19.0
	panel_style.content_margin_bottom = 16.0
	panel.add_theme_stylebox_override("panel", panel_style)
	_root.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "Pausado"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if UiTheme.get_title_font() != null:
		title.add_theme_font_override("font", UiTheme.get_title_font())
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", WHITE)
	title.add_theme_constant_override("outline_size", 0)
	vbox.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "A jornada está em espera"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_override("font", UiTheme.get_body_font())
	subtitle.add_theme_font_size_override("font_size", 7)
	subtitle.add_theme_color_override("font_color", MUTED)
	vbox.add_child(subtitle)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 16)
	vbox.add_child(spacer)

	_resume_button = _menu_button("Retomar", true)
	_resume_button.pressed.connect(_resume)
	vbox.add_child(_resume_button)
	var settings_button := _menu_button("Configurações", false)
	settings_button.pressed.connect(_open_settings)
	vbox.add_child(settings_button)
	var separator := ColorRect.new()
	separator.color = BORDER
	separator.custom_minimum_size = Vector2(0, 1)
	separator.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	separator.custom_minimum_size.y = 1
	var sep_margin := MarginContainer.new()
	sep_margin.add_theme_constant_override("margin_top", 4)
	sep_margin.add_theme_constant_override("margin_bottom", 4)
	sep_margin.add_child(separator)
	vbox.add_child(sep_margin)
	_save_exit_button = _menu_button("Salvar e sair", false)
	_save_exit_button.pressed.connect(_save_and_exit)
	_save_exit_button.disabled = current_slot < 0
	vbox.add_child(_save_exit_button)

	# Mensagem apenas para erros de save — sem estado de slot (G43).
	_message = Label.new()
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.add_theme_font_override("font", UiTheme.get_body_font())
	_message.add_theme_font_size_override("font_size", 6)
	_message.add_theme_color_override("font_color", MUTED)
	vbox.add_child(_message)

	var footer_hint := Label.new()
	footer_hint.text = "ESC · Voltar ao jogo"
	footer_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer_hint.add_theme_font_override("font", UiTheme.get_body_font())
	footer_hint.add_theme_font_size_override("font_size", 6)
	footer_hint.add_theme_color_override("font_color", Color(0.961, 0.945, 0.914, 0.5))
	var hint_margin := MarginContainer.new()
	hint_margin.add_theme_constant_override("margin_top", 13)
	hint_margin.add_child(footer_hint)
	vbox.add_child(hint_margin)
	_buttons_ready = true


## .menu-button do HTML: fundo translúcido, borda fina; hover/focus ficam
## laranja SEM mover o texto (margens preservadas em todos os estados).
func _menu_button(text: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 27)
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_override("font", UiTheme.get_button_font())
	button.add_theme_font_size_override("font_size", 8)
	var normal := StyleBoxFlat.new()
	normal.bg_color = ORANGE if primary else BUTTON_BG
	normal.border_color = ORANGE if primary else BORDER
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(2)
	normal.content_margin_left = 12.5
	normal.content_margin_right = 12.5
	normal.content_margin_top = 6.5
	normal.content_margin_bottom = 6.5
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = ORANGE_LIGHT if primary else BUTTON_HOVER_BG
	hover.border_color = ORANGE_LIGHT if primary else ORANGE
	var focus := hover.duplicate() as StyleBoxFlat
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color(normal.bg_color.r, normal.bg_color.g,
			normal.bg_color.b, normal.bg_color.a * 0.4)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_stylebox_override("focus", focus)
	button.add_theme_stylebox_override("disabled", disabled)
	var idle_color := PRIMARY_TEXT if primary else WHITE
	button.add_theme_color_override("font_color", idle_color)
	button.add_theme_color_override("font_hover_color",
			PRIMARY_TEXT if primary else ORANGE_LIGHT)
	button.add_theme_color_override("font_pressed_color",
			PRIMARY_TEXT if primary else ORANGE_LIGHT)
	button.add_theme_color_override("font_focus_color",
			PRIMARY_TEXT if primary else ORANGE_LIGHT)
	button.add_theme_color_override("font_hover_pressed_color",
			PRIMARY_TEXT if primary else ORANGE_LIGHT)
	button.add_theme_color_override("font_disabled_color",
			Color(idle_color.r, idle_color.g, idle_color.b, 0.4))
	return button


func _refresh_save_button() -> void:
	if _save_exit_button != null:
		_save_exit_button.disabled = current_slot < 0


func open(slot: int, save_data_callable: Callable) -> void:
	current_slot = slot
	collect_save_data = save_data_callable
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	GameSettings.set_music_muffled(true)
	_message.text = ""
	if _buttons_ready:
		_refresh_save_button()
		# AK-023: navegação por teclado/controle começa no primeiro botão.
		_resume_button.grab_focus()


## AK-021: com a árvore pausada, este menu (PROCESS_MODE_ALWAYS) é quem
## recebe a entrada — Esc/pausa fecham e retomam.
func _unhandled_input(event: InputEvent) -> void:
	if not visible or _settings_open:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		_resume()
		get_viewport().set_input_as_handled()


func _resume() -> void:
	visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	GameSettings.set_music_muffled(false)
	resumed.emit()


## AK-141: Configurações como overlay dentro da pausa (a árvore segue
## pausada; a tela processa ALWAYS por herança deste CanvasLayer).
func _open_settings() -> void:
	if _settings_open:
		return
	_settings_open = true
	_settings_ui = (load(SETTINGS_SCENE) as PackedScene).instantiate()
	add_child(_settings_ui)
	_root.visible = false
	_settings_ui.closed.connect(_on_settings_closed)


func _on_settings_closed() -> void:
	_settings_open = false
	if _settings_ui != null and is_instance_valid(_settings_ui):
		_settings_ui.queue_free()
	_settings_ui = null
	_root.visible = true
	if _buttons_ready:
		_resume_button.grab_focus()


## Salvamento manual confirmado (G30): a única forma de salvar durante a
## partida é Salvar e Sair — persiste, verifica a gravação e encerra a
## sessão de volta ao menu principal.
func _save_and_exit() -> void:
	if current_slot < 0 or not collect_save_data.is_valid():
		return
	if not SaveManager.save_slot(current_slot, collect_save_data.call()):
		_message.text = "Falha ao salvar."
		return
	if SaveManager.load_slot(current_slot).is_empty():
		_message.text = "Falha na verificação do save."
		return
	GameSettings.set_music_muffled(false)
	visible = false
	get_tree().paused = false
	menu_requested.emit()
