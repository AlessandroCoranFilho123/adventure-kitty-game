class_name SummaryUi
extends CanvasLayer

## Tela de resumo — réplica EXATA do spec resumo.html do criador
## (21/11/2026, G48 item 6): painel escuro com "RESUMO" em Cinzel
## centralizado, linhas rótulo → valor (destaque laranja-claro em Vida e
## EXP) e botão "Voltar" centralizado. Sem assets de madeira (StyleBoxFlat;
## escala = HTML px ÷ 2, base 640×360). Exibe somente dados realmente
## calculados pelo jogo. Aberta via Tab (gameplay) ou da pausa; voltar
## retorna ao estado anterior.

signal closed

const PANEL_BG := Color(0.075, 0.071, 0.063, 0.91)        # rgba(19,18,16,.91)
const BORDER := Color(0.863, 0.773, 0.616, 0.25)          # rgba(220,197,157,.25)
const BORDER_ROW := Color(0.863, 0.773, 0.616, 0.12)
const WHITE := Color("f5f1e9")
const MUTED := Color("bdb6a9")
const ORANGE := Color("ff941f")
const ORANGE_LIGHT := Color("ffb45e")

var _root: Control
var _stats: VBoxContainer
var _back_button: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.theme = UiTheme.get_theme()
	add_child(_root)
	# Véu do resumo.html (gradiente .48→.68, aproximado).
	var veil := ColorRect.new()
	veil.color = Color(0.031, 0.027, 0.024, 0.58)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(veil)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -213
	panel.offset_right = 213
	panel.offset_top = -140
	panel.offset_bottom = 140
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = PANEL_BG
	panel_style.border_color = BORDER
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(4)
	panel_style.content_margin_left = 18.0
	panel_style.content_margin_right = 18.0
	panel_style.content_margin_top = 15.0
	panel_style.content_margin_bottom = 11.0
	panel.add_theme_stylebox_override("panel", panel_style)
	_root.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 0)
	panel.add_child(vbox)

	# Header centrado com borda inferior.
	var header := VBoxContainer.new()
	header.alignment = BoxContainer.ALIGNMENT_CENTER
	var bottom_margin := MarginContainer.new()
	bottom_margin.add_theme_constant_override("margin_left", 0)
	bottom_margin.add_theme_constant_override("margin_right", 0)
	bottom_margin.add_theme_constant_override("margin_bottom", 12)
	var title := Label.new()
	title.text = "RESUMO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if UiTheme.get_title_font() != null:
		title.add_theme_font_override("font", UiTheme.get_title_font())
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", WHITE)
	title.add_theme_constant_override("outline_size", 0)
	title.custom_minimum_size = Vector2(0, 22)
	bottom_margin.add_child(title)
	header.add_child(bottom_margin)
	var header_border := ColorRect.new()
	header_border.color = BORDER
	header_border.custom_minimum_size = Vector2(0, 1)
	header.add_child(header_border)
	var header_gap := Control.new()
	header_gap.custom_minimum_size = Vector2(0, 12)
	header.add_child(header_gap)
	vbox.add_child(header)

	_stats = VBoxContainer.new()
	_stats.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(_stats)

	# Footer: "Voltar" centralizado com borda superior.
	var footer_border := ColorRect.new()
	footer_border.color = BORDER
	footer_border.custom_minimum_size = Vector2(0, 1)
	vbox.add_child(footer_border)
	var footer := VBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	var footer_margin := MarginContainer.new()
	footer_margin.add_theme_constant_override("margin_top", 8)
	footer.add_child(footer_margin)
	_back_button = Button.new()
	_back_button.text = "Voltar"
	_back_button.custom_minimum_size = Vector2(75, 0)
	_back_button.focus_mode = Control.FOCUS_ALL
	_back_button.add_theme_font_override("font", UiTheme.get_button_font())
	_back_button.add_theme_font_size_override("font_size", 7)
	var back_normal := StyleBoxFlat.new()
	back_normal.bg_color = Color(1.0, 0.580, 0.122, 0.08)
	back_normal.border_color = Color(1.0, 0.580, 0.122, 0.45)
	back_normal.set_border_width_all(1)
	back_normal.set_corner_radius_all(2)
	back_normal.content_margin_left = 12.5
	back_normal.content_margin_right = 12.5
	back_normal.content_margin_top = 5.0
	back_normal.content_margin_bottom = 5.0
	var back_hover := back_normal.duplicate() as StyleBoxFlat
	back_hover.bg_color = Color(1.0, 0.580, 0.122, 0.16)
	back_hover.border_color = ORANGE
	var back_focus := back_hover.duplicate() as StyleBoxFlat
	_back_button.add_theme_stylebox_override("normal", back_normal)
	_back_button.add_theme_stylebox_override("hover", back_hover)
	_back_button.add_theme_stylebox_override("pressed", back_hover)
	_back_button.add_theme_stylebox_override("focus", back_focus)
	_back_button.add_theme_color_override("font_color", WHITE)
	_back_button.add_theme_color_override("font_hover_color", ORANGE_LIGHT)
	_back_button.add_theme_color_override("font_pressed_color", ORANGE_LIGHT)
	_back_button.add_theme_color_override("font_focus_color", ORANGE_LIGHT)
	_back_button.add_theme_color_override("font_hover_pressed_color", ORANGE_LIGHT)
	_back_button.pressed.connect(func() -> void:
		visible = false
		closed.emit())
	back_button_center(footer_margin)
	vbox.add_child(footer)


func back_button_center(parent: MarginContainer) -> void:
	var center := CenterContainer.new()
	parent.add_child(center)
	center.add_child(_back_button)


## `data`: {hearts_current, hearts_max, xp, playtime, location, progress,
## items, enemies_defeated}
func open(data: Dictionary) -> void:
	for child in _stats.get_children():
		child.queue_free()
	# G49 item 6: EXATAMENTE as 5 linhas do resumo.html.
	# G50 item 1: vida = a QUANTIDADE TOTAL de corações (não o HP atual).
	_add_stat("Vida", "%d Corações" % int(data.get("hearts_max", 0)), true)
	_add_stat("EXP TOTAL", str(int(data.get("xp", 0.0))), true)
	_add_stat("Tempo de jogo", str(data.get("playtime", "—")), false)
	_add_stat("Localização", str(data.get("location", "—")), false)
	_add_stat("Progresso", str(data.get("progress", "—")), false)
	visible = true
	# AK-023: foco inicial navegável (o grab_focus no _ready era inócuo —
	# o painel ainda estava invisível).
	_back_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	# AK-205: Start/Esc fecham o resumo em qualquer modo de abertura —
	# aberto pela pausa, devolve à pausa; aberto no gameplay, retoma.
	if event.is_action_pressed("open_summary") or event.is_action_pressed("ui_cancel") \
			or event.is_action_pressed("pause"):
		visible = false
		closed.emit()
		get_viewport().set_input_as_handled()


## Linha .summary-row: rótulo à esquerda (muted), valor à direita (branco;
## highlight = laranja-claro em Vida/EXP — resumo.html).
func _add_stat(label_text: String, value: String, highlight: bool) -> void:
	var row := PanelContainer.new()
	row.custom_minimum_size = Vector2(0, 33)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0)
	style.border_color = BORDER_ROW
	style.border_width_bottom = 1
	row.add_theme_stylebox_override("panel", style)
	var hbox := HBoxContainer.new()
	row.add_child(hbox)
	var label := Label.new()
	label.text = label_text
	label.add_theme_font_override("font", UiTheme.get_button_font())
	label.add_theme_font_size_override("font_size", 8)
	label.add_theme_color_override("font_color", MUTED)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(label)
	# Coluna do valor: segunda metade da linha, valor ALINHADO À ESQUERDA
	# (o grid 1fr/1fr do HTML — não gruda na borda direita).
	var value_label := Label.new()
	value_label.text = value
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	value_label.add_theme_font_override("font", UiTheme.get_button_font())
	value_label.add_theme_font_size_override("font_size", 8)
	value_label.add_theme_color_override("font_color",
			ORANGE_LIGHT if highlight else WHITE)
	value_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	value_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(value_label)
	_stats.add_child(row)
