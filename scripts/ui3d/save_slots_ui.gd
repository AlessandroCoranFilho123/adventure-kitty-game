class_name SaveSlotsUi
extends CanvasLayer

## Seleção dos três slots de save — réplica do spec newGame.html do criador
## (21/11/2026, G45): card de título "Selecionar Jogo", 3 slots empilhados
## (SELEÇÃO por destaque — o slot escolhido fica laranja) e barra de ações
## "‹ Voltar" / "Iniciar Jornada". Sem assets de madeira (StyleBoxFlat;
## escala = HTML px ÷ 2, base 640×360). Modos:
## - NEW: escolher slot para um novo jogo (ocupado exige confirmação).
## - LOAD: carregar um slot existente (vazios não selecionáveis).
## - MANAGE: gerenciar — carregar ou excluir com confirmação.
##
## Emite slot_chosen(slot) ao concluir ou canceled ao voltar.

enum Mode { NEW, LOAD, MANAGE }

signal slot_chosen(slot: int)
signal canceled

## Paleta do newGame.html.
const PANEL_BG := Color(0.075, 0.071, 0.063, 0.82)         # rgba(19,18,16,.82)
const PANEL_HOVER_BG := Color(0.153, 0.137, 0.114, 0.88)   # rgba(39,35,29,.88)
const SLOT_SELECTED_BG := Color(0.255, 0.180, 0.098, 0.88) # rgba(65,46,25,.88)
const BORDER := Color(0.863, 0.773, 0.616, 0.25)           # rgba(220,197,157,.25)
const BORDER_HOVER := Color(1.0, 0.706, 0.369, 0.65)       # rgba(255,180,94,.65)
const WHITE := Color("f5f1e9")
const MUTED := Color("bdb6a9")
const ORANGE := Color("ff941f")
const ORANGE_LIGHT := Color("ffb45e")
const PRIMARY_TEXT := Color("21170d")

var mode: Mode = Mode.LOAD

var _slots_box: VBoxContainer
var _slot_views: Array[Dictionary] = []
var _selected_slot: int = -1
var _primary: Button
var _back: Button
var _confirm: PanelContainer
var _confirm_blocker: ColorRect
var _confirm_label: Label
var _pending_action: Callable


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = UiTheme.get_theme()
	# AK-100: o root engole mouse/teclado (STOP) para nada vazar ao menu.
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)

	# Véu do newGame.html (gradientes escuros sobre o fundo, aproximados).
	var veil := ColorRect.new()
	veil.color = Color(0.039, 0.035, 0.031, 0.5)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(veil)

	var content := VBoxContainer.new()
	content.anchor_left = 0.5
	content.anchor_right = 0.5
	content.anchor_top = 0.5
	content.anchor_bottom = 0.5
	content.offset_left = -190
	content.offset_right = 190
	content.grow_horizontal = Control.GROW_DIRECTION_BOTH
	content.grow_vertical = Control.GROW_DIRECTION_BOTH
	content.add_theme_constant_override("separation", 11)
	root.add_child(content)

	content.add_child(_build_title_card())
	var slots := VBoxContainer.new()
	slots.add_theme_constant_override("separation", 7)
	content.add_child(slots)
	_slots_box = slots

	content.add_child(_build_actions())
	content.add_child(_build_hint())
	_primary.text = "Iniciar Jornada" if mode == Mode.NEW else "Carregar"

	_confirm = _make_confirm(root)

	_rebuild_slots()
	# G52: sons de hover nos slots e botões.
	for node: Node in find_children("*", "Button", true, false):
		UiTheme.add_button_sounds(node as Button)


# ------------------------------------------------------------------ título
func _build_title_card() -> PanelContainer:
	var card := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL_BG
	style.border_color = BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 15.0
	style.content_margin_right = 15.0
	style.content_margin_top = 11.0
	style.content_margin_bottom = 10.0
	card.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	card.add_child(box)
	var title := Label.new()
	title.text = "Selecionar Jogo"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if UiTheme.get_title_font() != null:
		title.add_theme_font_override("font", UiTheme.get_title_font())
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", WHITE)
	title.add_theme_constant_override("outline_size", 0)
	box.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Escolha um espaço para sua jornada"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_override("font", UiTheme.get_body_font())
	subtitle.add_theme_font_size_override("font_size", 7)
	subtitle.add_theme_color_override("font_color", MUTED)
	box.add_child(subtitle)
	return card


# ------------------------------------------------------------------- slots
func _build_actions() -> Control:
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 0)
	# "‹ Voltar" à esquerda (holder expande) empurra a primária à direita.
	var back_holder := VBoxContainer.new()
	back_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(back_holder)
	var back := Button.new()
	back.text = "‹ Voltar"
	back.focus_mode = Control.FOCUS_ALL
	back.alignment = HORIZONTAL_ALIGNMENT_LEFT
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back.add_theme_font_override("font", UiTheme.get_button_font())
	back.add_theme_font_size_override("font_size", 8)
	var transparent := StyleBoxFlat.new()
	transparent.bg_color = Color(0, 0, 0, 0)
	transparent.content_margin_left = 2.0
	transparent.content_margin_right = 2.0
	transparent.content_margin_top = 5.0
	transparent.content_margin_bottom = 5.0
	var focus := transparent.duplicate() as StyleBoxFlat
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		back.add_theme_stylebox_override(state, transparent)
	back.add_theme_stylebox_override("focus", focus)
	back.add_theme_color_override("font_color", WHITE)
	back.add_theme_color_override("font_hover_color", ORANGE_LIGHT)
	back.add_theme_color_override("font_pressed_color", ORANGE_LIGHT)
	back.add_theme_color_override("font_focus_color", WHITE)
	back.add_theme_color_override("font_hover_pressed_color", ORANGE_LIGHT)
	back.pressed.connect(func() -> void: canceled.emit())
	back_holder.add_child(back)
	_back = back
	_primary = Button.new()
	_primary.focus_mode = Control.FOCUS_ALL
	_primary.add_theme_font_override("font", UiTheme.get_button_font())
	_primary.add_theme_font_size_override("font_size", 8)
	var primary_normal := StyleBoxFlat.new()
	primary_normal.bg_color = ORANGE
	primary_normal.set_corner_radius_all(2)
	primary_normal.content_margin_left = 12.5
	primary_normal.content_margin_right = 12.5
	primary_normal.content_margin_top = 6.5
	primary_normal.content_margin_bottom = 6.5
	var primary_hover := primary_normal.duplicate() as StyleBoxFlat
	primary_hover.bg_color = ORANGE_LIGHT
	var primary_disabled := primary_normal.duplicate() as StyleBoxFlat
	primary_disabled.bg_color = Color(ORANGE.r, ORANGE.g, ORANGE.b, 0.4)
	_primary.add_theme_stylebox_override("normal", primary_normal)
	_primary.add_theme_stylebox_override("hover", primary_hover)
	_primary.add_theme_stylebox_override("pressed", primary_hover)
	_primary.add_theme_stylebox_override("disabled", primary_disabled)
	var primary_focus := primary_normal.duplicate() as StyleBoxFlat
	_primary.add_theme_stylebox_override("focus", primary_focus)
	_primary.add_theme_color_override("font_color", PRIMARY_TEXT)
	_primary.add_theme_color_override("font_hover_color", PRIMARY_TEXT)
	_primary.add_theme_color_override("font_pressed_color", PRIMARY_TEXT)
	_primary.add_theme_color_override("font_focus_color", PRIMARY_TEXT)
	_primary.add_theme_color_override("font_hover_pressed_color", PRIMARY_TEXT)
	_primary.add_theme_color_override("font_disabled_color",
			Color(PRIMARY_TEXT.r, PRIMARY_TEXT.g, PRIMARY_TEXT.b, 0.4))
	_primary.pressed.connect(_start)
	actions.add_child(_primary)
	return actions


func _build_hint() -> Control:
	var hint := Label.new()
	hint.text = "Selecione um espaço para continuar"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_override("font", UiTheme.get_body_font())
	hint.add_theme_font_size_override("font_size", 6)
	hint.add_theme_color_override("font_color", Color(0.961, 0.945, 0.914, 0.55))
	var holder := VBoxContainer.new()
	holder.add_theme_constant_override("separation", 0)
	var top := Control.new()
	top.custom_minimum_size = Vector2(0, 8)
	holder.add_child(top)
	holder.add_child(hint)
	return holder


func _rebuild_slots() -> void:
	for view: Dictionary in _slot_views:
		(view["button"] as Button).queue_free()
	_slot_views.clear()
	_selected_slot = -1
	for slot: int in SaveManager.SLOT_COUNT:
		var view := _make_slot_view(slot)
		_slots_box.add_child(view["button"])
		_slot_views.append(view)
	_select_first_usable()


func _slot_info(slot: int) -> Dictionary:
	return SaveManager.slot_info(slot)


## O slot é utilizável pela AÇÃO da tela? NEW seleciona qualquer (vazio ou
## sobrescrita); LOAD/MANAGE só jogos existentes legíveis (AK-033/133).
func _slot_selectable(slot: int) -> bool:
	if mode == Mode.NEW:
		return true
	var info := _slot_info(slot)
	return info.get("exists", false) and not info.get("corrupted", false)


func _select_first_usable() -> void:
	for view: Dictionary in _slot_views:
		var slot: int = view["slot"]
		if _slot_selectable(slot):
			_select_slot(slot)
			return
	_select_slot(-1)


func _select_slot(slot: int) -> void:
	_selected_slot = slot
	for view: Dictionary in _slot_views:
		var selected: bool = view["slot"] == slot
		var normal := view["normal"] as StyleBoxFlat
		normal.bg_color = SLOT_SELECTED_BG if selected else PANEL_BG
		normal.border_color = ORANGE if selected else BORDER
		# Hover/focus acompanham a seleção (o slot selecionado não "desliga"
		# quando o mouse passa por cima).
		var hover := view["hover"] as StyleBoxFlat
		hover.bg_color = SLOT_SELECTED_BG if selected else PANEL_HOVER_BG
		hover.border_color = ORANGE if selected else BORDER_HOVER
		var focus := view["focus"] as StyleBoxFlat
		focus.bg_color = normal.bg_color
		focus.border_color = normal.border_color
		var marker := view["marker"] as ColorRect
		marker.visible = selected
		var number_box := view["number_box"] as PanelContainer
		var number_style := number_box.get_theme_stylebox("panel") as StyleBoxFlat
		number_style.border_color = ORANGE if selected \
				else Color(0.863, 0.773, 0.616, 0.3)
		number_style.bg_color = Color(1.0, 0.580, 0.122, 0.10) if selected \
				else Color(0, 0, 0, 0)
		var status := view["status"] as Label
		status.text = "Selecionado" if selected else view["idle_status"]
		status.add_theme_color_override("font_color",
				ORANGE_LIGHT if selected else MUTED)
	if _primary != null:
		_primary.disabled = slot == -1


func _make_slot_view(slot: int) -> Dictionary:
	var info := _slot_info(slot)
	var exists: bool = info.get("exists", false)
	var corrupted: bool = info.get("corrupted", false)
	var usable: bool = exists and not corrupted

	var button := Button.new()
	button.custom_minimum_size = Vector2(0, 56)
	button.focus_mode = Control.FOCUS_ALL
	button.set_meta("slot_index", slot)
	var normal := StyleBoxFlat.new()
	normal.bg_color = PANEL_BG
	normal.border_color = BORDER
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(4)
	normal.content_margin_left = 11.5
	normal.content_margin_right = 11.5
	normal.content_margin_top = 8.5
	normal.content_margin_bottom = 8.5
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = PANEL_HOVER_BG
	hover.border_color = BORDER_HOVER
	var focus := normal.duplicate() as StyleBoxFlat
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	# Foco preserva as margens — só o destaque é do estado selecionado.
	button.add_theme_stylebox_override("focus", focus)
	button.add_theme_color_override("font_color", WHITE)
	button.add_theme_color_override("font_hover_color", WHITE)
	button.add_theme_color_override("font_focus_color", WHITE)

	# Barra interna à esquerda do slot selecionado (box-shadow inset).
	var marker := ColorRect.new()
	marker.color = ORANGE
	marker.size = Vector2(2, 0)
	marker.anchor_top = 0.0
	marker.anchor_bottom = 1.0
	marker.offset_left = 0
	marker.offset_right = 2
	marker.visible = false
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(marker)

	var row := MarginContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("margin_left", 11.5)
	row.add_theme_constant_override("margin_right", 11.5)
	row.add_theme_constant_override("margin_top", 8.5)
	row.add_theme_constant_override("margin_bottom", 8.5)
	button.add_child(row)
	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 11)
	row.add_child(hbox)

	var number_box := PanelContainer.new()
	number_box.custom_minimum_size = Vector2(29, 29)
	number_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	number_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var number_style := StyleBoxFlat.new()
	number_style.bg_color = Color(0, 0, 0, 0)
	number_style.border_color = Color(0.863, 0.773, 0.616, 0.3)
	number_style.set_border_width_all(1)
	number_style.set_corner_radius_all(3)
	number_box.add_theme_stylebox_override("panel", number_style)
	var number_label := Label.new()
	number_label.text = "%02d" % (slot + 1)
	number_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if UiTheme.get_title_font() != null:
		number_label.add_theme_font_override("font", UiTheme.get_title_font())
	number_label.add_theme_font_size_override("font_size", 12)
	number_label.add_theme_color_override("font_color", ORANGE_LIGHT)
	number_box.add_child(number_label)
	hbox.add_child(number_box)

	var info_box := VBoxContainer.new()
	info_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info_box.add_theme_constant_override("separation", 3)
	var name_label := Label.new()
	var desc_label := Label.new()
	if corrupted:
		name_label.text = "Slot %d" % (slot + 1)
		desc_label.text = "Ilegível — sobrescrever exige confirmação."
	elif exists:
		name_label.text = str(info.get("character", "Neko"))
		desc_label.text = "%s · %s · Tempo de jogo: %s · Salvo em %s" % [
			str(info["location"]), str(info["progress"]),
			str(info["playtime"]), str(info["saved_at"]),
		]
	else:
		name_label.text = "Novo Jogo"
		desc_label.text = "Espaço disponível para uma nova jornada"
	for label: Label in [name_label, desc_label]:
		label.add_theme_font_override("font", UiTheme.get_body_font())
		label.add_theme_color_override("font_color", WHITE)
		label.add_theme_color_override("font_focus_color", WHITE)
	if UiTheme.get_title_font() != null:
		name_label.add_theme_font_override("font", UiTheme.get_title_font())
	name_label.add_theme_font_size_override("font_size", 9)
	desc_label.add_theme_font_size_override("font_size", 7)
	desc_label.add_theme_color_override("font_color", MUTED)
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_box.add_child(name_label)
	info_box.add_child(desc_label)
	hbox.add_child(info_box)

	var right_box := VBoxContainer.new()
	right_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	right_box.add_theme_constant_override("separation", 2)
	var status := Label.new()
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status.add_theme_font_override("font", UiTheme.get_button_font())
	status.add_theme_font_size_override("font_size", 6)
	status.add_theme_color_override("font_color", MUTED)
	right_box.add_child(status)
	if mode == Mode.MANAGE and usable:
		var delete := Button.new()
		delete.text = "Excluir"
		delete.focus_mode = Control.FOCUS_ALL
		delete.add_theme_font_override("font", UiTheme.get_body_font())
		delete.add_theme_font_size_override("font_size", 7)
		var delete_style := StyleBoxFlat.new()
		delete_style.bg_color = Color(0, 0, 0, 0)
		delete_style.content_margin_left = 2.0
		delete_style.content_margin_right = 2.0
		delete_style.content_margin_top = 2.0
		delete_style.content_margin_bottom = 2.0
		var delete_focus := delete_style.duplicate() as StyleBoxFlat
		for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
			delete.add_theme_stylebox_override(state, delete_style)
		delete.add_theme_stylebox_override("focus", delete_focus)
		delete.add_theme_color_override("font_color", MUTED)
		delete.add_theme_color_override("font_hover_color", ORANGE_LIGHT)
		delete.add_theme_color_override("font_pressed_color", ORANGE_LIGHT)
		delete.add_theme_color_override("font_focus_color", MUTED)
		delete.pressed.connect(_confirm_delete.bind(slot))
		right_box.add_child(delete)
	hbox.add_child(right_box)

	var idle_status := "Vazio"
	if corrupted:
		idle_status = "Corrompido"
	elif exists:
		idle_status = "Salvo"

	button.pressed.connect(_on_slot_pressed.bind(slot))
	return {
		"button": button, "slot": slot, "normal": normal, "hover": hover,
		"focus": focus, "marker": marker, "number_box": number_box,
		"status": status, "idle_status": idle_status,
	}


## Clique num slot: só seleciona se for utilizável pela ação da tela.
func _on_slot_pressed(slot: int) -> void:
	if _slot_selectable(slot):
		_select_slot(slot)


# --------------------------------------------------------- escolha/início
func _start() -> void:
	if _selected_slot == -1:
		return
	if mode == Mode.NEW:
		var info := _slot_info(_selected_slot)
		if info.get("corrupted", false):
			_show_confirm("Este slot está corrompido. Sobrescrever mesmo assim?",
					func() -> void: slot_chosen.emit(_selected_slot))
			return
		if info.get("exists", false):
			_show_confirm("Este slot já tem um jogo salvo. Sobrescrever?",
					func() -> void: slot_chosen.emit(_selected_slot))
			return
	slot_chosen.emit(_selected_slot)


func _confirm_delete(slot: int) -> void:
	_show_confirm("Excluir definitivamente o jogo do Slot %d?" % (slot + 1),
			func() -> void:
				SaveManager.delete_slot(slot)
				_rebuild_slots())


## AK-144: a confirmação ganhou BLOQUEADOR de tela inteira — nada fora do
## diálogo recebe clique enquanto ela está aberta.
func _make_confirm(parent: Control) -> PanelContainer:
	_confirm_blocker = ColorRect.new()
	_confirm_blocker.color = Color(0, 0, 0, 0.5)
	_confirm_blocker.set_anchors_preset(Control.PRESET_FULL_RECT)
	_confirm_blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_blocker.visible = false
	parent.add_child(_confirm_blocker)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.visible = false
	parent.add_child(panel)
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL_BG
	style.border_color = BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 16.0
	style.content_margin_right = 16.0
	style.content_margin_top = 14.0
	style.content_margin_bottom = 14.0
	panel.add_theme_stylebox_override("panel", style)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)
	_confirm_label = Label.new()
	_confirm_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm_label.custom_minimum_size = Vector2(380, 0)
	_confirm_label.add_theme_font_override("font", UiTheme.get_body_font())
	_confirm_label.add_theme_font_size_override("font_size", 8)
	_confirm_label.add_theme_color_override("font_color", WHITE)
	vbox.add_child(_confirm_label)
	# G47: botões um pouco mais abaixo, sem espaço em branco sob eles.
	var button_margin := MarginContainer.new()
	button_margin.add_theme_constant_override("margin_top", 8)
	vbox.add_child(button_margin)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 12)
	button_margin.add_child(buttons)
	var yes := _flat_text_button("Confirmar", ORANGE_LIGHT)
	yes.pressed.connect(func() -> void: _close_confirm(true))
	buttons.add_child(yes)
	var no := _flat_text_button("Cancelar", WHITE)
	no.pressed.connect(func() -> void: _close_confirm(false))
	buttons.add_child(no)
	return panel


## Botão de texto do diálogo (sem madeira; hover amarelo, margens fixas).
func _flat_text_button(label: String, color: Color) -> Button:
	var button := Button.new()
	button.text = label
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_override("font", UiTheme.get_button_font())
	button.add_theme_font_size_override("font_size", 8)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1, 1, 1, 0.04)
	style.border_color = Color(1, 1, 1, 0.22)
	style.set_border_width_all(1)
	style.set_corner_radius_all(2)
	style.content_margin_left = 9.0
	style.content_margin_right = 9.0
	style.content_margin_top = 5.0
	style.content_margin_bottom = 5.0
	var hover := style.duplicate() as StyleBoxFlat
	hover.border_color = ORANGE_LIGHT
	var focus := style.duplicate() as StyleBoxFlat
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_stylebox_override("focus", focus)
	button.add_theme_color_override("font_color", color)
	button.add_theme_color_override("font_hover_color", ORANGE_LIGHT)
	button.add_theme_color_override("font_pressed_color", ORANGE_LIGHT)
	button.add_theme_color_override("font_focus_color", color)
	button.add_theme_color_override("font_hover_pressed_color", ORANGE_LIGHT)
	return button


func _close_confirm(confirmed: bool) -> void:
	_confirm.visible = false
	_confirm_blocker.visible = false
	if confirmed and _pending_action.is_valid():
		_pending_action.call()


func _show_confirm(text: String, action: Callable) -> void:
	_confirm_label.text = text
	_pending_action = action
	_confirm_blocker.visible = true
	_confirm.visible = true


# ------------------------------------------------------------------- foco
## AK-023: o foco inicial vai ao primeiro slot SELECIONÁVEL; sem slot
## utilizável (Gerenciar sem saves), o foco cai em "‹ Voltar".
func _focus_first_usable() -> void:
	for view: Dictionary in _slot_views:
		if _slot_selectable(view["slot"] as int):
			(view["button"] as Button).grab_focus()
			return
	if _back != null:
		_back.grab_focus()


## AK-023: Esc/B cancela a tela (ou fecha a confirmação aberta).
func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		if _confirm.visible:
			_close_confirm(false)
		else:
			canceled.emit()
		get_viewport().set_input_as_handled()
