extends Control

## Configurações do jogo — réplica EXATA do spec settings.html do criador
## (21/11/2026): layout de CARDS independentes (barra lateral + título +
## conteúdo), toggle switch, select de resolução com "Automática", sliders
## com acento laranja, chips de binding e páginas por dispositivo
## (Teclado/Mouse e Controle). Sem assets de madeira — todos os controles
## são StyleBoxFlat próprios. Escala: o HTML foi desenhado para ~1000 px de
## janela; a base do jogo é 640×360 ⇒ design px = HTML px ÷ 2.
## As opções aplicam e persistem na hora via GameSettings (sem aviso).
## AK-204: abre como OVERLAY (menu principal e pausa) e fecha por sinal.

signal closed

enum Page { VIDEO, AUDIO, CONTROL, KEYBOARD_BINDINGS, GAMEPAD_BINDINGS }

## Paleta do settings.html (÷2 já aplicado nas MEDIDAS; cores integrais).
const PANEL_BG := Color(0.137, 0.137, 0.153, 0.87)          # rgba(35,35,39,.87)
const PANEL_LIGHT_BG := Color(0.216, 0.216, 0.235, 0.72)    # rgba(55,55,60,.72)
const CARD_HOVER_BG := Color(0.839, 0.643, 0.294, 0.12)     # rgba(214,164,75,.12)
const WHITE := Color("f7f5ef")
const MUTED := Color("bdbbb5")
const ORANGE := Color("ff941f")
const YELLOW := Color("ffd166")
const BORDER := Color(1.0, 1.0, 1.0, 0.12)
const BORDER_HOVER := Color(1.0, 1.0, 1.0, 0.22)
const SELECT_BG := Color("343438")
const TOGGLE_OFF := Color("55555a")
const TOGGLE_ON := Color("c78b35")

## Linhas de binding POR DISPOSITIVO (rótulos do settings.html; valores
## lidos do InputMap — display-only, remapear = PD-21).
const KEYBOARD_ROWS: Array[Dictionary] = [
	{"label": "Movimentar para frente", "action": &"move_up"},
	{"label": "Movimentar para trás", "action": &"move_down"},
	{"label": "Esquivar", "action": &"dodge"},
	{"label": "Travar alvo", "action": &"lock_on"},
	{"label": "Interagir", "action": &"interact"},
	{"label": "Inventário", "action": &"open_inventory"},
	{"label": "Mapa", "action": &"open_map"},
	{"label": "Resumo", "action": &"open_summary"},
	{"label": "Pausar", "action": &"pause"},
]
const GAMEPAD_ROWS: Array[Dictionary] = [
	{"label": "Atacar", "action": &"attack"},
	{"label": "Defender", "action": &"block"},
	{"label": "Travar alvo", "action": &"lock_on"},
	{"label": "Esquivar / Cancelar", "action": &"dodge"},
	{"label": "Pular", "action": &"jump"},
	{"label": "Interagir", "action": &"interact"},
	{"label": "Inventário", "action": &"open_inventory"},
	{"label": "Mapa", "action": &"open_map"},
	{"label": "Pausar", "action": &"pause"},
]

var _current_page: Page = Page.VIDEO
var _pages_box: VBoxContainer
var _nav_buttons: Array[Button] = []


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	theme = UiTheme.get_theme()
	mouse_filter = Control.MOUSE_FILTER_STOP

	# Véu suave sobre a tela por baixo (gradiente 0.12→0.18 do HTML,
	# aproximado por um véu único).
	var veil := ColorRect.new()
	veil.color = Color(0.039, 0.047, 0.086, 0.15)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)

	var layout := Control.new()
	layout.set_anchors_preset(Control.PRESET_CENTER)
	layout.anchor_left = 0.5
	layout.anchor_right = 0.5
	layout.anchor_top = 0.5
	layout.anchor_bottom = 0.5
	layout.custom_minimum_size = Vector2(500, 312)
	layout.offset_left = -250
	layout.offset_right = 250
	layout.offset_top = -156
	layout.offset_bottom = 156
	layout.grow_horizontal = Control.GROW_DIRECTION_BOTH
	layout.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(layout)

	var hbox := HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	hbox.add_theme_constant_override("separation", 10)
	layout.add_child(hbox)

	hbox.add_child(_build_sidebar())
	hbox.add_child(_build_content())

	_show_page(Page.VIDEO)
	if not _nav_buttons.is_empty():
		_nav_buttons[0].grab_focus()


# ------------------------------------------------------------- barra lateral
func _build_sidebar() -> PanelContainer:
	var sidebar := PanelContainer.new()
	sidebar.custom_minimum_size = Vector2(112, 0)
	sidebar.add_theme_stylebox_override("panel", _panel_style())
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	sidebar.add_child(vbox)

	for entry: Dictionary in [
		{"label": "Vídeo", "page": Page.VIDEO},
		{"label": "Áudio", "page": Page.AUDIO},
		{"label": "Controle", "page": Page.CONTROL},
	]:
		var button := _nav_button(entry["label"])
		button.pressed.connect(_show_page.bind(entry["page"] as int))
		vbox.add_child(button)
		_nav_buttons.append(button)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(spacer)

	var divider := ColorRect.new()
	divider.color = BORDER
	divider.custom_minimum_size = Vector2(0, 1)
	vbox.add_child(divider)

	var back := _nav_button("← Voltar")
	back.add_theme_color_override("font_color", WHITE)
	back.add_theme_color_override("font_hover_color", YELLOW)
	back.alignment = HORIZONTAL_ALIGNMENT_CENTER
	back.pressed.connect(_close)
	vbox.add_child(back)
	return sidebar


func _nav_button(label: String) -> Button:
	var button := Button.new()
	button.text = label
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_override("font", UiTheme.get_button_font())
	button.add_theme_font_size_override("font_size", 8)
	var transparent := StyleBoxFlat.new()
	transparent.bg_color = Color(0, 0, 0, 0)
	transparent.set_corner_radius_all(3)
	transparent.content_margin_left = 7.0
	transparent.content_margin_right = 7.0
	transparent.content_margin_top = 6.0
	transparent.content_margin_bottom = 6.0
	var hover := transparent.duplicate() as StyleBoxFlat
	hover.bg_color = Color(1, 1, 1, 0.05)
	var active := transparent.duplicate() as StyleBoxFlat
	active.bg_color = Color(1, 1, 1, 0.09)
	button.add_theme_stylebox_override("normal", transparent)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", active)
	button.add_theme_stylebox_override("hover_pressed", active)
	# Foco preserva as margens (StyleBoxEmpty deslocaria o texto ao focar).
	var focus := transparent.duplicate() as StyleBoxFlat
	button.add_theme_stylebox_override("focus", focus)
	button.add_theme_color_override("font_color", MUTED)
	button.add_theme_color_override("font_hover_color", YELLOW)
	button.add_theme_color_override("font_pressed_color", YELLOW)
	button.add_theme_color_override("font_focus_color", MUTED)
	button.add_theme_color_override("font_hover_pressed_color", YELLOW)
	return button


# ---------------------------------------------------------- coluna direita
func _build_content() -> VBoxContainer:
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 9)

	# CARD 2 — título centralizado.
	var header := PanelContainer.new()
	header.custom_minimum_size = Vector2(0, 37)
	header.add_theme_stylebox_override("panel", _panel_style())
	var title := Label.new()
	title.text = "Configurações"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if UiTheme.get_title_font() != null:
		title.add_theme_font_override("font", UiTheme.get_title_font())
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color.WHITE)
	title.add_theme_constant_override("outline_size", 0)
	header.add_child(title)
	content.add_child(header)

	# CARD 3 — conteúdo (com rolagem vertical, como o overflow-y do HTML).
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _panel_style(16.0, 14.0))
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_style_scrollbar(scroll.get_v_scroll_bar())
	panel.add_child(scroll)
	_pages_box = VBoxContainer.new()
	_pages_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pages_box.add_theme_constant_override("separation", 0)
	scroll.add_child(_pages_box)
	content.add_child(panel)
	return content


func _panel_style(margin_h: float = 7.5, margin_v: float = 12.5) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL_BG
	style.border_color = BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = margin_h
	style.content_margin_right = margin_h
	style.content_margin_top = margin_v
	style.content_margin_bottom = margin_v
	return style


func _style_scrollbar(bar: VScrollBar) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0, 0, 0, 0.0)
	bar.add_theme_stylebox_override("scroll", track)
	var grabber := _circle_icon(Color(1, 1, 1, 0.28), 6)
	bar.add_theme_icon_override("grabber", grabber)
	bar.add_theme_icon_override("grabber_highlight", _circle_icon(YELLOW, 6))
	bar.add_theme_icon_override("grabber_pressed", _circle_icon(YELLOW, 6))


## Círculo sólido como ícone (grabber do slider/scrollbar) — sem assets.
func _circle_icon(color: Color, size: int) -> ImageTexture:
	var img := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	var radius := size / 2.0
	for y: int in size:
		for x: int in size:
			var dx := x + 0.5 - radius
			var dy := y + 0.5 - radius
			if dx * dx + dy * dy <= radius * radius:
				img.set_pixel(x, y, color)
	return ImageTexture.create_from_image(img)


# ----------------------------------------------------------------- páginas
func _show_page(page: Page) -> void:
	_current_page = page
	for child in _pages_box.get_children():
		child.queue_free()
	match page:
		Page.VIDEO:
			_build_video()
		Page.AUDIO:
			_build_audio()
		Page.CONTROL:
			_build_control()
		Page.KEYBOARD_BINDINGS:
			_build_bindings(KEYBOARD_ROWS, false)
		Page.GAMEPAD_BINDINGS:
			_build_bindings(GAMEPAD_ROWS, true)
	# Nav: amarelo + fundo só na página correspondente (ligações avançadas
	# deixam todas neutras, como no HTML).
	for i: int in _nav_buttons.size():
		var button := _nav_buttons[i]
		var active: bool = (i == 0 and page == Page.VIDEO) \
				or (i == 1 and page == Page.AUDIO) \
				or (i == 2 and page == Page.CONTROL)
		var normal := button.get_theme_stylebox("normal") as StyleBoxFlat
		normal.bg_color = Color(1, 1, 1, 0.09) if active else Color(0, 0, 0, 0)
		button.add_theme_color_override("font_color",
				YELLOW if active else MUTED)


func _description(text: String) -> Control:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font", UiTheme.get_body_font())
	label.add_theme_font_size_override("font_size", 7)
	label.add_theme_color_override("font_color", MUTED)
	# margin-bottom 12 do HTML.
	var holder := VBoxContainer.new()
	holder.add_theme_constant_override("separation", 0)
	holder.add_child(label)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 12)
	holder.add_child(spacer)
	return holder


## Linha .setting-row: info à esquerda (nome + descrição), controle à
## direita, borda inferior; min-height 36.
func _setting_row(name: String, description: String, control: Control) -> Control:
	var row := PanelContainer.new()
	row.custom_minimum_size = Vector2(0, 36)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0)
	style.border_color = BORDER
	style.border_width_bottom = 1
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	row.add_theme_stylebox_override("panel", style)
	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	row.add_child(hbox)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info.add_theme_constant_override("separation", 2)
	var name_label := Label.new()
	name_label.text = name
	name_label.add_theme_font_override("font", UiTheme.get_button_font())
	name_label.add_theme_font_size_override("font_size", 8)
	name_label.add_theme_color_override("font_color", WHITE)
	info.add_child(name_label)
	var desc_label := Label.new()
	desc_label.text = description
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_label.add_theme_font_override("font", UiTheme.get_body_font())
	desc_label.add_theme_font_size_override("font_size", 6)
	desc_label.add_theme_color_override("font_color", MUTED)
	info.add_child(desc_label)
	hbox.add_child(info)
	control.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(control)
	return row


## .panel-footer: "Configuração Padrão" alinhado à direita.
func _footer(handler: Callable) -> Control:
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 0)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)
	footer.add_child(_secondary_button("Configuração Padrão", handler))
	var holder := VBoxContainer.new()
	holder.add_theme_constant_override("separation", 0)
	var top := Control.new()
	top.custom_minimum_size = Vector2(0, 12)
	holder.add_child(top)
	holder.add_child(footer)
	return holder


## Botão secundário do HTML (borda fina, fundo translúcido — SEM madeira).
func _secondary_button(label: String, handler: Callable) -> Button:
	var button := Button.new()
	button.text = label
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_override("font", UiTheme.get_button_font())
	button.add_theme_font_size_override("font_size", 7)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(1, 1, 1, 0.04)
	normal.border_color = BORDER_HOVER
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(2)
	normal.content_margin_left = 9.0
	normal.content_margin_right = 9.0
	normal.content_margin_top = 5.0
	normal.content_margin_bottom = 5.0
	var hover := normal.duplicate() as StyleBoxFlat
	hover.border_color = YELLOW
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	# Foco preserva as margens (StyleBoxEmpty deslocaria o texto ao focar).
	var focus := normal.duplicate() as StyleBoxFlat
	focus.bg_color = Color(1, 1, 1, 0.04)
	button.add_theme_stylebox_override("focus", focus)
	button.add_theme_color_override("font_color", WHITE)
	button.add_theme_color_override("font_hover_color", YELLOW)
	button.add_theme_color_override("font_pressed_color", YELLOW)
	button.add_theme_color_override("font_focus_color", WHITE)
	button.add_theme_color_override("font_hover_pressed_color", YELLOW)
	button.pressed.connect(handler)
	return button


# ------------------------------------------------------------------- vídeo
func _build_video() -> void:
	_pages_box.add_child(_description(
			"Configure a resolução e o modo de exibição do jogo."))

	var option := OptionButton.new()
	option.custom_minimum_size = Vector2(90, 0)
	option.focus_mode = Control.FOCUS_ALL
	option.add_theme_font_override("font", UiTheme.get_body_font())
	option.add_theme_font_size_override("font_size", 7)
	var select_style := StyleBoxFlat.new()
	select_style.bg_color = SELECT_BG
	select_style.border_color = BORDER
	select_style.set_border_width_all(1)
	select_style.set_corner_radius_all(2)
	select_style.content_margin_left = 6.0
	select_style.content_margin_right = 6.0
	select_style.content_margin_top = 4.0
	select_style.content_margin_bottom = 4.0
	option.add_theme_stylebox_override("normal", select_style)
	option.add_theme_stylebox_override("hover", select_style)
	option.add_theme_stylebox_override("pressed", select_style)
	var focus_style := select_style.duplicate() as StyleBoxFlat
	focus_style.border_color = YELLOW
	option.add_theme_stylebox_override("focus", focus_style)
	option.add_theme_color_override("font_color", WHITE)
	option.add_theme_color_override("font_hover_color", WHITE)
	option.add_theme_color_override("font_pressed_color", WHITE)
	option.add_theme_color_override("font_focus_color", WHITE)
	option.add_theme_color_override("font_hover_pressed_color", WHITE)
	option.add_theme_icon_override("arrow", _arrow_icon(MUTED))
	for res: Vector2i in GameSettings.RESOLUTIONS:
		option.add_item("Automática" if res == Vector2i.ZERO
				else "%d × %d" % [res.x, res.y])
	option.selected = GameSettings.get_resolution()
	var popup := option.get_popup()
	var popup_style := StyleBoxFlat.new()
	popup_style.bg_color = SELECT_BG
	popup_style.border_color = BORDER
	popup_style.set_border_width_all(1)
	popup_style.set_corner_radius_all(2)
	popup_style.content_margin_left = 4.0
	popup_style.content_margin_top = 3.0
	popup_style.content_margin_bottom = 3.0
	popup.add_theme_stylebox_override("panel", popup_style)
	popup.add_theme_font_override("font", UiTheme.get_body_font())
	popup.add_theme_font_size_override("font_size", 7)
	popup.add_theme_color_override("font_color", WHITE)
	popup.add_theme_color_override("font_hover_color", YELLOW)
	popup.add_theme_color_override("font_focus_color", YELLOW)
	option.item_selected.connect(
			func(index: int) -> void: GameSettings.set_resolution(index))
	_pages_box.add_child(_setting_row("Resolução",
			"Auto utiliza a resolução atual do monitor.", option))

	_pages_box.add_child(_setting_row("Tela Cheia",
			"Executar o jogo em tela cheia.",
			_toggle(GameSettings.get_fullscreen(), _set_fullscreen)))

	_pages_box.add_child(_footer(func() -> void:
		GameSettings.set_resolution(GameSettings.AUTO_RESOLUTION_INDEX)
		GameSettings.set_fullscreen(GameSettings.DEFAULT_FULLSCREEN)
		_show_page(Page.VIDEO)))


## Toggle switch do HTML: trilha 23×12.5, botão branco 9.5, ON laranja.
func _toggle(initial: bool, handler: Callable) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(23, 12.5)
	var button := Button.new()
	button.toggle_mode = true
	button.button_pressed = initial
	button.set_anchors_preset(Control.PRESET_FULL_RECT)
	button.focus_mode = Control.FOCUS_ALL
	var off := StyleBoxFlat.new()
	off.bg_color = TOGGLE_OFF
	off.set_corner_radius_all(6)
	var on := off.duplicate() as StyleBoxFlat
	on.bg_color = TOGGLE_ON
	button.add_theme_stylebox_override("normal", off)
	button.add_theme_stylebox_override("hover", off)
	button.add_theme_stylebox_override("pressed", on)
	button.add_theme_stylebox_override("hover_pressed", on)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var knob := Panel.new()
	knob.size = Vector2(9.5, 9.5)
	knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var knob_style := StyleBoxFlat.new()
	knob_style.bg_color = Color.WHITE
	knob_style.set_corner_radius_all(5)
	knob.add_theme_stylebox_override("panel", knob_style)
	holder.add_child(button)
	holder.add_child(knob)
	var apply_knob := func(pressed: bool) -> void:
		knob.position = Vector2(12.0 if pressed else 1.5, 1.5)
	apply_knob.call(initial)
	button.toggled.connect(func(pressed: bool) -> void:
		apply_knob.call(pressed)
		handler.call(pressed))
	return holder


func _set_fullscreen(value: bool) -> void:
	GameSettings.set_fullscreen(value)


# ------------------------------------------------------------------- áudio
func _build_audio() -> void:
	_pages_box.add_child(_description(
			"Ajuste individualmente os volumes do jogo."))
	_pages_box.add_child(_setting_row("Volume Principal",
			"Volume geral de todo o áudio.",
			_audio_control(GameSettings.get_master_volume(),
					GameSettings.set_master_volume)))
	_pages_box.add_child(_setting_row("Música",
			"Volume de todas as músicas do jogo.",
			_audio_control(GameSettings.get_music_volume(),
					GameSettings.set_music_volume)))
	_pages_box.add_child(_setting_row("Efeitos Sonoros",
			"Sons de combate, movimentação e interação.",
			_audio_control(GameSettings.get_sfx_volume(),
					GameSettings.set_sfx_volume)))
	_pages_box.add_child(_footer(func() -> void:
		GameSettings.set_master_volume(1.0)
		GameSettings.set_music_volume(1.0)
		GameSettings.set_sfx_volume(1.0)
		_show_page(Page.AUDIO)))


## .audio-control: slider laranja + valor "100%" à direita.
func _audio_control(volume: float, setter: Callable) -> Control:
	var control := HBoxContainer.new()
	control.custom_minimum_size = Vector2(115, 0)
	control.add_theme_constant_override("separation", 7)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = volume
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.custom_minimum_size = Vector2(0, 12)
	slider.focus_mode = Control.FOCUS_ALL
	var track := StyleBoxFlat.new()
	track.bg_color = TOGGLE_OFF
	track.set_corner_radius_all(1)
	track.content_margin_top = 5.0
	track.content_margin_bottom = 5.0
	slider.add_theme_stylebox_override("slider", track)
	slider.add_theme_stylebox_override("grabber_area", StyleBoxEmpty.new())
	slider.add_theme_stylebox_override("grabber_area_highlight",
			StyleBoxEmpty.new())
	var grabber := _circle_icon(ORANGE, 10)
	slider.add_theme_icon_override("grabber", grabber)
	slider.add_theme_icon_override("grabber_highlight", grabber)
	slider.add_theme_icon_override("grabber_disabled", grabber)
	slider.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var value := Label.new()
	value.custom_minimum_size = Vector2(21, 0)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value.text = "%d%%" % roundi(volume * 100.0)
	value.add_theme_font_override("font", UiTheme.get_body_font())
	value.add_theme_font_size_override("font_size", 7)
	value.add_theme_color_override("font_color", WHITE)
	control.add_child(slider)
	control.add_child(value)
	slider.value_changed.connect(func(v: float) -> void:
		setter.call(v)
		value.text = "%d%%" % roundi(v * 100.0))
	return control


# ---------------------------------------------------------------- controle
func _build_control() -> void:
	_pages_box.add_child(_description(
			"Escolha o dispositivo cujas ações deseja personalizar."))
	var grid := HBoxContainer.new()
	grid.add_theme_constant_override("separation", 8)
	_pages_box.add_child(grid)
	var top := Control.new()
	top.custom_minimum_size = Vector2(0, 10)
	_pages_box.add_child(top)

	grid.add_child(_control_card("Teclado / Mouse",
			"Personalizar as teclas e ações do jogo.", Page.KEYBOARD_BINDINGS))
	grid.add_child(_control_card("Controle",
			"Personalizar os botões do controle.", Page.GAMEPAD_BINDINGS))


## Card .control-card clicável (título + descrição + "Configurar →").
func _control_card(title: String, subtitle: String, page: Page) -> Button:
	var button := Button.new()
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, 72)
	button.focus_mode = Control.FOCUS_ALL
	var normal := StyleBoxFlat.new()
	normal.bg_color = PANEL_LIGHT_BG
	normal.border_color = BORDER
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(4)
	normal.content_margin_left = 10.0
	normal.content_margin_right = 10.0
	normal.content_margin_top = 8.0
	normal.content_margin_bottom = 8.0
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = CARD_HOVER_BG
	hover.border_color = YELLOW
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	# Foco preserva as margens (StyleBoxEmpty deslocaria o texto ao focar).
	var card_focus := normal.duplicate() as StyleBoxFlat
	card_focus.border_color = YELLOW
	button.add_theme_stylebox_override("focus", card_focus)
	var box := MarginContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("margin_left", 10)
	box.add_theme_constant_override("margin_right", 10)
	box.add_theme_constant_override("margin_top", 8)
	box.add_theme_constant_override("margin_bottom", 8)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 3)
	box.add_child(inner)
	var strong := Label.new()
	strong.text = title
	strong.add_theme_font_override("font", UiTheme.get_button_font())
	strong.add_theme_font_size_override("font_size", 9)
	strong.add_theme_color_override("font_color", WHITE)
	inner.add_child(strong)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inner.add_child(spacer)
	var desc := Label.new()
	desc.text = subtitle
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_override("font", UiTheme.get_body_font())
	desc.add_theme_font_size_override("font_size", 6)
	desc.add_theme_color_override("font_color", MUTED)
	inner.add_child(desc)
	var action := Label.new()
	action.text = "Configurar →"
	action.add_theme_font_override("font", UiTheme.get_button_font())
	action.add_theme_font_size_override("font_size", 7)
	action.add_theme_color_override("font_color", YELLOW)
	inner.add_child(action)
	button.add_child(box)
	button.pressed.connect(_show_page.bind(page))
	return button


# ---------------------------------------------------------------- bindings
## Páginas de ligações por dispositivo (display-only — PD-21).
func _build_bindings(rows: Array[Dictionary], gamepad: bool) -> void:
	var back := _nav_button("← Voltar para Controle")
	back.add_theme_color_override("font_color", MUTED)
	back.add_theme_color_override("font_hover_color", YELLOW)
	back.add_theme_font_size_override("font_size", 7)
	# .binding-back do HTML: hover muda SÓ a cor — o stylebox de hover
	# preserva as margens do normal (StyleBoxEmpty deslocava o texto).
	var back_normal := back.get_theme_stylebox("normal") as StyleBoxFlat
	var back_hover := back_normal.duplicate() as StyleBoxFlat
	back_hover.bg_color = Color(0, 0, 0, 0)
	back.add_theme_stylebox_override("hover", back_hover)
	back.pressed.connect(_show_page.bind(Page.CONTROL))
	var back_holder := VBoxContainer.new()
	back_holder.add_theme_constant_override("separation", 0)
	back_holder.add_child(back)
	var bottom := Control.new()
	bottom.custom_minimum_size = Vector2(0, 6)
	back_holder.add_child(bottom)
	_pages_box.add_child(back_holder)

	_pages_box.add_child(_description(
			"Personalize os comandos do controle." if gamepad
			else "Personalize os comandos do teclado e mouse."))

	for entry: Dictionary in rows:
		_pages_box.add_child(_binding_row(entry["label"],
				_gamepad_binding(entry["action"]) if gamepad
				else _keyboard_binding(entry["action"])))

	_pages_box.add_child(_footer(func() -> void:
		# Sem remapeamento ainda (PD-21): reler o InputMap repõe os valores.
		_show_page(Page.GAMEPAD_BINDINGS if gamepad else Page.KEYBOARD_BINDINGS)))


func _binding_row(label: String, value: String) -> Control:
	var row := PanelContainer.new()
	row.custom_minimum_size = Vector2(0, 26)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0)
	style.border_color = BORDER
	style.border_width_bottom = 1
	row.add_theme_stylebox_override("panel", style)
	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	row.add_child(hbox)
	var name_label := Label.new()
	name_label.text = label
	name_label.add_theme_font_override("font", UiTheme.get_body_font())
	name_label.add_theme_font_size_override("font_size", 7)
	name_label.add_theme_color_override("font_color", WHITE)
	name_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(name_label)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(spacer)
	var chip := PanelContainer.new()
	chip.custom_minimum_size = Vector2(52, 0)
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var chip_style := StyleBoxFlat.new()
	chip_style.bg_color = Color(1, 1, 1, 0.06)
	chip_style.border_color = BORDER
	chip_style.set_border_width_all(1)
	chip_style.set_corner_radius_all(2)
	chip_style.content_margin_left = 6.0
	chip_style.content_margin_right = 6.0
	chip_style.content_margin_top = 3.0
	chip_style.content_margin_bottom = 3.0
	chip.add_theme_stylebox_override("panel", chip_style)
	var chip_label := Label.new()
	chip_label.text = value
	chip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chip_label.add_theme_font_override("font", UiTheme.get_button_font())
	chip_label.add_theme_font_size_override("font_size", 7)
	chip_label.add_theme_color_override("font_color", YELLOW)
	chip.add_child(chip_label)
	hbox.add_child(chip)
	return row


## Ligação de TECLADO/mouse para a ação — tecla tem prioridade (o HTML
## mostra a tecla; ações com mouse+tecla, como lock-on, exibem Q).
func _keyboard_binding(action: StringName) -> String:
	if not InputMap.has_action(action):
		return "—"
	var mouse := ""
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventKey:
			return _key_text(event as InputEventKey)
		if mouse.is_empty() and event is InputEventMouseButton:
			mouse = _mouse_short((event as InputEventMouseButton).button_index)
	return mouse if not mouse.is_empty() else "—"


## Ligação de CONTROLE para a ação (primeiro evento de joystick).
func _gamepad_binding(action: StringName) -> String:
	if not InputMap.has_action(action):
		return "—"
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventJoypadButton:
			return _joy_button_short((event as InputEventJoypadButton).button_index)
		if event is InputEventJoypadMotion:
			return _joy_axis_short((event as InputEventJoypadMotion).axis)
	return "—"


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


func _mouse_short(button_index: int) -> String:
	match button_index:
		MOUSE_BUTTON_LEFT:
			return "Mouse Esq."
		MOUSE_BUTTON_RIGHT:
			return "Mouse Dir."
		MOUSE_BUTTON_MIDDLE:
			return "Mouse Meio"
		MOUSE_BUTTON_WHEEL_UP:
			return "Roda ↑"
		MOUSE_BUTTON_WHEEL_DOWN:
			return "Roda ↓"
		_:
			return "Mouse %d" % button_index


func _joy_button_short(button_index: int) -> String:
	match button_index:
		JOY_BUTTON_A:
			return "A"
		JOY_BUTTON_B:
			return "B"
		JOY_BUTTON_X:
			return "X"
		JOY_BUTTON_Y:
			return "Y"
		JOY_BUTTON_BACK:
			return "Back"
		JOY_BUTTON_START:
			return "Start"
		JOY_BUTTON_LEFT_SHOULDER:
			return "LB"
		JOY_BUTTON_RIGHT_SHOULDER:
			return "RB"
		JOY_BUTTON_LEFT_STICK:
			return "L3"
		JOY_BUTTON_RIGHT_STICK:
			return "R3"
		JOY_BUTTON_DPAD_UP:
			return "Direcional ↑"
		JOY_BUTTON_DPAD_DOWN:
			return "Direcional ↓"
		JOY_BUTTON_DPAD_LEFT:
			return "Direcional ←"
		JOY_BUTTON_DPAD_RIGHT:
			return "Direcional →"
		_:
			return "Botão %d" % button_index


func _joy_axis_short(axis: JoyAxis) -> String:
	match axis:
		JOY_AXIS_LEFT_X:
			return "Analógico Esq. ←/→"
		JOY_AXIS_LEFT_Y:
			return "Analógico Esq. ↑/↓"
		JOY_AXIS_RIGHT_X:
			return "Analógico Dir. ←/→"
		JOY_AXIS_RIGHT_Y:
			return "Analógico Dir. ↑/↓"
		JOY_AXIS_TRIGGER_LEFT:
			return "LT"
		JOY_AXIS_TRIGGER_RIGHT:
			return "RT"
		_:
			return "Eixo %d" % axis


## Seta do OptionButton desenhada (triângulo) — sem depender de tema.
func _arrow_icon(color: Color) -> ImageTexture:
	var img := Image.create_empty(8, 8, false, Image.FORMAT_RGBA8)
	for y: int in range(2, 6):
		for x: int in range(y - 2, 8 - (y - 2)):
			img.set_pixel(x, y, color)
	return ImageTexture.create_from_image(img)


func _close() -> void:
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		_close()
		get_viewport().set_input_as_handled()
