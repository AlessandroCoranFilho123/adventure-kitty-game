class_name TutorialCarousel
extends CanvasLayer

## Tutorial carrossel (G11 — pulável a qualquer momento), recriado na
## fundação 3D (15/11/2026 — instrução do criador). Pop-ups com o retrato
## do Sabu ao lado, como se ensinasse a distância; abre após o baú da
## Espada Comum com a frase oficial. Pausa o jogo enquanto aberto;
## avança SOMENTE com F (interact); ESC encerra.
## Os textos além da frase de abertura são PROVISÓRIOS (DIA-04).

signal finished

const PORTRAIT_OPEN := "res://assets/sprites/sabu_portrait_open.png"
const PORTRAIT_BLINK := "res://assets/sprites/sabu_portrait_blink.png"
## Qual quadro (aberto/fechado) fica na tela antes de alternar para o
## outro — alternação lenta e deliberada entre os 2 sprites (06/12/2026),
## não um piscar realista.
const PORTRAIT_FRAME_SECONDS := 2.2
## Retrato a 2× o tamanho original (76×96 → 152×192), vazando um pouco
## para fora da borda esquerda do card (06/12/2026).
const PORTRAIT_SIZE := Vector2(152.0, 192.0)
const PORTRAIT_BLEED_LEFT := 56.0
const CARD_SIZE := Vector2(500.0, 240.0)
const PARCHMENT := "res://assets/sprites/ui_dialog_background.png"
## Tinta sobre o pergaminho (mesma cor do DialogueBox).
const INK := Color(0.24, 0.12, 0.06, 1)
const INK_DIM := Color(0.33, 0.2, 0.125, 1)

## Página 1: frase oficial do criador. Páginas 2–6: textos OFICIAIS
## entregues pelo criador (15/11/2026 — DIA-04 resolvido).
const PAGES: Array[String] = [
	"Muito bem! vejo que conseguiu sua primeira espada, agora é hora de eu te ensinar o básico de combate",
	"Atacar: para atacar, clique com o botão esquerdo do mouse. Cada golpe acertado causa dano de vida e pressão de postura ao inimigo.",
	"Defender: para se defender de ataques, segure o botão direito do mouse. Bloquear evita tomar dano, mas consome a sua postura.",
	"Parry Imperfeito: clique com o botão direito do mouse durante o ataque inimigo, fora do instante perfeito. Custa menos postura que o bloqueio.",
	"Parry Perfeito: clique com o botão direito do mouse no momento certo. Você não sofre dano, não gasta postura e ainda fere a postura do inimigo.",
	"Postura cheia quebra! Quem cai de joelhos fica vulnerável a ataques por um tempo. Fora de combate a postura é recuperada e derrotar um inimigo perdoa metade do dano acumulado!",
	"A Pílula Curativa: eu te entreguei 4 cargas antes de partir. Use com a tecla de cura (R por padrão) quando sua vida estiver baixa — cada pílula recupera parte da sua vida. Use sem medo, gatinho.",
]

var _root: Control
var _portrait: TextureRect
var _text: Label
var _page_label: Label
var _index: int = -1
var _frame_clock: float = 0.0
var _showing_open: bool = true


func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	visible = false


func start() -> void:
	_index = -1
	_frame_clock = 0.0
	_showing_open = true
	_portrait.texture = load(PORTRAIT_OPEN)
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_advance()


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.name = "Dim"
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.45)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	_root = Control.new()
	_root.name = "Popup"
	_root.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_root.offset_left = -CARD_SIZE.x / 2.0
	_root.offset_right = CARD_SIZE.x / 2.0
	_root.offset_top = -CARD_SIZE.y / 2.0
	_root.offset_bottom = CARD_SIZE.y / 2.0
	_root.custom_minimum_size = CARD_SIZE
	add_child(_root)

	var card := Panel.new()
	var style := StyleBoxTexture.new()
	style.texture = load(PARCHMENT)
	style.content_margin_left = 24.0
	style.content_margin_top = 18.0
	style.content_margin_right = 24.0
	style.content_margin_bottom = 16.0
	card.add_theme_stylebox_override("panel", style)
	card.set_anchors_preset(Control.PRESET_FULL_RECT)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(card)

	# Retrato do Sabu: 2× o tamanho original, vazando pela borda esquerda.
	_portrait = TextureRect.new()
	_portrait.name = "Portrait"
	_portrait.texture = load(PORTRAIT_OPEN)
	_portrait.position = Vector2(-PORTRAIT_BLEED_LEFT, (CARD_SIZE.y - PORTRAIT_SIZE.y) / 2.0)
	_portrait.size = PORTRAIT_SIZE
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_portrait)

	var text_box := VBoxContainer.new()
	text_box.name = "TextBox"
	text_box.position = Vector2(PORTRAIT_SIZE.x - PORTRAIT_BLEED_LEFT + 10.0, 14.0)
	text_box.size = Vector2(CARD_SIZE.x - (PORTRAIT_SIZE.x - PORTRAIT_BLEED_LEFT + 10.0) - 14.0,
			CARD_SIZE.y - 14.0 - 34.0)
	text_box.alignment = BoxContainer.ALIGNMENT_CENTER
	text_box.add_theme_constant_override("separation", 8)
	_root.add_child(text_box)

	_text = Label.new()
	_text.name = "Text"
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_text.add_theme_color_override("font_color", INK)
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_box.add_child(_text)

	_page_label = Label.new()
	_page_label.name = "PageHint"
	_page_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_page_label.add_theme_color_override("font_color", INK_DIM)
	text_box.add_child(_page_label)

	var hint := Label.new()
	hint.name = "SkipHint"
	hint.text = "F avançar - ESC pular"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", INK_DIM)
	hint.position = Vector2(0.0, CARD_SIZE.y - 26.0)
	hint.size = Vector2(CARD_SIZE.x, 18.0)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(hint)


func _process(delta: float) -> void:
	if not visible:
		return
	# Alterna entre os 2 quadros do Sabu em ritmo lento e regular.
	_frame_clock += delta
	if _frame_clock >= PORTRAIT_FRAME_SECONDS:
		_frame_clock = 0.0
		_showing_open = not _showing_open
		_portrait.texture = load(PORTRAIT_OPEN if _showing_open else PORTRAIT_BLINK)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		_finish()
		get_viewport().set_input_as_handled()
		return
	# G46: avanço pela tecla de interação (F) — igual ao resto do jogo.
	if event.is_action_pressed("interact"):
		_advance()
		get_viewport().set_input_as_handled()


func _advance() -> void:
	_index += 1
	if _index >= PAGES.size():
		_finish()
		return
	_text.text = PAGES[_index]
	_page_label.text = "%d / %d" % [_index + 1, PAGES.size()]


func _finish() -> void:
	visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	finished.emit()
