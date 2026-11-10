class_name SummaryUi
extends CanvasLayer

## Tela de resumo do jogador: exibe somente dados realmente calculados
## pelo jogo (vida, XP, tempo de jogo, progresso, itens, inimigos
## derrotados). Aberta a partir do menu de pausa; voltar retorna à pausa.

signal closed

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
	UiTheme.make_dim(_root)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -230
	panel.offset_right = 230
	panel.offset_top = -172
	panel.offset_bottom = 172
	_root.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)
	vbox.add_child(UiTheme.make_title("Resumo do Jogador", 24, true))
	_stats = VBoxContainer.new()
	_stats.add_theme_constant_override("separation", 6)
	vbox.add_child(_stats)
	_back_button = Button.new()
	_back_button.text = "Voltar"
	_back_button.pressed.connect(func() -> void:
		visible = false
		closed.emit())
	vbox.add_child(_back_button)


## `data`: {hearts_current, hearts_max, xp, playtime, location, progress,
## items, enemies_defeated}
func open(data: Dictionary) -> void:
	for child in _stats.get_children():
		child.queue_free()
	_add_stat("Vida", "%d / %d corações" % [data.get("hearts_current", 0), data.get("hearts_max", 0)])
	_add_stat("Experiência acumulada", "+%d EXP" % int(data.get("xp", 0.0)))
	_add_stat("Tempo de jogo", str(data.get("playtime", "—")))
	_add_stat("Localização", str(data.get("location", "—")))
	_add_stat("Progresso", str(data.get("progress", "—")))
	_add_stat("Itens no inventário", str(data.get("items", 0)))
	_add_stat("Inimigos derrotados", str(data.get("enemies_defeated", 0)))
	visible = true
	# AK-023: foco inicial navegável (o grab_focus no _ready era inócuo —
	# o painel ainda estava invisível).
	_back_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	# AK-205: Start/Esc fecham o resumo em qualquer modo de abertura —
	# aberto pela pausa, devolve à pausa; aberto no gameplay, retoma.
	if event.is_action_pressed("open_summary") or event.is_action_pressed("ui_cancel") 			or event.is_action_pressed("pause"):
		visible = false
		closed.emit()
		get_viewport().set_input_as_handled()


func _add_stat(label_text: String, value: String) -> void:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = label_text
	label.custom_minimum_size = Vector2(230, 0)
	label.add_theme_color_override("font_color", UiTheme.WOOD_TEXT_DIM)
	row.add_child(label)
	var value_label := Label.new()
	value_label.text = value
	row.add_child(value_label)
	_stats.add_child(row)
