class_name UiTheme
extends RefCounted

## Tema de interface centralizado do Adventure Kitty (menus, diálogos,
## inventário, resumo). Linguagem visual: painéis azul-noite com bordas
## douradas envelhecidas, cantos arredondados e hierarquia tipográfica
## clara. Construído por código — a fonte padrão da Godot é estilizada
## (contornos, tamanhos e espaçamentos) até a definição tipográfica
## definitiva do projeto.

const GOLD := Color(0.78, 0.62, 0.28)
const GOLD_SOFT := Color(0.78, 0.62, 0.28, 0.55)
const PANEL_BG := Color(0.055, 0.06, 0.09, 0.96)
const TEXT := Color(0.92, 0.9, 0.85)
const TEXT_DIM := Color(0.58, 0.6, 0.68)
const ACCENT := Color(0.91, 0.53, 0.18)

## Fontes opcionais: solte um .ttf em assets/ui/fonts/ e ele é aplicado a
## toda a UI automaticamente (main.ttf = textos; title.ttf = títulos).
const FONT_MAIN_PATH := "res://assets/ui/fonts/main.ttf"
const FONT_TITLE_PATH := "res://assets/ui/fonts/title.ttf"

static var _cached: Theme
static var _title_font: Font


static func get_title_font() -> Font:
	if _title_font == null and ResourceLoader.exists(FONT_TITLE_PATH):
		_title_font = load(FONT_TITLE_PATH)
	return _title_font


static func get_theme() -> Theme:
	if _cached != null:
		return _cached
	var theme := Theme.new()
	theme.default_font_size = 14
	if ResourceLoader.exists(FONT_MAIN_PATH):
		theme.default_font = load(FONT_MAIN_PATH)

	theme.set_stylebox("panel", "PanelContainer", _panel_style(PANEL_BG))
	theme.set_stylebox("panel", "Panel", _panel_style(PANEL_BG))

	theme.set_color("font_color", "Button", TEXT)
	theme.set_color("font_hover_color", "Button", GOLD)
	theme.set_color("font_focus_color", "Button", GOLD)
	theme.set_color("font_pressed_color", "Button", ACCENT)
	theme.set_color("font_disabled_color", "Button", Color(0.4, 0.42, 0.48))
	theme.set_font_size("font_size", "Button", 15)
	theme.set_stylebox("normal", "Button", _button_style(false))
	theme.set_stylebox("hover", "Button", _button_style(true))
	theme.set_stylebox("pressed", "Button", _button_style(true, true))
	theme.set_stylebox("focus", "Button", _focus_style())
	theme.set_stylebox("disabled", "Button", _button_style(false, false, 0.5))

	theme.set_color("font_color", "Label", TEXT)
	theme.set_color("default_color", "RichTextLabel", TEXT)

	var line_edit := _panel_style(Color(0.03, 0.035, 0.05))
	theme.set_stylebox("normal", "LineEdit", line_edit)
	theme.set_stylebox("focus", "LineEdit", _focus_style())
	theme.set_color("font_color", "LineEdit", TEXT)

	_cached = theme
	return theme


static func _panel_style(bg: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = GOLD_SOFT
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
	return style


static func _button_style(hover: bool, pressed: bool = false, alpha: float = 1.0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.1, 0.14, alpha) if not hover else Color(0.13, 0.14, 0.2, alpha)
	if pressed:
		style.bg_color = Color(0.17, 0.15, 0.1, alpha)
	style.border_color = GOLD if hover else GOLD_SOFT
	style.set_border_width_all(1 if not hover else 2)
	style.set_corner_radius_all(5)
	style.content_margin_left = 18.0
	style.content_margin_right = 18.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	return style


static func _focus_style() -> StyleBoxFlat:
	var style := _button_style(true)
	style.border_color = GOLD
	style.set_border_width_all(2)
	return style


static func make_dim(parent: Control) -> ColorRect:
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.012, 0.02, 0.78)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(dim)
	return dim


static func make_title(text: String, size: int = 34) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	if get_title_font() != null:
		label.add_theme_font_override("font", get_title_font())
	label.add_theme_color_override("font_color", GOLD)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	label.add_theme_constant_override("outline_size", 6)
	return label
