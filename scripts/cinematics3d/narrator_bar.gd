class_name NarratorBar
extends CanvasLayer

## Interface da cutscene de abertura (OPENING_CUTSCENE.md — "Barra do Cronista",
## SUGESTÃO aguardando aprovação): barra de narração com moldura dourada,
## retângulo de fade, cartela de título e dica de controles. Construída por
## código (placeholder — layout definitivo é OPEN em UI_UX.md).
## Coordenadas no espaço 640×360 do stretch canvas_items.

const GOLD := Color(0.72, 0.58, 0.26, 1)
const GOLD_SOFT := Color(0.72, 0.58, 0.26, 0.55)

@onready var fade_rect: ColorRect = $Fade
@onready var bar_root: Control = $BarRoot
@onready var bar_label: Label = $BarRoot/Backing/Margin/Text
@onready var title_card: Control = $TitleCard

var _reveal_tween: Tween


func _ready() -> void:
	bar_root.visible = false
	title_card.visible = false
	fade_rect.color = Color(0, 0, 0, 1)


## Revela um bloco de narração, palavra a palavra, ao longo de `duration`.
func show_block(text: String, duration: float) -> void:
	bar_root.visible = true
	bar_label.text = text
	bar_label.visible_characters = 0
	if _reveal_tween != null and _reveal_tween.is_valid():
		_reveal_tween.kill()
	_reveal_tween = create_tween()
	_reveal_tween.tween_property(bar_label, "visible_characters", text.length(), duration)


func complete_block() -> void:
	if _reveal_tween != null and _reveal_tween.is_valid():
		_reveal_tween.kill()
	bar_label.visible_characters = -1


func hide_bar() -> void:
	bar_root.visible = false


func fade_to(alpha: float, duration: float) -> void:
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", alpha, duration)


func flash_white(duration: float = 0.35) -> void:
	fade_rect.color = Color(1, 1, 1, 0.9)
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 0.0, duration)


func show_title() -> void:
	title_card.visible = true
	title_card.modulate = Color(1, 1, 1, 0)
	var tween := create_tween()
	tween.tween_property(title_card, "modulate:a", 1.0, 1.2)
