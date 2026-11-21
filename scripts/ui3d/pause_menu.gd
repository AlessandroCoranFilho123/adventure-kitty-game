class_name PauseMenu
extends CanvasLayer

## Menu de pausa da arena (spec do criador, 21/11/2026): Retomar,
## Configurações e Salvar e Sair (G30). Enquanto aberta, a música da
## região segue tocando ABAFADA (dip + passe-baixa no bus Music via
## GameSettings). Processa com a árvore pausada (PROCESS_MODE_ALWAYS).

signal resumed
signal menu_requested

const SETTINGS_SCENE := "res://scenes/ui3d/settings_menu.tscn"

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
	UiTheme.make_dim(_root)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -140
	panel.offset_right = 140
	panel.offset_top = -120
	panel.offset_bottom = 120
	_root.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)
	vbox.add_child(UiTheme.make_title("Pausa", 26, true))

	_resume_button = _add_button(vbox, "Retomar", _resume)
	_add_button(vbox, "Configurações", _open_settings)
	_save_exit_button = _add_button(vbox, "Salvar e Sair", _save_and_exit)
	_save_exit_button.disabled = current_slot < 0
	# Mensagem apenas para erros de save — sem estado de slot (criador,
	# 21/11/2026: remover "Slot atual: N").
	_message = Label.new()
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.add_theme_color_override("font_color", UiTheme.WOOD_TEXT_DIM)
	_message.add_theme_font_size_override("font_size", 12)
	vbox.add_child(_message)
	_buttons_ready = true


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


func _add_button(parent: Container, text: String, handler: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.pressed.connect(handler)
	parent.add_child(button)
	return button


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
