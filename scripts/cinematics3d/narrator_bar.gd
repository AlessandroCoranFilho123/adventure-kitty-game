class_name NarratorBar
extends CanvasLayer

## Interface da cutscene de abertura — réplica do spec cutscene_dialog.html
## do criador (G50): letterboxes cinematográficas, legenda centralizada
## (texto branco em Nunito; falante em Cinzel laranja-claro quando houver),
## chip persistente "ESC · Pular cena", controle "F · AVANÇAR" (ligação
## dinâmica) e barra de progresso. Na v2 a barra avança POR TEMPO (GATE 0,
## Q9) e o total de atos é configurado pelo controlador. Construída por
## código; o Fade e a TitleCard continuam vindos da cena. Escala = HTML px ÷ 2
## (640×360).

const LETTERBOX_BG := Color(0.02, 0.024, 0.024, 0.94)
const WHITE_SOFT := Color(0.961, 0.945, 0.914, 0.72)
const WHITE := Color(0.961, 0.945, 0.914)
const MUTED := Color(0.769, 0.737, 0.682)
const ORANGE := Color("ff941f")
const ORANGE_SOFT := Color("ffb45e")
const LINE := Color(0.87, 0.745, 0.545, 0.34)

const BAR_HEIGHT: float = 36.0

## Total de atos da timeline corrente (o controlador chama `configure_acts`).
var total_acts: int = 5

@onready var fade_rect: ColorRect = $Fade
@onready var title_card: Control = $TitleCard

var _caption_root: Control
var _speaker_label: Label
var _text_label: Label
var _progress_fill: ColorRect
var _reveal_tween: Tween


func _ready() -> void:
	fade_rect.color = Color(0, 0, 0, 1)
	_build_letterboxes()
	_build_caption()
	_build_skip_chip()
	_build_advance_control()
	_build_progress()
	# O Fade cobre TODA a UI (letterbox, legenda, chips e progresso) nas
	# transições; os elementos abaixo dele são criados por código.
	fade_rect.move_to_front()
	hide_bar()
	title_card.visible = false


## Define o total de atos exibido pela timeline (5 na v2, sem epílogo).
func configure_acts(total: int) -> void:
	total_acts = maxi(total, 1)


## Barras cinematográficas superior e inferior (10 vh do HTML ≈ 36 design).
func _build_letterboxes() -> void:
	for placement: String in ["top", "bottom"]:
		var bar := ColorRect.new()
		bar.name = "Letterbox" + placement.capitalize()
		bar.color = LETTERBOX_BG
		bar.anchor_left = 0.0
		bar.anchor_right = 1.0
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if placement == "top":
			bar.anchor_top = 0.0
			bar.anchor_bottom = 0.0
			bar.offset_bottom = BAR_HEIGHT
		else:
			bar.anchor_top = 1.0
			bar.anchor_bottom = 1.0
			bar.offset_top = -BAR_HEIGHT
			bar.offset_bottom = 0.0
		add_child(bar)


## .scene-caption: legenda centralizada acima da barra inferior.
func _build_caption() -> void:
	_caption_root = VBoxContainer.new()
	_caption_root.name = "Caption"
	_caption_root.anchor_left = 0.5
	_caption_root.anchor_right = 0.5
	_caption_root.anchor_top = 1.0
	_caption_root.anchor_bottom = 1.0
	_caption_root.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_caption_root.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_caption_root.offset_left = -225.0
	_caption_root.offset_right = 225.0
	_caption_root.offset_bottom = -BAR_HEIGHT - 18.0
	_caption_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption_root.add_theme_constant_override("separation", 5)
	add_child(_caption_root)

	_speaker_label = Label.new()
	_speaker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if UiTheme.get_title_font() != null:
		_speaker_label.add_theme_font_override("font", UiTheme.get_title_font())
	_speaker_label.add_theme_font_size_override("font_size", 8)
	_speaker_label.add_theme_color_override("font_color", ORANGE_SOFT)
	_speaker_label.visible = false
	_caption_root.add_child(_speaker_label)

	_text_label = Label.new()
	_text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.add_theme_font_override("font", UiTheme.get_body_font())
	_text_label.add_theme_font_size_override("font_size", 12)
	_text_label.add_theme_color_override("font_color", Color.WHITE)
	_text_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_text_label.add_theme_constant_override("shadow_offset_y", 1)
	_text_label.add_theme_constant_override("line_spacing", 4)
	_caption_root.add_child(_text_label)


## .skip: chip persistente "ESC · Pular cena" no canto superior direito.
func _build_skip_chip() -> void:
	var chip := PanelContainer.new()
	chip.name = "SkipChip"
	chip.anchor_left = 1.0
	chip.anchor_right = 1.0
	chip.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	chip.offset_left = -86.0
	chip.offset_right = -8.5
	chip.offset_top = 5.0
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.047, 0.051, 0.051, 0.55)
	style.border_color = Color(0.87, 0.745, 0.545, 0.24)
	style.set_border_width_all(1)
	style.set_corner_radius_all(2)
	style.content_margin_left = 6.0
	style.content_margin_right = 6.0
	style.content_margin_top = 4.0
	style.content_margin_bottom = 4.0
	chip.add_theme_stylebox_override("panel", style)
	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 4)
	chip.add_child(hbox)
	hbox.add_child(_key_chip("ESC"))
	var label := Label.new()
	label.text = "Pular cena"
	label.add_theme_font_override("font", UiTheme.get_body_font())
	label.add_theme_font_size_override("font_size", 6)
	label.add_theme_color_override("font_color", Color(0.961, 0.945, 0.914, 0.75))
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(label)
	add_child(chip)


## .cinematic-controls: "F · AVANÇAR" acima da barra inferior (ligação
## dinâmica de interagir — G46).
func _build_advance_control() -> void:
	var control := HBoxContainer.new()
	control.name = "AdvanceControl"
	control.anchor_left = 1.0
	control.anchor_right = 1.0
	control.anchor_top = 1.0
	control.anchor_bottom = 1.0
	control.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	control.grow_vertical = Control.GROW_DIRECTION_BEGIN
	control.offset_right = -17.0
	control.offset_top = -BAR_HEIGHT - 10.0
	control.add_theme_constant_override("separation", 4)
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.add_child(_key_chip(GameSettings.binding_text(&"interact")))
	var label := Label.new()
	label.text = "AVANÇAR"
	label.add_theme_font_override("font", UiTheme.get_button_font())
	label.add_theme_font_size_override("font_size", 6)
	label.add_theme_color_override("font_color", WHITE_SOFT)
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	control.add_child(label)
	add_child(control)


func _key_chip(text: String) -> PanelContainer:
	var chip := PanelContainer.new()
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1.0, 0.580, 0.122, 0.09)
	style.border_color = Color(1.0, 0.706, 0.369, 0.45)
	style.set_border_width_all(1)
	style.set_corner_radius_all(2)
	style.content_margin_left = 3.0
	style.content_margin_right = 3.0
	style.content_margin_top = 1.5
	style.content_margin_bottom = 1.5
	chip.add_theme_stylebox_override("panel", style)
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_override("font", UiTheme.get_button_font())
	label.add_theme_font_size_override("font_size", 6)
	label.add_theme_color_override("font_color", WHITE)
	chip.add_child(label)
	return chip


## .progress: trilha 1 px na borda da barra inferior; preenchimento laranja
## proporcional ao TEMPO da timeline (GATE 0, Q9).
func _build_progress() -> void:
	var track := ColorRect.new()
	track.name = "ProgressTrack"
	track.color = Color(1, 1, 1, 0.12)
	track.anchor_left = 0.0
	track.anchor_right = 1.0
	track.anchor_top = 1.0
	track.anchor_bottom = 1.0
	track.offset_top = -BAR_HEIGHT - 1.0
	track.offset_bottom = -BAR_HEIGHT
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(track)
	_progress_fill = ColorRect.new()
	_progress_fill.name = "ProgressFill"
	_progress_fill.color = ORANGE
	_progress_fill.anchor_left = 0.0
	_progress_fill.anchor_right = 0.0
	_progress_fill.anchor_top = 1.0
	_progress_fill.anchor_bottom = 1.0
	_progress_fill.offset_top = -BAR_HEIGHT - 1.0
	_progress_fill.offset_bottom = -BAR_HEIGHT
	_progress_fill.offset_right = 0.0
	_progress_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_progress_fill)


func set_progress_ratio(ratio: float) -> void:
	if _progress_fill == null or not is_instance_valid(_progress_fill):
		return
	_progress_fill.anchor_right = clampf(ratio, 0.0, 1.0)


## Conveniência por atos (mantida para chamadas antigas).
func set_progress(done: int, total: int) -> void:
	set_progress_ratio(0.0 if total <= 0 else float(done) / float(total))


## Revela um bloco de narração, caractere a caractere, após `delay` e ao
## longo de `duration` (independente da duração do plano — GATE 0).
func show_block(text: String, duration: float, delay: float = 0.0) -> void:
	_caption_root.visible = true
	_speaker_label.visible = false
	_text_label.text = text
	_text_label.visible_characters = 0
	if _reveal_tween != null and _reveal_tween.is_valid():
		_reveal_tween.kill()
	if duration <= 0.0:
		_text_label.visible_characters = -1
		return
	_reveal_tween = create_tween()
	if delay > 0.0:
		_reveal_tween.tween_interval(delay)
	_reveal_tween.tween_property(_text_label, "visible_characters", text.length(), duration)


func show_speaker(speaker: String) -> void:
	_speaker_label.text = speaker
	_speaker_label.visible = not speaker.is_empty()


func complete_block() -> void:
	if _reveal_tween != null and _reveal_tween.is_valid():
		_reveal_tween.kill()
	if _text_label != null:
		_text_label.visible_characters = -1


func hide_bar() -> void:
	_caption_root.visible = false


func fade_to(alpha: float, duration: float) -> void:
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", alpha, duration)


## Clarão branco; `alpha` limitado a 0,25 quando a opção de reduzir flash
## está ligada (o controlador já decide, esta é a segunda barreira).
func flash_white(alpha: float = 0.9, duration: float = 0.35) -> void:
	var peak := alpha
	if GameSettings.get_reduce_flash():
		peak = minf(alpha, 0.25)
	fade_rect.color = Color(1, 1, 1, peak)
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 0.0, duration)


func show_title() -> void:
	title_card.visible = true
	title_card.modulate = Color(1, 1, 1, 0)
	var tween := create_tween()
	tween.tween_property(title_card, "modulate:a", 1.0, 1.2)
