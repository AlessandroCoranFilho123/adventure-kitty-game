extends Control

## Cutscene de abertura — SISTEMA provisório do protótipo (GDD seção 16, master
## prompt seção 12). O roteiro vive em data/dialogue/intro_cutscene.tres:
## sequência demonstrativa baseada apenas na premissa oficial confirmada;
## NÃO é canon e depende de aprovação do criador antes de qualquer produção
## narrativa definitiva.

const VILLAGE_SCENE: String = "res://scenes/world/village.tscn"
const CELL: int = 24
const TEXT_SPEED: float = 45.0

@export var sequence: DialogueSequence

var _line: int = 0
var _chars_shown: float = 0.0

@onready var text_label: Label = $TextBox/TextLabel
@onready var speaker_label: Label = $SpeakerLabel
@onready var portrait: TextureRect = $Portrait


func _ready() -> void:
	if sequence == null or sequence.lines.is_empty():
		# Sem sequência: cutscene desativada — segue para a vila. Conteúdo
		# provisório ausente não pode bloquear o fluxo do jogo.
		get_tree().change_scene_to_file(VILLAGE_SCENE)
		return
	_show_line(0)


func _process(delta: float) -> void:
	if sequence == null or _line >= sequence.lines.size():
		return
	var current := sequence.lines[_line].text
	if _chars_shown < current.length():
		_chars_shown = minf(_chars_shown + TEXT_SPEED * delta, float(current.length()))
		text_label.visible_characters = int(_chars_shown)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file(VILLAGE_SCENE)
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("attack") \
			or event.is_action_pressed("ui_accept"):
		if sequence == null or _line >= sequence.lines.size():
			return
		var current := sequence.lines[_line].text
		if _chars_shown < current.length():
			_chars_shown = float(current.length())
			text_label.visible_characters = -1
		else:
			_next_line()


func _next_line() -> void:
	if _line + 1 >= sequence.lines.size():
		get_tree().change_scene_to_file(VILLAGE_SCENE)
	else:
		_show_line(_line + 1)


func _show_line(index: int) -> void:
	_line = index
	_chars_shown = 0.0
	var line := sequence.lines[index]
	text_label.text = line.text
	text_label.visible_characters = 0
	speaker_label.text = line.speaker
	var portrait_kind := line.portrait
	portrait.visible = not portrait_kind.is_empty()
	if not portrait_kind.is_empty():
		portrait.texture = _make_portrait(portrait_kind)


func _make_portrait(kind: StringName) -> AtlasTexture:
	var tex := AtlasTexture.new()
	var sheet: String = "neko_sheet" if kind == &"neko" else "sabu_sheet"
	tex.atlas = load("res://assets/sprites/%s.png" % sheet)
	# Coluna 2 = direção Sul (de frente), linha 0 = idle frame 0.
	tex.region = Rect2(2.0 * CELL, 0.0, CELL, CELL)
	return tex
