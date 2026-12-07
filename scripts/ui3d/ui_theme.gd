class_name UiTheme
extends RefCounted

## Tema de interface centralizado do Adventure Kitty. Tipografia: Cinzel
## (títulos) + Nunito Sans (textos — G29/identidade visual). Painéis e
## botões usam os sprites de madeira de assets/sprites/ via nine-patch
## (StyleBoxTexture). Texto sobre madeira: marrom-escuro; sobre fundo
## escuro (3D): dourado/claro.

const GOLD := Color(0.78, 0.62, 0.28)
const GOLD_SOFT := Color(0.78, 0.62, 0.28, 0.55)
const PANEL_BG := Color(0.055, 0.06, 0.09, 0.96)
const TEXT := Color(0.92, 0.9, 0.85)
const TEXT_DIM := Color(0.58, 0.6, 0.68)
const ACCENT := Color(0.91, 0.53, 0.18)

## Cores para texto sobre as superfícies de madeira (MenuButton/Container1).
const WOOD_TEXT := Color(0.24, 0.12, 0.06)
const WOOD_TITLE := Color(0.42, 0.14, 0.06)
## AK-115: escurecido para ≥ 4,5:1 sobre a madeira (221,154,121).
const WOOD_TEXT_DIM := Color(0.33, 0.2, 0.125)

const FONT_MAIN := "res://assets/fontes/Cinzel,Nunito_Sans/Nunito_Sans/NunitoSans-VariableFont_YTLC,opsz,wdth,wght.ttf"
const FONT_TITLE := "res://assets/fontes/Cinzel/static/Cinzel-Bold.ttf"
## Pesos da Nunito Sans variável — o default do arquivo é 200 (AK-110).
const BODY_WEIGHT: int = 500
const BUTTON_WEIGHT: int = 600
const TEX_MENU_BUTTON := "res://assets/ui/generated/menu_button_488.png"
## AK-105/106: painéis e slots usam as versões derivadas em 50% com o
## entalhe do topo preenchido (geradas por tools/generate_ui_derivatives.gd).
## (TEX_MENU_BUTTON2/TEX_SLOT/TEX_SELECTED removidas em 04/12/2026 — os
## arquivos foram excluídos pelo criador: sem uso desde as réplicas flat G44-G46.)
## TEX_MENU_BUTTON_SRC (MenuButton.png) removida em 07/12/2026 — arquivo excluído
## pelo criador; painéis de madeira não usados atualmente no jogo.
const TEX_CONTAINER := "res://assets/ui/generated/container1_half.png"
## Sprites de interface do criador (spec de integração 10/11/2026) —
## pixel art LibreSprite; exibir com filtro NEAREST e escala uniforme.
const TEX_CRUNCHIES := "res://assets/sprites/ui_crunchies_icon.png"
## (TEX_HOTBAR_SECONDARY removida 07/12/2026 — hotbar secundária fora da tela,
## PD-52; arquivo ui_hotbar_secondary.png excluído pelo criador.)
const TEX_ITEM_SWORD := "res://assets/sprites/item_sword.png"
## (TEX_ITEM_BOW removida 07/12/2026 — arquivo item_bow.png excluído pelo criador;
## Neko ainda não recebeu arco, PD-52.)
const TEX_HEART_FULL := "res://assets/sprites/ui_heart_full.png"
const TEX_HEART_HALF := "res://assets/sprites/ui_heart_half.png"
const TEX_HEART_EMPTY := "res://assets/sprites/ui_heart_empty.png"
const TEX_HEART_CRACK := "res://assets/sprites/ui_heart_crack.png"
const TEX_MAP_LOCKED := "res://assets/sprites/ui_map_locked.png"

static var _cached: Theme
static var _title_font: Font
static var _body_font: FontVariation
static var _button_font: FontVariation
static var _black_font: FontVariation


static func get_title_font() -> Font:
	if _title_font == null:
		_title_font = _load_font(FONT_TITLE)
	return _title_font


static func get_body_font() -> FontVariation:
	if _body_font == null:
		_body_font = _make_variation(BODY_WEIGHT)
	return _body_font


static func get_button_font() -> FontVariation:
	if _button_font == null:
		_button_font = _make_variation(BUTTON_WEIGHT)
	return _button_font


## Peso Black (900) — números de destaque (ex.: nível no indicador de XP).
static func get_black_font() -> FontVariation:
	if _black_font == null:
		_black_font = _make_variation(900)
	return _black_font


## AK-040: falha de caminho nunca mais silenciosa.
static func _load_font(path: String) -> Font:
	if not ResourceLoader.exists(path):
		push_warning("UiTheme: fonte não encontrada — %s (texto usará a fonte padrão)" % path)
		return null
	return load(path) as Font


## Nunito Sans variável com peso explícito (AK-110): a chave é a tag
## OpenType "wght" obtida por name_to_tag (verificada na 4.7.2).
static func _make_variation(weight: int) -> FontVariation:
	var variation := FontVariation.new()
	variation.base_font = _load_font(FONT_MAIN)
	variation.variation_opentype = {
		TextServerManager.get_primary_interface().name_to_tag("wght"): float(weight),
	}
	return variation


static func _wood_texture(path: String, margin_l: float, margin_t: float,
		margin_r: float, margin_b: float) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = load(path)
	style.texture_margin_left = margin_l
	style.texture_margin_top = margin_t
	style.texture_margin_right = margin_r
	style.texture_margin_bottom = margin_b
	return style


static func _button_wood() -> StyleBoxTexture:
	# Pré-redimensionada (488×88): margens ~1:1 com a escala 2× da UI.
	var style := _wood_texture(TEX_MENU_BUTTON, 30.0, 15.0, 30.0, 22.0)
	style.content_margin_left = 24.0
	style.content_margin_right = 24.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 10.0
	return style


static func _panel_wood() -> StyleBoxTexture:
	var style := _wood_texture(TEX_CONTAINER, 17.0, 14.0, 17.0, 22.0)
	style.content_margin_left = 16.0
	style.content_margin_right = 16.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 14.0
	return style


static func get_theme() -> Theme:
	if _cached != null:
		return _cached
	var theme := Theme.new()
	theme.default_font_size = 14
	var body := get_body_font()
	if body.base_font != null:
		theme.default_font = body
	var button_font := get_button_font()
	if button_font.base_font != null:
		theme.set_font("font", "Button", button_font)

	# Painéis: madeira (Container1) — texto escuro por padrão dentro deles.
	theme.set_stylebox("panel", "PanelContainer", _panel_wood())
	theme.set_stylebox("panel", "Panel", _panel_wood())
	theme.set_color("font_color", "Label", WOOD_TEXT)

	# Botões: barra de madeira (MenuButton) com texto escuro.
	theme.set_font_size("font_size", "Button", 15)
	theme.set_color("font_color", "Button", WOOD_TEXT)
	theme.set_color("font_hover_color", "Button", Color(0.12, 0.05, 0.02))
	theme.set_color("font_focus_color", "Button", Color(0.12, 0.05, 0.02))
	theme.set_color("font_pressed_color", "Button", Color(0.08, 0.03, 0.01))
	theme.set_color("font_disabled_color", "Button", Color(0.3, 0.22, 0.18, 0.6))
	var btn_normal := _button_wood()
	btn_normal.modulate_color = Color(0.96, 0.92, 0.88)
	theme.set_stylebox("normal", "Button", btn_normal)
	var btn_hover := _button_wood()
	btn_hover.modulate_color = Color(1.12, 1.02, 0.9)
	theme.set_stylebox("hover", "Button", btn_hover)
	var btn_pressed := _button_wood()
	btn_pressed.modulate_color = Color(0.78, 0.68, 0.58)
	theme.set_stylebox("pressed", "Button", btn_pressed)
	var btn_disabled := _button_wood()
	btn_disabled.modulate_color = Color(0.75, 0.72, 0.7, 0.75)
	theme.set_stylebox("disabled", "Button", btn_disabled)
	var btn_focus := StyleBoxFlat.new()
	btn_focus.bg_color = Color(1.0, 0.9, 0.5, 0.06)
	btn_focus.border_color = GOLD
	btn_focus.set_border_width_all(2)
	btn_focus.set_corner_radius_all(8)
	theme.set_stylebox("focus", "Button", btn_focus)

	var line_edit := StyleBoxFlat.new()
	line_edit.bg_color = Color(0.03, 0.035, 0.05)
	line_edit.border_color = GOLD_SOFT
	line_edit.set_border_width_all(1)
	line_edit.set_corner_radius_all(5)
	theme.set_stylebox("normal", "LineEdit", line_edit)
	theme.set_stylebox("focus", "LineEdit", _focus_style())
	theme.set_color("font_color", "LineEdit", TEXT)

	_cached = theme
	return theme


static func _focus_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1.0, 0.85, 0.4, 0.14)
	style.border_color = GOLD
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	return style


static func make_dim(parent: Control) -> ColorRect:
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.012, 0.02, 0.78)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(dim)
	return dim


## Título em Cinzel. `on_wood = true` usa marrom-escuro (sobre painéis de
## madeira); o padrão dourado serve para fundos escuros (3D/céu).
static func make_title(text: String, size: int = 34, on_wood: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	if get_title_font() != null:
		label.add_theme_font_override("font", get_title_font())
	label.add_theme_color_override("font_color", WOOD_TITLE if on_wood else GOLD)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9) if not on_wood else Color(0.9, 0.82, 0.7, 0.55))
	label.add_theme_constant_override("outline_size", 6 if not on_wood else 3)
	return label


## G52: sons de hover/press em todos os botões (igual na tela inicial).
## Chamar após criar qualquer Button para conectar os sons automaticamente.
const HOVER_SFX := "res://assets/audio/sfx/ui/ui_hover.mp3"
static var _hover_stream: AudioStream
static var _press_stream: AudioStream


static func add_button_sounds(button: Button) -> void:
	if _hover_stream == null:
		_hover_stream = load(HOVER_SFX)
	if _hover_stream == null:
		return
	button.mouse_entered.connect(func() -> void:
		var p := AudioStreamPlayer.new()
		p.stream = _hover_stream
		p.bus = "SFX" if AudioServer.get_bus_index("SFX") != -1 else "Master"
		p.volume_db = -6.0
		p.finished.connect(p.queue_free)
		p.autoplay = true
		button.get_tree().root.add_child(p)
		p.play())
