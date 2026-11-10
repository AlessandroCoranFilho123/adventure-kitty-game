extends Control

## Configurações do jogo (implementação real, persistida em
## user://settings.cfg via GameSettings): sensibilidade da câmera e
## inversão do eixo Y. Novas opções entram por esta tela.

## AK-204: a tela abre como OVERLAY dentro do menu principal (layer
## própria) e fecha por sinal — sem trocar/recarregar cenas.
signal closed


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	theme = UiTheme.get_theme()
	UiTheme.make_dim(self)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -220
	panel.offset_right = 220
	panel.offset_top = -150
	panel.offset_bottom = 150
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	vbox.add_child(UiTheme.make_title("Configurações", 26))

	# Sensibilidade da câmera.
	var sens_label := Label.new()
	sens_label.text = "Sensibilidade da câmera"
	vbox.add_child(sens_label)
	var sens_row := HBoxContainer.new()
	sens_row.add_theme_constant_override("separation", 10)
	vbox.add_child(sens_row)
	var slider := HSlider.new()
	slider.min_value = 0.2
	slider.max_value = 3.0
	slider.step = 0.1
	slider.value = GameSettings.get_sensitivity()
	slider.custom_minimum_size = Vector2(260, 20)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sens_row.add_child(slider)
	var sens_value := Label.new()
	sens_value.text = "%.1fx" % slider.value
	sens_value.custom_minimum_size = Vector2(50, 0)
	sens_row.add_child(sens_value)
	slider.value_changed.connect(func(value: float) -> void:
		GameSettings.set_sensitivity(value)
		sens_value.text = "%.1fx" % value)

	# Inversão do eixo Y.
	var invert := CheckBox.new()
	invert.text = "Inverter eixo Y da câmera"
	invert.button_pressed = GameSettings.get_invert_y()
	invert.toggled.connect(func(pressed: bool) -> void: GameSettings.set_invert_y(pressed))
	vbox.add_child(invert)

	var hint := Label.new()
	hint.text = "As opções são salvas automaticamente."
	hint.add_theme_color_override("font_color", UiTheme.WOOD_TEXT_DIM)  # AK-115
	hint.add_theme_font_size_override("font_size", 11)
	vbox.add_child(hint)

	var back := Button.new()
	back.text = "Voltar"
	back.pressed.connect(_close)
	vbox.add_child(back)
	# AK-023: foco inicial no primeiro controle (setas ajustam o slider,
	# Tab/controle avançam até Voltar).
	slider.grab_focus()


func _close() -> void:
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		_close()
		get_viewport().set_input_as_handled()
