class_name SaveSlotsUi
extends CanvasLayer

## Seleção dos três slots de save. Modos:
## - NEW: escolher slot para um novo jogo (ocupado exige confirmação).
## - LOAD: carregar um slot existente (vazios desabilitados).
## - MANAGE: gerenciar — carregar ou excluir com confirmação.
##
## Emite slot_chosen(slot) ao concluir ou canceled ao voltar.

enum Mode { NEW, LOAD, MANAGE }

signal slot_chosen(slot: int)
signal canceled

var mode: Mode = Mode.LOAD

var _box: VBoxContainer
var _panels: Array[PanelContainer] = []
var _back_button: Button
var _confirm: PanelContainer
var _confirm_label: Label
var _pending_action: Callable


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = UiTheme.get_theme()
	add_child(root)
	UiTheme.make_dim(root)

	var title := UiTheme.make_title("Jogos Salvos", 28)
	title.set_anchors_preset(Control.PRESET_CENTER_TOP)
	title.anchor_left = 0.5
	title.anchor_right = 0.5
	title.offset_left = -220
	title.offset_right = 220
	title.offset_top = 14
	title.offset_bottom = 54
	root.add_child(title)

	# AK-101/D8: pilha vertical com rolagem — os painéis nunca cortam.
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_CENTER)
	scroll.anchor_left = 0.5
	scroll.anchor_right = 0.5
	scroll.anchor_top = 0.5
	scroll.anchor_bottom = 0.5
	scroll.offset_left = -250
	scroll.offset_right = 250
	scroll.offset_top = -120
	scroll.offset_bottom = 120
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	_box = VBoxContainer.new()
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.add_theme_constant_override("separation", 8)
	scroll.add_child(_box)

	_rebuild_slots()

	_back_button = Button.new()
	_back_button.text = "Voltar"
	_back_button.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_back_button.anchor_left = 0.5
	_back_button.anchor_right = 0.5
	_back_button.anchor_top = 1.0
	_back_button.anchor_bottom = 1.0
	_back_button.offset_left = -70
	_back_button.offset_right = 70
	_back_button.offset_top = -64
	_back_button.offset_bottom = -24
	_back_button.pressed.connect(func() -> void: canceled.emit())
	root.add_child(_back_button)

	_confirm = _make_confirm(root)

	# Foco inicial após _back_button existir: no modo Gerenciar sem saves
	# nenhum slot é utilizável e o foco cai no "Voltar" (correção 15/11/2026).
	_focus_first_usable()


## AK-023: o foco inicial vai ao primeiro slot utilizável (não a "Voltar",
## que cancelava com Enter na primeira interação). Guard no _back_button:
## no modo Gerenciar sem nenhum save não há slot utilizável, e o chamador
## inicial roda antes de _back_button existir (bug do foco em null).
func _focus_first_usable() -> void:
	for panel in _panels:
		for node in panel.find_children("*", "Button", true, false):
			var button := node as Button
			if button != null and not button.disabled:
				button.grab_focus()
				return
	if _back_button != null:
		_back_button.grab_focus()


## AK-023: Esc/B cancela a tela (ou fecha a confirmação aberta).
func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		if _confirm.visible:
			_confirm.visible = false
		else:
			canceled.emit()
		get_viewport().set_input_as_handled()


func _rebuild_slots() -> void:
	for panel in _panels:
		panel.queue_free()
	_panels.clear()
	for slot in SaveManager.SLOT_COUNT:
		var panel := _make_slot_panel(slot)
		_box.add_child(panel)
		_panels.append(panel)
	_focus_first_usable()


func _make_slot_panel(slot: int) -> PanelContainer:
	var info := SaveManager.slot_info(slot)
	var panel := PanelContainer.new()
	# AK-101: painel compacto (margens de madeira reduzidas para a pilha).
	var slot_style := UiTheme._panel_wood()
	slot_style.content_margin_top = 6.0
	slot_style.content_margin_bottom = 6.0
	panel.add_theme_stylebox_override("panel", slot_style)
	panel.custom_minimum_size = Vector2(0, 56)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	panel.add_child(vbox)
	var header := Label.new()
	header.text = "Slot %d" % (slot + 1)
	header.add_theme_color_override("font_color", UiTheme.WOOD_TITLE)
	header.add_theme_font_size_override("font_size", 13)
	vbox.add_child(header)
	var body := Label.new()
	if info.get("exists", false):
		if info.get("corrupted", false):
			body.text = "Corrompido — ilegível. Sobrescrever exige confirmação."
		else:
			body.text = "%s · %s · %s\nTempo de jogo: %s · Salvo em %s" % [
				str(info["character"]), str(info["location"]), str(info["progress"]),
				str(info["playtime"]), str(info["saved_at"]),
			]
	else:
		body.text = "Vazio"
		body.add_theme_color_override("font_color", UiTheme.WOOD_TEXT_DIM)
	body.add_theme_font_size_override("font_size", 11)
	vbox.add_child(body)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	vbox.add_child(actions)
	# Slot corrompido não é carregável (AK-033); em MANAGE, vazio também
	# fica desabilitado (AK-133).
	var can_load: bool = info.get("exists", false) and not info.get("corrupted", false)
	var main_button := Button.new()
	main_button.add_theme_font_size_override("font_size", 13)
	main_button.disabled = (mode != Mode.NEW and not can_load)
	main_button.pressed.connect(_choose.bind(slot))
	actions.add_child(main_button)
	match mode:
		Mode.NEW:
			main_button.text = "Iniciar novo jogo neste slot"
		Mode.LOAD:
			main_button.text = "Carregar"
		Mode.MANAGE:
			main_button.text = "Carregar"
			var delete_button := Button.new()
			delete_button.add_theme_font_size_override("font_size", 13)
			delete_button.text = "Excluir"
			delete_button.disabled = not can_load
			delete_button.pressed.connect(_confirm_delete.bind(slot))
			actions.add_child(delete_button)
	return panel


func _choose(slot: int) -> void:
	if mode == Mode.NEW:
		var info := SaveManager.slot_info(slot)
		if info.get("corrupted", false):
			_show_confirm("Este slot está corrompido. Sobrescrever mesmo assim?",
					func() -> void: slot_chosen.emit(slot))
			return
		if info.get("exists", false):
			_show_confirm("Este slot já tem um jogo salvo. Sobrescrever?",
					func() -> void: slot_chosen.emit(slot))
			return
	slot_chosen.emit(slot)


func _confirm_delete(slot: int) -> void:
	_show_confirm("Excluir definitivamente o jogo do Slot %d?" % (slot + 1),
			func() -> void:
				SaveManager.delete_slot(slot)
				_rebuild_slots())


func _make_confirm(parent: Control) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -220
	panel.offset_right = 220
	panel.offset_top = -70
	panel.offset_bottom = 70
	panel.visible = false
	parent.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)
	_confirm_label = Label.new()
	_confirm_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm_label.custom_minimum_size = Vector2(380, 0)
	vbox.add_child(_confirm_label)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 12)
	vbox.add_child(buttons)
	var yes := Button.new()
	yes.text = "Confirmar"
	yes.pressed.connect(func() -> void:
		panel.visible = false
		if _pending_action.is_valid():
			_pending_action.call())
	buttons.add_child(yes)
	var no := Button.new()
	no.text = "Cancelar"
	no.pressed.connect(func() -> void: panel.visible = false)
	buttons.add_child(no)
	return panel


func _show_confirm(text: String, action: Callable) -> void:
	_confirm_label.text = text
	_pending_action = action
	_confirm.visible = true
