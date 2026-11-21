class_name RestHint
extends CanvasLayer

## Dica pós-tutorial (G36 — criador, 16/11/2026): após o carrossel de
## combate terminar, um aviso no canto superior apresenta o banco de
## descanso. NÃO pausa o jogo e não é obrigatória — fecha com E/Enter/
## clique e o jogador pode simplesmente ignorar o banco.

signal finished

const PARCHMENT := "res://assets/sprites/ui_dialog_background.png"
const INK := Color(0.24, 0.12, 0.06, 1)
const HINT_TEXT := "Quando se sentir cansado, pode usar o banco para descansar"


func _ready() -> void:
	layer = 28
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build_ui()


func show_hint() -> void:
	visible = true


func _build_ui() -> void:
	var panel := PanelContainer.new()
	var style := StyleBoxTexture.new()
	style.texture = load(PARCHMENT)
	style.content_margin_left = 26.0
	style.content_margin_top = 14.0
	style.content_margin_right = 26.0
	style.content_margin_bottom = 12.0
	panel.add_theme_stylebox_override("panel", style)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.0
	panel.offset_left = -230.0
	panel.offset_right = 230.0
	panel.offset_top = 46.0
	panel.offset_bottom = 112.0
	add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)

	var label := Label.new()
	label.text = HINT_TEXT
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", INK)
	box.add_child(label)

	var hint := Label.new()
	# G46: o texto acompanha a ligação ATUAL (remapear em Configurações
	# muda a dica em tempo real).
	hint.text = "%s fecha este aviso" % GameSettings.binding_text(&"interact")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", Color(0.33, 0.2, 0.125, 1))
	hint.add_theme_font_size_override("font_size", 10)
	box.add_child(hint)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") \
			or event.is_action_pressed("ui_cancel") \
			or (event is InputEventMouseButton and event.is_pressed()):
		visible = false
		finished.emit()
		get_viewport().set_input_as_handled()
