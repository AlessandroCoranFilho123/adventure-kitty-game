class_name PauseMenu
extends CanvasLayer

## Menu de pausa da arena: suspende a árvore e oferece Retomar, Resumo,
## Salvar e Sair (G30) e Menu Principal. Processa com a árvore
## pausada (PROCESS_MODE_ALWAYS).

signal resumed
signal summary_requested
signal menu_requested

var collect_save_data: Callable = Callable()
var current_slot: int = -1

var _root: Control
var _message: Label
var _save_exit_button: Button
var _resume_button: Button
var _buttons_ready: bool = false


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
	panel.offset_top = -170
	panel.offset_bottom = 170
	_root.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)
	vbox.add_child(UiTheme.make_title("Pausa", 26, true))

	_resume_button = _add_button(vbox, "Retomar", _resume)
	_add_button(vbox, "Resumo", _open_summary)
	_save_exit_button = _add_button(vbox, "Salvar e Sair", _save_and_exit)
	_save_exit_button.disabled = current_slot < 0
	_add_button(vbox, "Menu Principal", _go_menu)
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
	_refresh_message()
	if _buttons_ready:
		_refresh_save_button()
		# AK-023: navegação por teclado/controle começa no primeiro botão.
		_resume_button.grab_focus()


## AK-021: com a árvore pausada, este menu (PROCESS_MODE_ALWAYS) é quem
## recebe a entrada — Esc/pausa fecham e retomam.
func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		_resume()
		get_viewport().set_input_as_handled()


func _refresh_message() -> void:
	if current_slot < 0:
		_message.text = "Sessão sem slot — salve a partir do menu de slots."
	else:
		_message.text = "Slot atual: %d" % (current_slot + 1)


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
	resumed.emit()


func _open_summary() -> void:
	summary_requested.emit()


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
	_message.text = "Jogo salvo no Slot %d." % (current_slot + 1)
	visible = false
	get_tree().paused = false
	menu_requested.emit()


func _go_menu() -> void:
	get_tree().paused = false
	menu_requested.emit()
