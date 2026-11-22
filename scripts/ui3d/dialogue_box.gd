class_name DialogueBox
extends CanvasLayer

## Caixa de diálogo compartilhada — réplica do spec dialogue.html do
## criador (G50 item 6): moldura escura centralizada na base com filete
## laranja à esquerda, chip do falante sobreposto ao topo (Cinzel/
## laranja-claro), texto branco centrado e rodapé "F · CONTINUAR ›" com a
## ligação dinâmica de interagir. Sem assets de madeira (StyleBoxFlat;
## escala = HTML px ÷ 2, base 640×360). Construída por código.
##
## Uso: start(lines: Array[DialogueLine]); avança com E/Enter/clique;
## ESC encerra imediatamente (finished emitido).

signal finished
signal line_shown(index: int)

const CHARS_PER_SECOND: float = 40.0

const FRAME_BG := Color(0.063, 0.067, 0.059, 0.92)   # gradiente aproximado
const LINE := Color(0.87, 0.745, 0.545, 0.34)        # rgba(222,190,139,.34)
const SPEAKER_BG := Color(0.078, 0.075, 0.063, 0.97)
const GOLD := Color("c99a4b")
const WHITE := Color("f5f1e9")
const ORANGE := Color("ff941f")
const ORANGE_SOFT := Color("ffb45e")

var _frame: PanelContainer
var _speaker_chip: PanelContainer
var _speaker_label: Label
var _text_label: Label
var _advance_key: Label

var _lines: Array = []
var _index: int = -1
var _revealing: bool = false
var _chars_tween: Tween


func _ready() -> void:
	visible = false
	_build_ui()


## .dialogue-frame: moldura centralizada na base + chip do falante
## sobreposto ao topo + rodapé com a tecla de continuar.
func _build_ui() -> void:
	var wrapper := Control.new()
	wrapper.name = "FrameWrapper"
	wrapper.set_anchors_preset(Control.PRESET_FULL_RECT)
	wrapper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wrapper)

	_frame = PanelContainer.new()
	_frame.name = "Frame"
	_frame.anchor_left = 0.5
	_frame.anchor_right = 0.5
	_frame.anchor_top = 1.0
	_frame.anchor_bottom = 1.0
	_frame.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_frame.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_frame.offset_left = -280.0
	_frame.offset_right = 280.0
	_frame.offset_bottom = -23.0
	_frame.offset_top = -136.0
	_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = FRAME_BG
	frame_style.border_color = LINE
	frame_style.set_border_width_all(1)
	frame_style.set_corner_radius_all(4)
	frame_style.content_margin_left = 24.0
	frame_style.content_margin_right = 24.0
	frame_style.content_margin_top = 15.0
	frame_style.content_margin_bottom = 17.0
	_frame.add_theme_stylebox_override("panel", frame_style)
	wrapper.add_child(_frame)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	_frame.add_child(row)

	# ::before — filete laranja vertical na borda esquerda (DENTRO do HBox:
	# como filho direto do PanelContainer ele era esticado pelo layout).
	var accent := ColorRect.new()
	accent.color = ORANGE
	accent.size_flags_vertical = Control.SIZE_EXPAND_FILL
	accent.custom_minimum_size = Vector2(2, 0)
	accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(accent)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_bottom", 2)
	row.add_child(margin)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	margin.add_child(vbox)

	_text_label = Label.new()
	_text_label.name = "Text"
	_text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.add_theme_font_override("font", UiTheme.get_body_font())
	_text_label.add_theme_font_size_override("font_size", 11)
	_text_label.add_theme_color_override("font_color", WHITE)
	_text_label.add_theme_constant_override("line_spacing", 5)
	_text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(_text_label)

	# .dialogue-footer: linha superior + "F · CONTINUAR ›" à direita.
	var footer_border := ColorRect.new()
	footer_border.color = Color(0.87, 0.745, 0.545, 0.15)
	footer_border.custom_minimum_size = Vector2(0, 1)
	vbox.add_child(footer_border)
	var footer_margin := MarginContainer.new()
	footer_margin.add_theme_constant_override("margin_top", 6.5)
	vbox.add_child(footer_margin)
	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	footer.add_theme_constant_override("separation", 5)
	footer_margin.add_child(footer)
	footer.add_child(_key_chip(GameSettings.binding_text(&"interact")))
	var advance := Label.new()
	advance.text = "CONTINUAR ›"
	advance.add_theme_font_override("font", UiTheme.get_button_font())
	advance.add_theme_font_size_override("font_size", 6)
	advance.add_theme_color_override("font_color", ORANGE_SOFT)
	advance.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	footer.add_child(advance)

	# .speaker: chip SOBREPOSTO ao topo da moldura (fora do fluxo dela).
	_speaker_chip = PanelContainer.new()
	_speaker_chip.name = "SpeakerBox"
	_speaker_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var speaker_style := StyleBoxFlat.new()
	speaker_style.bg_color = SPEAKER_BG
	speaker_style.border_color = GOLD
	speaker_style.set_border_width_all(1)
	speaker_style.set_corner_radius_all(2)
	speaker_style.content_margin_left = 11.0
	speaker_style.content_margin_right = 11.0
	speaker_style.content_margin_top = 4.5
	speaker_style.content_margin_bottom = 4.5
	_speaker_chip.add_theme_stylebox_override("panel", speaker_style)
	_speaker_label = Label.new()
	_speaker_label.name = "Speaker"
	_speaker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if UiTheme.get_title_font() != null:
		_speaker_label.add_theme_font_override("font", UiTheme.get_title_font())
	_speaker_label.add_theme_font_size_override("font_size", 9)
	_speaker_label.add_theme_color_override("font_color", ORANGE_SOFT)
	_speaker_chip.add_child(_speaker_label)
	wrapper.add_child(_speaker_chip)
	_speaker_chip.visible = false
	# O chip acompanha o TOPO-ESQUERDA da moldura (que cresce para cima
	# conforme o texto) — o HTML o sobrepõe ao topo com −11 px.
	_frame.resized.connect(_place_speaker_chip)
	_place_speaker_chip()


func _place_speaker_chip() -> void:
	if _speaker_chip != null and is_instance_valid(_speaker_chip):
		_speaker_chip.position = Vector2(_frame.position.x + 17.0,
				_frame.position.y - 11.0)


func _key_chip(text: String) -> PanelContainer:
	var chip := PanelContainer.new()
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1.0, 0.580, 0.122, 0.10)
	style.border_color = Color(1.0, 0.706, 0.369, 0.55)
	style.set_border_width_all(1)
	style.set_corner_radius_all(2)
	style.content_margin_left = 3.5
	style.content_margin_right = 3.5
	style.content_margin_top = 1.5
	style.content_margin_bottom = 1.5
	chip.add_theme_stylebox_override("panel", style)
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", UiTheme.get_button_font())
	label.add_theme_font_size_override("font_size", 6)
	label.add_theme_color_override("font_color", WHITE)
	chip.add_child(label)
	return chip


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		_close()
		get_viewport().set_input_as_handled()
		return
	var advance := event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") \
			or (event is InputEventMouseButton and event.is_pressed())
	if advance:
		_advance()
		get_viewport().set_input_as_handled()


## Inicia a sequência. `lines` é um Array de DialogueLine.
func start(lines: Array) -> void:
	if lines.is_empty():
		_close()
		return
	_lines = lines
	_index = -1
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_next_line()


func _advance() -> void:
	if _revealing:
		# Completa a linha atual instantaneamente.
		if _chars_tween != null and _chars_tween.is_valid():
			_chars_tween.kill()
		_text_label.visible_characters = -1
		_revealing = false
		return
	_next_line()


func _next_line() -> void:
	_index += 1
	if _index >= _lines.size():
		_close()
		return
	var line: DialogueLine = _lines[_index]
	_speaker_label.text = line.speaker
	_speaker_chip.visible = not line.speaker.is_empty()
	_text_label.text = line.text
	_text_label.visible_characters = 0
	_revealing = true
	line_shown.emit(_index)
	_chars_tween = create_tween()
	_chars_tween.tween_property(_text_label, "visible_characters", line.text.length(),
			line.text.length() / CHARS_PER_SECOND)
	_chars_tween.tween_callback(_on_reveal_done)


func _on_reveal_done() -> void:
	_revealing = false


func _close() -> void:
	visible = false
	_lines = []
	_index = -1
	finished.emit()
