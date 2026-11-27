class_name TutorialCarousel
extends CanvasLayer

## Tutorial carrossel (G11 — pulável a qualquer momento), recriado na
## fundação 3D (15/11/2026 — instrução do criador). Pop-ups com o retrato
## do Sabu ao lado, como se ensinasse a distância; abre após o baú da
## Espada Comum com a frase oficial. Pausa o jogo enquanto aberto;
## avança com E/Enter/clique; ESC encerra.
## Os textos além da frase de abertura são PROVISÓRIOS (DIA-04).

signal finished

const PORTRAIT := "res://assets/sprites/sabu_portrait.png"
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


func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	visible = false


func start() -> void:
	_index = -1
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

	_root = PanelContainer.new()
	_root.name = "Popup"
	var style := StyleBoxTexture.new()
	style.texture = load(PARCHMENT)
	style.content_margin_left = 24.0
	style.content_margin_top = 18.0
	style.content_margin_right = 24.0
	style.content_margin_bottom = 16.0
	_root.add_theme_stylebox_override("panel", style)
	_root.anchor_left = 0.5
	_root.anchor_right = 0.5
	_root.anchor_top = 0.5
	_root.anchor_bottom = 0.5
	_root.offset_left = -250.0
	_root.offset_right = 250.0
	_root.offset_top = -120.0
	_root.offset_bottom = 120.0
	_root.custom_minimum_size = Vector2(500, 240)
	add_child(_root)

	var row := HBoxContainer.new()
	row.name = "Row"
	row.add_theme_constant_override("separation", 14)
	_root.add_child(row)

	_portrait = TextureRect.new()
	_portrait.name = "Portrait"
	_portrait.texture = load(PORTRAIT)
	_portrait.custom_minimum_size = Vector2(76, 96)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_portrait)

	var text_box := VBoxContainer.new()
	text_box.name = "TextBox"
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_box.alignment = BoxContainer.ALIGNMENT_CENTER
	text_box.add_theme_constant_override("separation", 8)
	row.add_child(text_box)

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
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", INK_DIM)
	hint.text = "E / Enter avança  ·  ESC pula o tutorial"
	hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint.anchor_left = 0.5
	hint.anchor_right = 0.5
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.offset_left = -220.0
	hint.offset_right = 220.0
	hint.offset_top = -38.0
	hint.offset_bottom = -18.0
	add_child(hint)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		_finish()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") \
			or (event is InputEventMouseButton and event.is_pressed()):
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
