class_name SkillTreeView
extends CanvasLayer

## Visualizador da árvore de habilidades (G36 — aberto pelo banco de
## descanso; R1: a árvore só abre em pontos de descanso). Somente LEITURA:
## nomes/custos são os da spec D20 (`docs/SKILL_TREE_DESIGN.md`); efeitos
## numéricos e compra permanecem OPEN (PENDING §3) — não inventar valores.
## Pausa o jogo enquanto aberto.

signal closed

const PARCHMENT := "res://assets/sprites/ui_dialog_background.png"
const INK := Color(0.24, 0.12, 0.06, 1)
const INK_DIM := Color(0.33, 0.2, 0.125, 1)

## [id, nome, custo] — D20/SKILL_TREE_DESIGN §§
const SWORD_SKILLS: Array = [
	["E01", "Lâmina Aprimorada", "grátis (Ignis)"],
	["E02", "Golpe Duplo", "1"],
	["E03", "Sequência Cortante", "2"],
	["E04", "Finalização Pesada", "2"],
	["E05", "Ataque Carregado Aprimorado", "1"],
	["E06", "Carregamento Rápido", "2"],
	["E07", "Corte Perfurante", "3"],
	["E08", "Contra-ataque", "3"],
	["E09", "Alcance da Lâmina", "1"],
	["E10", "Corte Ascendente", "2"],
]
const POSTURE_SKILLS: Array = [
	["P01", "Postura Resiliente", "2"],
	["P02", "Recuperação Acelerada", "2"],
	["P03", "Defesa Eficiente", "1"],
	["P04", "Parry Devastador", "2"],
	["P05", "Parry Consecutivo", "3"],
	["P06", "Defesa Imóvel", "1"],
	["P07", "Defesa Concentrada", "2"],
	["P08", "Equilíbrio", "1"],
	["P09", "Última Resistência", "3"],
	["P10", "Mestre da Defesa", "1"],
]
const MOVEMENT_SKILLS: Array = [
	["M01", "Passos Leves", "1"],
	["M02", "Esquiva Aprimorada", "2"],
	["M03", "Recuperação Rápida", "1"],
	["M04", "Esquiva Ofensiva", "3"],
	["M05", "Passo Lateral", "2"],
	["M06", "Passo Reverso", "1"],
	["M07", "Perseguição", "2"],
	["M08", "Movimento Fluido", "2"],
	["M09", "Esquiva em Sequência", "3"],
	["M10", "Distância Segura", "1"],
]

var _xp_label: Label
var player: Player3D


func _ready() -> void:
	layer = 32
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	visible = false


func open() -> void:
	if player != null:
		_xp_label.text = "XP acumulado: %d  ·  pontos de habilidade: por nível (fórmula OPEN — O32)" % int(player.xp_total)
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.5)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	var panel := PanelContainer.new()
	var style := StyleBoxTexture.new()
	style.texture = load(PARCHMENT)
	style.content_margin_left = 24.0
	style.content_margin_top = 16.0
	style.content_margin_right = 24.0
	style.content_margin_bottom = 14.0
	panel.add_theme_stylebox_override("panel", style)
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 40.0
	panel.offset_right = -40.0
	panel.offset_top = 30.0
	panel.offset_bottom = -30.0
	add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)

	var title := UiTheme.make_title("Árvore de Habilidades", 24)
	title.add_theme_color_override("font_color", INK)
	box.add_child(title)

	_xp_label = Label.new()
	_xp_label.add_theme_color_override("font_color", INK_DIM)
	box.add_child(_xp_label)

	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 12)
	box.add_child(columns)

	for branch: Array in [["Espada", SWORD_SKILLS], ["Postura", POSTURE_SKILLS], ["Movimentação", MOVEMENT_SKILLS]]:
		columns.add_child(_make_column(branch[0], branch[1]))

	var note := Label.new()
	note.text = "Somente leitura — custos pela spec D20; efeitos numéricos e compra: OPEN (PENDING §3). Árvore de Espada desbloqueada por Ignis (A6)."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_color_override("font_color", INK_DIM)
	box.add_child(note)

	var close_button := Button.new()
	close_button.text = "Voltar (ESC)"
	close_button.pressed.connect(func() -> void: _close())
	var center := HBoxContainer.new()
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(close_button)
	box.add_child(center)


func _make_column(branch_name: String, skills: Array) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 2)
	var header := UiTheme.make_title(branch_name, 16)
	header.add_theme_color_override("font_color", INK)
	column.add_child(header)
	for skill: Array in skills:
		var row := Label.new()
		row.text = "%s · %s — custo %s" % [skill[0], skill[1], skill[2]]
		row.add_theme_color_override("font_color", INK)
		row.add_theme_font_size_override("font_size", 12)
		column.add_child(row)
	return column


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept") \
			or (event is InputEventMouseButton and event.is_pressed()):
		_close()
		get_viewport().set_input_as_handled()


func _close() -> void:
	visible = false
	closed.emit()
