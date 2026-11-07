class_name DialogueBox
extends CanvasLayer

## Caixa de diálogo compartilhada do jogo (diálogos com personagens,
## tutoriais e narrações futuras). Linguagem visual única: painel
## azul-noite com moldura dourada, nome do falante em destaque, texto
## com revelação gradual e seta de continuação.
##
## Uso: start(lines: Array[DialogueLine]); avança com E/Enter/clique;
## ESC encerra imediatamente (finished emitido).
##
## Observação de canon: os textos passados a esta caixa pertencem a quem
## a utiliza — este componente não cria conteúdo narrativo.

signal finished
signal line_shown(index: int)

const CHARS_PER_SECOND: float = 40.0

@onready var panel: PanelContainer = $Panel
@onready var speaker_label: Label = $Panel/Margin/VBox/Speaker
@onready var text_label: Label = $Panel/Margin/VBox/Text
@onready var next_hint: Label = $Panel/Margin/VBox/NextHint

var _lines: Array = []
var _index: int = -1
var _revealing: bool = false
var _chars_tween: Tween


func _ready() -> void:
	visible = false
	panel.visible = false
	panel.theme = UiTheme.get_theme()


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
	panel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_next_line()


func _advance() -> void:
	if _revealing:
		# Completa a linha atual instantaneamente.
		if _chars_tween != null and _chars_tween.is_valid():
			_chars_tween.kill()
		text_label.visible_characters = -1
		_revealing = false
		next_hint.visible = true
		return
	_next_line()


func _next_line() -> void:
	_index += 1
	if _index >= _lines.size():
		_close()
		return
	var line: DialogueLine = _lines[_index]
	speaker_label.text = line.speaker
	speaker_label.visible = not line.speaker.is_empty()
	text_label.text = line.text
	text_label.visible_characters = 0
	next_hint.visible = false
	_revealing = true
	line_shown.emit(_index)
	_chars_tween = create_tween()
	_chars_tween.tween_property(text_label, "visible_characters", line.text.length(),
			line.text.length() / CHARS_PER_SECOND)
	_chars_tween.tween_callback(_on_reveal_done)


func _on_reveal_done() -> void:
	_revealing = false
	next_hint.visible = true


func _close() -> void:
	visible = false
	panel.visible = false
	_lines = []
	_index = -1
	finished.emit()
