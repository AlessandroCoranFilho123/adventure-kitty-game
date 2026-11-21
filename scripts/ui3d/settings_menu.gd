extends Control

## Configurações do jogo (spec settings.html do criador, 21/11/2026):
## menu lateral com abas Vídeo / Áudio / Controle, título branco sem
## contorno, cartões de Teclado/Controle display-only (ligações lidas do
## InputMap) e "Restaurar padrão". Sem aviso de salvamento: as opções
## aplicam e persistem na hora via GameSettings.
## AK-204: a tela abre como OVERLAY (menu principal e pausa) e fecha por
## sinal — sem trocar/recarregar cenas.

signal closed

## AK-141: as ligações são DISPLAY-ONLY (restruturação de bindings é
## PD-21); os cartões refletem o InputMap real, não listas manuais.
const BINDING_ROWS: Array[Dictionary] = [
	{"label": "Mover", "actions": [&"move_up", &"move_down", &"move_left", &"move_right"]},
	{"label": "Pular", "actions": [&"jump"]},
	{"label": "Atacar", "actions": [&"attack"]},
	{"label": "Defender", "actions": [&"block"]},
	{"label": "Esquivar", "actions": [&"dodge"]},
	{"label": "Lock-on", "actions": [&"lock_on"]},
	{"label": "Tirar alvo próximo", "actions": [&"target_next"]},
	{"label": "Tirar alvo anterior", "actions": [&"target_prev"]},
	{"label": "Interagir", "actions": [&"interact"]},
	{"label": "Inventário", "actions": [&"open_inventory"]},
	{"label": "Mapa", "actions": [&"open_map"]},
	{"label": "Resumo", "actions": [&"open_summary"]},
	{"label": "Pausa", "actions": [&"pause"]},
]

const TAB_WHITE := Color(0.96, 0.94, 0.90)
const TAB_HOVER := Color(1.0, 0.84, 0.30)
const CARD_BG := Color(0.24, 0.25, 0.28)

enum Tab { VIDEO, AUDIO, CONTROLS }

var _tab_group := ButtonGroup.new()
var _first_tab: Button
var _current_tab: Tab = Tab.VIDEO
var _content: VBoxContainer
## Controles guardados para o "Restaurar padrão" atualizar in-place.
var _resolution_option: OptionButton
var _fullscreen_check: CheckBox
var _sens_slider: HSlider
var _sens_value: Label
var _invert_check: CheckBox
var _master_slider: HSlider
var _master_value: Label
var _music_slider: HSlider
var _music_value: Label
var _sfx_slider: HSlider
var _sfx_value: Label


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	theme = UiTheme.get_theme()
	# G40: sem dim de tela cheia — painel cinza arredondado central; a tela
	# por baixo aparece nos cantos.
	mouse_filter = Control.MOUSE_FILTER_STOP

	var panel := PanelContainer.new()
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.30, 0.31, 0.34)
	panel_style.set_corner_radius_all(14)
	panel_style.content_margin_left = 18.0
	panel_style.content_margin_right = 18.0
	panel_style.content_margin_top = 14.0
	panel_style.content_margin_bottom = 14.0
	panel.add_theme_stylebox_override("panel", panel_style)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -240
	panel.offset_right = 240
	panel.offset_top = -155
	panel.offset_bottom = 155
	add_child(panel)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 16)
	panel.add_child(hbox)

	hbox.add_child(_build_sidebar())

	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 10)
	hbox.add_child(_content)

	_show_tab(Tab.VIDEO)
	# AK-023: foco inicial na primeira aba (setas navegam, Tab/controle avançam).
	if _first_tab != null:
		_first_tab.grab_focus()


## Coluna esquerda: título branco (sem contorno), abas, ações da tela.
func _build_sidebar() -> VBoxContainer:
	var sidebar := VBoxContainer.new()
	sidebar.custom_minimum_size = Vector2(132, 0)
	sidebar.add_theme_constant_override("separation", 6)

	var title := Label.new()
	title.text = "Configurações"
	title.add_theme_font_size_override("font_size", 18)
	if UiTheme.get_title_font() != null:
		title.add_theme_font_override("font", UiTheme.get_title_font())
	title.add_theme_color_override("font_color", Color.WHITE)
	title.add_theme_constant_override("outline_size", 0)
	sidebar.add_child(title)
	sidebar.add_child(_make_spacer(6))

	_add_tab(sidebar, "Vídeo", Tab.VIDEO)
	_add_tab(sidebar, "Áudio", Tab.AUDIO)
	_add_tab(sidebar, "Controle", Tab.CONTROLS)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sidebar.add_child(spacer)

	var reset := _make_text_button("Restaurar padrão", 11)
	reset.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	reset.add_theme_color_override("font_focus_color", UiTheme.TEXT_DIM)
	reset.pressed.connect(_on_reset)
	sidebar.add_child(reset)

	var back := _make_text_button("Voltar", 11)
	back.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	back.add_theme_color_override("font_focus_color", UiTheme.TEXT_DIM)
	back.pressed.connect(_close)
	sidebar.add_child(back)
	return sidebar


func _add_tab(parent: Container, text: String, tab: Tab) -> void:
	var button := _make_text_button(text, 13)
	button.toggle_mode = true
	button.button_group = _tab_group
	button.set_meta("tab", tab)
	button.toggled.connect(_on_tab_toggled.bind(button))
	parent.add_child(button)
	if _first_tab == null:
		_first_tab = button


## Botão minimalista (mesmo idioma do menu inicial): texto, hover amarelo.
func _make_text_button(text: String, font_size: int) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", font_size)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var empty := StyleBoxEmpty.new()
	for state: String in ["normal", "hover", "pressed", "hover_pressed",
			"focus", "disabled"]:
		button.add_theme_stylebox_override(state, empty)
	button.add_theme_color_override("font_color", TAB_WHITE)
	button.add_theme_color_override("font_hover_color", TAB_HOVER)
	button.add_theme_color_override("font_pressed_color", TAB_HOVER)
	button.add_theme_color_override("font_focus_color", TAB_WHITE)
	button.add_theme_color_override("font_hover_pressed_color", TAB_HOVER)
	return button


func _make_spacer(height: float) -> Control:
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, height)
	return spacer


func _make_row(label_text: String, font_size: int = 12) -> Array:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var label := Label.new()
	label.text = label_text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", TAB_WHITE)
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(label)
	return [row, label]


func _show_tab(tab: Tab) -> void:
	_current_tab = tab
	for child in _content.get_children():
		child.queue_free()
	match tab:
		Tab.VIDEO:
			_build_video_tab()
		Tab.AUDIO:
			_build_audio_tab()
		Tab.CONTROLS:
			_build_controls_tab()


func _on_tab_toggled(pressed: bool, button: Button) -> void:
	if pressed:
		_show_tab(button.get_meta("tab") as int)


func _build_video_tab() -> void:
	var row_res := _make_row("Resolução")
	_content.add_child(row_res[0])
	_resolution_option = OptionButton.new()
	for res: Vector2i in GameSettings.RESOLUTIONS:
		_resolution_option.add_item("%d × %d" % [res.x, res.y])
	_resolution_option.selected = GameSettings.get_resolution()
	_resolution_option.item_selected.connect(
			func(index: int) -> void: GameSettings.set_resolution(index))
	row_res[0].add_child(_resolution_option)

	var row_full := _make_row("Tela cheia")
	_content.add_child(row_full[0])
	_fullscreen_check = CheckBox.new()
	_fullscreen_check.button_pressed = GameSettings.get_fullscreen()
	_fullscreen_check.toggled.connect(
			func(pressed: bool) -> void: GameSettings.set_fullscreen(pressed))
	row_full[0].add_child(_fullscreen_check)


func _build_audio_tab() -> void:
	var row_master := _make_row("Master")
	_content.add_child(row_master[0])
	var master_pair := _make_volume_slider(row_master[0], GameSettings.set_master_volume)
	_master_slider = master_pair[0]
	_master_value = master_pair[1]

	var row_music := _make_row("Música")
	_content.add_child(row_music[0])
	var music_pair := _make_volume_slider(row_music[0], GameSettings.set_music_volume)
	_music_slider = music_pair[0]
	_music_value = music_pair[1]

	var row_sfx := _make_row("SFX")
	_content.add_child(row_sfx[0])
	var sfx_pair := _make_volume_slider(row_sfx[0], GameSettings.set_sfx_volume)
	_sfx_slider = sfx_pair[0]
	_sfx_value = sfx_pair[1]

	_refresh_controls()


## Slider 0–100% com rótulo; `value_changed` aplica pelo setter recebido.
## Retorna [slider, rótulo] — quem chama guarda as duas referências.
func _make_volume_slider(row: HBoxContainer, setter: Callable) -> Array:
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.custom_minimum_size = Vector2(180, 20)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.value_changed.connect(func(value: float) -> void:
		setter.call(value))
	row.add_child(slider)
	var value := Label.new()
	value.custom_minimum_size = Vector2(42, 0)
	value.add_theme_font_size_override("font_size", 12)
	value.add_theme_color_override("font_color", TAB_WHITE)
	row.add_child(value)
	return [slider, value]


func _build_controls_tab() -> void:
	var row_sens := _make_row("Sensibilidade da câmera")
	_content.add_child(row_sens[0])
	_sens_slider = HSlider.new()
	_sens_slider.min_value = 0.2
	_sens_slider.max_value = 3.0
	_sens_slider.step = 0.1
	_sens_slider.custom_minimum_size = Vector2(140, 20)
	_sens_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sens_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_sens_slider.value_changed.connect(func(value: float) -> void:
		GameSettings.set_sensitivity(value)
		_sens_value.text = "%.1fx" % value)
	row_sens[0].add_child(_sens_slider)
	_sens_value = Label.new()
	_sens_value.custom_minimum_size = Vector2(42, 0)
	_sens_value.add_theme_font_size_override("font_size", 12)
	_sens_value.add_theme_color_override("font_color", TAB_WHITE)
	row_sens[0].add_child(_sens_value)
	_sens_slider.value = GameSettings.get_sensitivity()
	_sens_value.text = "%.1fx" % _sens_slider.value

	var row_invert := _make_row("Inverter eixo Y da câmera")
	_content.add_child(row_invert[0])
	_invert_check = CheckBox.new()
	_invert_check.button_pressed = GameSettings.get_invert_y()
	_invert_check.toggled.connect(
			func(pressed: bool) -> void: GameSettings.set_invert_y(pressed))
	row_invert[0].add_child(_invert_check)

	_content.add_child(_make_bindings_card("Teclado e mouse", false))
	_content.add_child(_make_bindings_card("Controle", true))


## Cartão de ligações (display-only): lê o InputMap e lista por dispositivo.
func _make_bindings_card(header_text: String, controller: bool) -> PanelContainer:
	var card := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = CARD_BG
	style.set_corner_radius_all(8)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	card.add_theme_stylebox_override("panel", style)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	card.add_child(box)
	var header := Label.new()
	header.text = header_text
	header.add_theme_font_size_override("font_size", 11)
	header.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	box.add_child(header)

	for entry: Dictionary in BINDING_ROWS:
		var text := _binding_text(entry["actions"], controller)
		if text.is_empty():
			continue
		var row := Label.new()
		row.text = "%s — %s" % [entry["label"], text]
		row.add_theme_font_size_override("font_size", 11)
		row.add_theme_color_override("font_color", TAB_WHITE)
		box.add_child(row)
	return card


## Ligações de um conjunto de ações para o dispositivo; vazio = nada
## ligado nesse dispositivo (a linha some do cartão).
func _binding_text(actions: Array, controller: bool) -> String:
	var parts: PackedStringArray = []
	for action: StringName in actions:
		if not InputMap.has_action(action):
			continue
		for event: InputEvent in InputMap.action_get_events(action):
			var text := ""
			if not controller:
				if event is InputEventKey:
					text = _key_text(event as InputEventKey)
				elif event is InputEventMouseButton:
					text = _mouse_button_text((event as InputEventMouseButton).button_index)
			elif event is InputEventJoypadButton:
				text = _joy_button_text((event as InputEventJoypadButton).button_index)
			elif event is InputEventJoypadMotion:
				text = _joy_axis_text((event as InputEventJoypadMotion).axis)
			if not text.is_empty() and not parts.has(text):
				parts.append(text)
	return " / ".join(parts)


## Nomes das teclas em pt-BR quando importa (setas/espaço); demais usam o
## nome do Godot (W, K, M...). Bindings físicos (WASD) usam o keycode físico.
func _key_text(key: InputEventKey) -> String:
	var code := key.keycode if key.keycode != KEY_NONE else key.physical_keycode
	match code:
		KEY_UP:
			return "↑"
		KEY_DOWN:
			return "↓"
		KEY_LEFT:
			return "←"
		KEY_RIGHT:
			return "→"
		KEY_SPACE:
			return "Espaço"
		KEY_ESCAPE:
			return "Esc"
		KEY_TAB:
			return "Tab"
		KEY_SHIFT:
			return "Shift"
		KEY_CTRL:
			return "Ctrl"
		KEY_ENTER:
			return "Enter"
		_:
			return OS.get_keycode_string(code)


func _mouse_button_text(button_index: int) -> String:
	match button_index:
		MOUSE_BUTTON_LEFT:
			return "Botão esquerdo"
		MOUSE_BUTTON_RIGHT:
			return "Botão direito"
		MOUSE_BUTTON_MIDDLE:
			return "Botão do meio"
		MOUSE_BUTTON_WHEEL_UP:
			return "Roda para cima"
		MOUSE_BUTTON_WHEEL_DOWN:
			return "Roda para baixo"
		_:
			return "Botão %d" % button_index


func _joy_button_text(button_index: int) -> String:
	match button_index:
		JOY_BUTTON_A:
			return "Botão A"
		JOY_BUTTON_B:
			return "Botão B"
		JOY_BUTTON_X:
			return "Botão X"
		JOY_BUTTON_Y:
			return "Botão Y"
		JOY_BUTTON_BACK:
			return "Back"
		JOY_BUTTON_START:
			return "Start"
		JOY_BUTTON_LEFT_SHOULDER:
			return "LB"
		JOY_BUTTON_RIGHT_SHOULDER:
			return "RB"
		JOY_BUTTON_DPAD_UP:
			return "D-pad ↑"
		JOY_BUTTON_DPAD_DOWN:
			return "D-pad ↓"
		JOY_BUTTON_DPAD_LEFT:
			return "D-pad ←"
		JOY_BUTTON_DPAD_RIGHT:
			return "D-pad →"
		_:
			return "Botão %d" % button_index


func _joy_axis_text(axis: JoyAxis) -> String:
	match axis:
		JOY_AXIS_LEFT_X:
			return "Alavanca esquerda ←/→"
		JOY_AXIS_LEFT_Y:
			return "Alavanca esquerda ↑/↓"
		JOY_AXIS_RIGHT_X:
			return "Alavanca direita ←/→"
		JOY_AXIS_RIGHT_Y:
			return "Alavanca direita ↑/↓"
		JOY_AXIS_TRIGGER_LEFT:
			return "Gatilho esquerdo"
		JOY_AXIS_TRIGGER_RIGHT:
			return "Gatilho direito"
		_:
			return "Eixo %d" % axis


## "Restaurar padrão": volta os valores e atualiza os controles in-place.
func _on_reset() -> void:
	GameSettings.reset_to_defaults()
	_refresh_controls()


func _refresh_controls() -> void:
	if _resolution_option != null and is_instance_valid(_resolution_option):
		_resolution_option.selected = GameSettings.get_resolution()
	if _fullscreen_check != null and is_instance_valid(_fullscreen_check):
		_fullscreen_check.button_pressed = GameSettings.get_fullscreen()
	if _sens_slider != null and is_instance_valid(_sens_slider):
		_sens_slider.value = GameSettings.get_sensitivity()
		_sens_value.text = "%.1fx" % _sens_slider.value
	if _invert_check != null and is_instance_valid(_invert_check):
		_invert_check.button_pressed = GameSettings.get_invert_y()
	_refresh_volume(_master_slider, _master_value, GameSettings.get_master_volume())
	_refresh_volume(_music_slider, _music_value, GameSettings.get_music_volume())
	_refresh_volume(_sfx_slider, _sfx_value, GameSettings.get_sfx_volume())


func _refresh_volume(slider: HSlider, value_slot: Label, volume: float) -> void:
	if slider == null or not is_instance_valid(slider):
		return
	slider.set_value_no_signal(volume)
	value_slot.text = "%d%%" % roundi(volume * 100.0)


func _close() -> void:
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		_close()
		get_viewport().set_input_as_handled()
