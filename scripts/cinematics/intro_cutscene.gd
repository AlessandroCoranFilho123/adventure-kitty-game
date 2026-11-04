extends Control

## Cutscene de abertura — SISTEMA provisório do protótipo (GDD seção 16, master
## prompt seção 12). O roteiro abaixo é uma sequência demonstrativa baseada
## apenas na premissa oficial confirmada; NÃO é canon e depende de aprovação
## do criador antes de qualquer produção narrativa definitiva.

const ARENA_SCENE: String = "res://scenes/main/prototype_arena.tscn"
const CELL: int = 24
const TEXT_SPEED: float = 45.0

const LINES := [
	{"speaker": "", "portrait": "", "text": "Adventure Kitty — Protótipo Técnico"},
	{"speaker": "", "portrait": "",
		"text": "[Sequência provisória demonstrando o sistema de cutscenes. O roteiro final depende de aprovação do criador.]"},
	{"speaker": "Neko", "portrait": "neko",
		"text": "Neko brincava no quintal quando um portal inesperado o trouxe para um mundo desconhecido."},
	{"speaker": "Sabu", "portrait": "sabu",
		"text": "Bem-vindo, jovem. Dez sachês místicos, espalhados por dez reinos. Reuni-los é a única forma de realizar um desejo."},
	{"speaker": "Neko", "portrait": "neko",
		"text": "Se os sachês podem me devolver pra casa... então a gente precisa juntar todos!"},
	{"speaker": "", "portrait": "",
		"text": "(Fim da sequência provisória. A arena de teste será carregada.)"},
]

var _line: int = 0
var _chars_shown: float = 0.0

@onready var text_label: Label = $TextBox/TextLabel
@onready var speaker_label: Label = $SpeakerLabel
@onready var portrait: TextureRect = $Portrait


func _ready() -> void:
	_show_line(0)


func _process(delta: float) -> void:
	var current := LINES[_line]["text"] as String
	if _chars_shown < current.length():
		_chars_shown = minf(_chars_shown + TEXT_SPEED * delta, float(current.length()))
		text_label.visible_characters = int(_chars_shown)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file(ARENA_SCENE)
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("attack") \
			or event.is_action_pressed("ui_accept"):
		var current := LINES[_line]["text"] as String
		if _chars_shown < current.length():
			_chars_shown = float(current.length())
			text_label.visible_characters = -1
		else:
			_next_line()


func _next_line() -> void:
	if _line + 1 >= LINES.size():
		get_tree().change_scene_to_file(ARENA_SCENE)
	else:
		_show_line(_line + 1)


func _show_line(index: int) -> void:
	_line = index
	_chars_shown = 0.0
	var line: Dictionary = LINES[index]
	text_label.text = line["text"]
	text_label.visible_characters = 0
	speaker_label.text = line["speaker"]
	var portrait_kind := line["portrait"] as String
	portrait.visible = portrait_kind != ""
	if portrait_kind != "":
		portrait.texture = _make_portrait(portrait_kind)


func _make_portrait(kind: String) -> AtlasTexture:
	var tex := AtlasTexture.new()
	var sheet: String = "neko_sheet" if kind == "neko" else "sabu_sheet"
	tex.atlas = load("res://assets/sprites/%s.png" % sheet)
	# Coluna 2 = direção Sul (de frente), linha 0 = idle frame 0.
	tex.region = Rect2(2.0 * CELL, 0.0, CELL, CELL)
	return tex
