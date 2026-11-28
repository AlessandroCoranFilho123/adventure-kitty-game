class_name InventoryUi
extends CanvasLayer

## Inventário — réplica EXATA do spec inventario.html do criador
## (21/11/2026, G46 item 4): painel escuro com ABAS Itens / Mapa, grade de
## 5 colunas com detalhes do item selecionado e o MAPA sempre visível na
## aba Mapa (o toggle por M foi REMOVIDO — open_map deixou de existir).
## Sem assets de madeira (StyleBoxFlat; escala = HTML px ÷ 2, base 640×360).
## O inventário PAUSA o jogo enquanto aberto.

signal closed

const PANEL_BG := Color(0.075, 0.071, 0.063, 0.91)         # rgba(19,18,16,.91)
const PANEL_HOVER_BG := Color(0.153, 0.137, 0.114, 0.88)   # rgba(39,35,29,.88)
const SLOT_BG := Color(0.0, 0.0, 0.0, 0.22)
const AREA_BG := Color(1.0, 1.0, 1.0, 0.025)
const BORDER := Color(0.863, 0.773, 0.616, 0.25)           # rgba(220,197,157,.25)
const BORDER_SLOT := Color(0.863, 0.773, 0.616, 0.20)
const BORDER_HOVER := Color(1.0, 0.706, 0.369, 0.70)
const WHITE := Color("f5f1e9")
const MUTED := Color("bdb6a9")
const ORANGE := Color("ff941f")
const ORANGE_LIGHT := Color("ffb45e")

## Ícone/tipo por id de item (ícones reais onde existem; os demais ficam
## com o swatch de cor até o criador produzir os ícones — PD-04 família).
const ITEM_ICONS: Dictionary = {
	"weapon_common_sword": {"texture": "res://assets/sprites/item_sword.png", "type": "Arma"},
	"weapon_bow": {"texture": "res://assets/sprites/item_bow.png", "type": "Arma"},
}

const GRID_COLUMNS: int = 5

var inventory: Inventory

var _root: Control
var _items_page: Control
var _map_page: Control
var _missions_page: Control
var _tab_buttons: Array[Button] = []
var _tab_underlines: Array[ColorRect] = []

# ---- Mapa (G59 — Fase 3): escopo, zoom/arrasto, marcadores, névoa ----
var _kingdom_objectives: KingdomObjectives = null
var _unlocked_rest_points: Array = []
var _context_player: Player3D = null
var _map_scope := 0                 # 0 = reino atual; 1 = Zephyros (provisório)
var _last_kingdom_id := "kirigakure"
var _map_zoom := 1.0
var _map_offset := Vector2.ZERO
var _map_dragging := false
var _map_holder: Control
var _map_surface: Control
var _map_marker_root: Control
var _map_kingdom_label: Label
var _map_explore_label: Label
var _zephyros_root: Control
var _map_view_root: Control
var _current_page := 0
var _grid: GridContainer
var _slots: Array[PanelContainer] = []
var _detail_icon_box: PanelContainer
var _detail_icon_swatch: ColorRect
var _detail_icon_texture: TextureRect
var _detail_name: Label
var _detail_type: Label
var _detail_description: Label
var _detail_quantity: Label
var _selected: int = -1
var _items: Array[Dictionary] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# G52: sons de hover em todos os botões (igual na tela inicial).
	for node: Node in find_children("*", "Button", true, false):
		UiTheme.add_button_sounds(node as Button)
	visible = false
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.theme = UiTheme.get_theme()
	add_child(_root)
	# Véu do HTML (gradiente .48→.68 sobre o jogo, aproximado).
	var veil := ColorRect.new()
	veil.color = Color(0.031, 0.027, 0.024, 0.58)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(veil)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -262
	panel.offset_right = 262
	panel.offset_top = -165
	panel.offset_bottom = 165
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = PANEL_BG
	panel_style.border_color = BORDER
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(4)
	panel_style.content_margin_left = 15.5
	panel_style.content_margin_right = 15.5
	panel_style.content_margin_top = 13.5
	panel_style.content_margin_bottom = 11.0
	panel.add_theme_stylebox_override("panel", panel_style)
	_root.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 11)
	panel.add_child(vbox)

	vbox.add_child(_build_header())
	vbox.add_child(_build_tabs())
	_items_page = _build_items_page()
	vbox.add_child(_items_page)
	_map_page = _build_map_page()
	vbox.add_child(_map_page)
	_missions_page = _build_missions_page()
	vbox.add_child(_missions_page)
	_set_tab(0)


# ------------------------------------------------------------------ header
func _build_header() -> Control:
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	var title_area := VBoxContainer.new()
	title_area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_area.add_theme_constant_override("separation", 1)
	var title := Label.new()
	title.text = "Inventário"
	if UiTheme.get_title_font() != null:
		title.add_theme_font_override("font", UiTheme.get_title_font())
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", WHITE)
	title.add_theme_constant_override("outline_size", 0)
	title_area.add_child(title)
	header.add_child(title_area)
	# G47: "Fechar" no cabeçalho com a função de fechar (o rodapé saiu).
	var close_button := Button.new()
	close_button.text = "Fechar"
	close_button.focus_mode = Control.FOCUS_ALL
	close_button.add_theme_font_override("font", UiTheme.get_button_font())
	close_button.add_theme_font_size_override("font_size", 6)
	var hint_style := StyleBoxFlat.new()
	hint_style.bg_color = Color(0, 0, 0, 0)
	hint_style.content_margin_left = 2.0
	hint_style.content_margin_right = 2.0
	hint_style.content_margin_top = 3.0
	hint_style.content_margin_bottom = 3.0
	var hint_focus := hint_style.duplicate() as StyleBoxFlat
	close_button.add_theme_stylebox_override("normal", hint_style)
	close_button.add_theme_stylebox_override("hover", hint_style)
	close_button.add_theme_stylebox_override("pressed", hint_style)
	close_button.add_theme_stylebox_override("focus", hint_focus)
	close_button.add_theme_color_override("font_color", MUTED)
	close_button.add_theme_color_override("font_hover_color", ORANGE_LIGHT)
	close_button.add_theme_color_override("font_pressed_color", ORANGE_LIGHT)
	close_button.add_theme_color_override("font_focus_color", MUTED)
	close_button.pressed.connect(close)
	close_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(close_button)
	return header


# -------------------------------------------------------------------- abas
func _build_tabs() -> Control:
	var bar := VBoxContainer.new()
	bar.add_theme_constant_override("separation", 0)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 4)
	bar.add_child(tabs)
	for entry: Dictionary in [{"label": "Itens", "page": 0}, {"label": "Mapa", "page": 1}, {"label": "Missões", "page": 2}]:
		var tab := Button.new()
		tab.text = entry["label"]
		tab.custom_minimum_size = Vector2(58, 0)
		tab.focus_mode = Control.FOCUS_ALL
		tab.add_theme_font_override("font", UiTheme.get_button_font())
		tab.add_theme_font_size_override("font_size", 7)
		var transparent := StyleBoxFlat.new()
		transparent.bg_color = Color(0, 0, 0, 0)
		transparent.content_margin_left = 9.5
		transparent.content_margin_right = 9.5
		transparent.content_margin_top = 5.5
		transparent.content_margin_bottom = 6.5
		var focus := transparent.duplicate() as StyleBoxFlat
		tab.add_theme_stylebox_override("normal", transparent)
		tab.add_theme_stylebox_override("hover", transparent)
		tab.add_theme_stylebox_override("pressed", transparent)
		tab.add_theme_stylebox_override("focus", focus)
		tab.add_theme_color_override("font_color", MUTED)
		tab.add_theme_color_override("font_hover_color", WHITE)
		tab.add_theme_color_override("font_pressed_color", ORANGE_LIGHT)
		tab.add_theme_color_override("font_focus_color", MUTED)
		tab.add_theme_color_override("font_hover_pressed_color", ORANGE_LIGHT)
		var underline := ColorRect.new()
		underline.color = ORANGE
		underline.custom_minimum_size = Vector2(0, 1.5)
		underline.visible = false
		var index: int = entry["page"]
		tab.pressed.connect(_set_tab.bind(index))
		tabs.add_child(tab)
		_tab_buttons.append(tab)
		_tab_underlines.append(underline)
		tabs.add_child(underline)
	var border := ColorRect.new()
	border.color = BORDER
	border.custom_minimum_size = Vector2(0, 1)
	bar.add_child(border)
	return bar


func _set_tab(index: int) -> void:
	_current_page = index
	if index == 1:
		# A holder pode ter sido dimensionada com a aba escondida —
		# re-aplica a visão quando o mapa fica visível (deferred: o
		# layout resolve no frame seguinte).
		_refresh_map_view.call_deferred()
	for i: int in _tab_buttons.size():
		var active: bool = i == index
		_tab_buttons[i].add_theme_color_override("font_color",
				ORANGE_LIGHT if active else MUTED)
		_tab_underlines[i].visible = active
	_items_page.visible = index == 0
	_map_page.visible = index == 1
	_missions_page.visible = index == 2


# -------------------------------------------------------------- aba Itens
func _build_items_page() -> Control:
	var layout := HBoxContainer.new()
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 10)
	layout.custom_minimum_size = Vector2(0, 190)

	# Área de itens.
	var items_area := PanelContainer.new()
	items_area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	items_area.size_flags_stretch_ratio = 1.35
	items_area.add_theme_stylebox_override("panel", _area_style(9.0))
	layout.add_child(items_area)
	var items_box := VBoxContainer.new()
	items_box.add_theme_constant_override("separation", 8)
	items_area.add_child(items_box)
	# Sem título interno: o nome já está na ABA (duplicata removida — G59).

	_grid = GridContainer.new()
	_grid.columns = GRID_COLUMNS
	_grid.add_theme_constant_override("h_separation", 5)
	_grid.add_theme_constant_override("v_separation", 5)
	_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	items_box.add_child(_grid)
	for i: int in GRID_COLUMNS * 3:
		var slot := _make_item_slot(i)
		_grid.add_child(slot["panel"])
		_slots.append(slot["panel"])

	# Área de detalhes.
	var details := PanelContainer.new()
	details.custom_minimum_size = Vector2(115, 0)
	details.add_theme_stylebox_override("panel", _area_style(11.0))
	layout.add_child(details)
	var details_box := VBoxContainer.new()
	details_box.alignment = BoxContainer.ALIGNMENT_CENTER
	details_box.add_theme_constant_override("separation", 4)
	details.add_child(details_box)
	_detail_icon_box = PanelContainer.new()
	_detail_icon_box.custom_minimum_size = Vector2(52, 52)
	_detail_icon_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var icon_style := StyleBoxFlat.new()
	icon_style.bg_color = SLOT_BG
	icon_style.border_color = BORDER
	icon_style.set_border_width_all(1)
	icon_style.set_corner_radius_all(3)
	_detail_icon_box.add_theme_stylebox_override("panel", icon_style)
	_detail_icon_texture = TextureRect.new()
	_detail_icon_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_detail_icon_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_detail_icon_texture.set_anchors_preset(Control.PRESET_FULL_RECT)
	_detail_icon_texture.offset_left = 8
	_detail_icon_texture.offset_right = -8
	_detail_icon_texture.offset_top = 8
	_detail_icon_texture.offset_bottom = -8
	_detail_icon_texture.visible = false
	_detail_icon_box.add_child(_detail_icon_texture)
	_detail_icon_swatch = ColorRect.new()
	_detail_icon_swatch.set_anchors_preset(Control.PRESET_FULL_RECT)
	_detail_icon_swatch.offset_left = 12
	_detail_icon_swatch.offset_right = -12
	_detail_icon_swatch.offset_top = 12
	_detail_icon_swatch.offset_bottom = -12
	_detail_icon_swatch.visible = false
	_detail_icon_box.add_child(_detail_icon_swatch)
	details_box.add_child(_detail_icon_box)
	_detail_name = Label.new()
	_detail_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if UiTheme.get_title_font() != null:
		_detail_name.add_theme_font_override("font", UiTheme.get_title_font())
	_detail_name.add_theme_font_size_override("font_size", 9)
	_detail_name.add_theme_color_override("font_color", WHITE)
	_detail_name.add_theme_constant_override("outline_size", 0)
	details_box.add_child(_detail_name)
	_detail_type = Label.new()
	_detail_type.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detail_type.add_theme_font_override("font", UiTheme.get_button_font())
	_detail_type.add_theme_font_size_override("font_size", 6)
	_detail_type.add_theme_color_override("font_color", ORANGE_LIGHT)
	details_box.add_child(_detail_type)
	_detail_description = Label.new()
	_detail_description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detail_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_description.custom_minimum_size = Vector2(100, 0)
	_detail_description.add_theme_font_override("font", UiTheme.get_body_font())
	_detail_description.add_theme_font_size_override("font_size", 6)
	_detail_description.add_theme_color_override("font_color", MUTED)
	details_box.add_child(_detail_description)
	var divider := ColorRect.new()
	divider.color = BORDER
	divider.custom_minimum_size = Vector2(0, 1)
	divider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details_box.add_child(divider)
	_detail_quantity = Label.new()
	_detail_quantity.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detail_quantity.add_theme_font_override("font", UiTheme.get_body_font())
	_detail_quantity.add_theme_font_size_override("font_size", 6)
	_detail_quantity.add_theme_color_override("font_color", MUTED)
	details_box.add_child(_detail_quantity)
	_set_detail_empty()
	return layout


func _area_style(margin: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = AREA_BG
	style.border_color = BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = margin
	style.content_margin_right = margin
	style.content_margin_top = margin
	style.content_margin_bottom = margin
	return style


func _make_item_slot(index: int) -> Dictionary:
	var slot := PanelContainer.new()
	slot.custom_minimum_size = Vector2(52, 52)
	slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	slot.mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = SLOT_BG
	style.border_color = BORDER_SLOT
	style.set_border_width_all(1)
	style.set_corner_radius_all(2)
	slot.add_theme_stylebox_override("panel", style)
	slot.set_meta("index", index)
	var texture := TextureRect.new()
	texture.name = "Icon"
	texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture.set_anchors_preset(Control.PRESET_FULL_RECT)
	texture.offset_left = 10
	texture.offset_right = -10
	texture.offset_top = 10
	texture.offset_bottom = -10
	texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture.visible = false
	slot.add_child(texture)
	var swatch := ColorRect.new()
	swatch.name = "Swatch"
	swatch.set_anchors_preset(Control.PRESET_FULL_RECT)
	swatch.offset_left = 14
	swatch.offset_right = -14
	swatch.offset_top = 14
	swatch.offset_bottom = -14
	swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	swatch.visible = false
	slot.add_child(swatch)
	var count := Label.new()
	count.name = "Count"
	count.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	count.offset_left = -22
	count.offset_top = -14
	count.offset_right = -4
	count.offset_bottom = -2
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count.add_theme_font_override("font", UiTheme.get_button_font())
	count.add_theme_font_size_override("font_size", 6)
	count.add_theme_color_override("font_color", WHITE)
	count.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	count.add_theme_constant_override("shadow_offset_y", 1)
	count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(count)
	slot.gui_input.connect(_on_slot_input.bind(index))
	return {"panel": slot, "style": style}


# -------------------------------------------------------------- aba Mapa
func _build_missions_page() -> Control:
	# G53 (P10/G48): aba de MISSÕES — o jogador relê o objetivo atual depois
	# que o banner de 2 s some (QUESTS §2.2).
	var missions_area := PanelContainer.new()
	missions_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	missions_area.add_theme_stylebox_override("panel", _area_style(9.0))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	missions_area.add_child(box)
	var heading := HBoxContainer.new()
	var heading_hint := Label.new()
	heading_hint.text = "Objetivos da jornada"
	heading_hint.add_theme_font_override("font", UiTheme.get_body_font())
	heading_hint.add_theme_font_size_override("font_size", 6)
	heading_hint.add_theme_color_override("font_color", MUTED)
	heading.add_child(heading_hint)
	box.add_child(heading)

	var mission_card := PanelContainer.new()
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color(0.0, 0.0, 0.0, 0.17)
	card_style.border_color = Color(0.863, 0.773, 0.616, 0.16)
	card_style.set_border_width_all(1)
	card_style.set_corner_radius_all(2)
	card_style.content_margin_left = 7.5
	card_style.content_margin_right = 7.5
	card_style.content_margin_top = 6.5
	card_style.content_margin_bottom = 6.5
	mission_card.add_theme_stylebox_override("panel", card_style)
	box.add_child(mission_card)
	var card_box := VBoxContainer.new()
	card_box.add_theme_constant_override("separation", 3)
	mission_card.add_child(card_box)
	var mission_title := Label.new()
	mission_title.name = "MissionTitle"
	mission_title.text = "OBJETIVO ATUAL"
	mission_title.add_theme_font_override("font", UiTheme.get_button_font())
	mission_title.add_theme_font_size_override("font_size", 7)
	mission_title.add_theme_color_override("font_color", WHITE)
	card_box.add_child(mission_title)
	var mission_desc := Label.new()
	mission_desc.name = "MissionDesc"
	mission_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mission_desc.add_theme_font_override("font", UiTheme.get_body_font())
	mission_desc.add_theme_font_size_override("font_size", 6)
	mission_desc.add_theme_color_override("font_color", MUTED)
	card_box.add_child(mission_desc)
	var status_row := HBoxContainer.new()
	status_row.add_theme_constant_override("separation", 3)
	card_box.add_child(status_row)
	var dot := ColorRect.new()
	dot.custom_minimum_size = Vector2(3, 3)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dot.color = ORANGE_LIGHT
	status_row.add_child(dot)
	var status_label := Label.new()
	status_label.name = "MissionStatus"
	status_label.text = "EM ANDAMENTO"
	status_label.add_theme_font_override("font", UiTheme.get_button_font())
	status_label.add_theme_font_size_override("font_size", 5)
	status_label.add_theme_color_override("font_color", ORANGE_LIGHT)
	status_row.add_child(status_label)
	return missions_area


func _build_map_page() -> Control:
	# Frame aprovado mantido (réplica do map.html: selo, bússola, cartucho);
	# a ilustração SVG deu lugar ao MAPA REAL capturado da cena (G59 Fase 2).
	var map_area := PanelContainer.new()
	map_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_area.add_theme_stylebox_override("panel", _area_style(8.0))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	map_area.add_child(box)

	# Título do reino CENTRALIZADO (sem duplicar o nome da aba).
	_map_kingdom_label = Label.new()
	_map_kingdom_label.name = "KingdomTitle"
	_map_kingdom_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_map_kingdom_label.add_theme_font_override("font", UiTheme.get_button_font())
	_map_kingdom_label.add_theme_font_size_override("font_size", 7)
	_map_kingdom_label.add_theme_color_override("font_color", ORANGE_LIGHT)
	box.add_child(_map_kingdom_label)

	# % de exploração do reino (emenda G28/GDD 11.5) — chip discreto.
	_map_explore_label = Label.new()
	_map_explore_label.name = "Exploration"
	_map_explore_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_map_explore_label.add_theme_font_override("font", UiTheme.get_button_font())
	_map_explore_label.add_theme_font_size_override("font_size", 6)
	_map_explore_label.add_theme_color_override("font_color", WHITE)
	box.add_child(_map_explore_label)

	# .map-illustration: moldura sobre a água da carta.
	var illustration := PanelContainer.new()
	illustration.name = "MapIllustration"
	illustration.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var illus_style := StyleBoxFlat.new()
	illus_style.bg_color = Color("6eb9b5")
	illus_style.border_color = Color(0.863, 0.773, 0.616, 0.28)
	illus_style.set_border_width_all(1)
	illus_style.set_corner_radius_all(2)
	illus_style.content_margin_left = 8.0
	illus_style.content_margin_right = 8.0
	illus_style.content_margin_top = 8.0
	illus_style.content_margin_bottom = 8.0
	illustration.add_theme_stylebox_override("panel", illus_style)
	box.add_child(illustration)
	_map_holder = Control.new()
	_map_holder.name = "MapHolder"
	_map_holder.clip_contents = true
	_map_holder.custom_minimum_size = Vector2(0, 150)
	_map_holder.gui_input.connect(_on_map_gui_input)
	illustration.add_child(_map_holder)
	_map_holder.resized.connect(_apply_map_transform)

	# Visão do REINO: textura real capturada + marcadores dinâmicos.
	_map_view_root = Control.new()
	_map_view_root.name = "KingdomMap"
	_map_holder.add_child(_map_view_root)
	_map_surface = Control.new()
	_map_surface.name = "MapSurface"
	_map_view_root.add_child(_map_surface)
	var texture := TextureRect.new()
	texture.name = "MapArt"
	texture.texture = load(KingdomMaps.kingdom_texture("kirigakure"))
	texture.size = Vector2(KingdomMaps.MAP_SIZE_PX, KingdomMaps.MAP_SIZE_PX)
	texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture.stretch_mode = TextureRect.STRETCH_SCALE
	texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map_surface.add_child(texture)
	_map_marker_root = Control.new()
	_map_marker_root.name = "Markers"
	_map_marker_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map_holder.add_child(_map_marker_root)

	# Visão de ZEPHYROS — layout PLACEHOLDER marcado PROVISÓRIO (G59 §6:
	# Fase 4 bloqueada até o criador definir o layout oficial).
	_zephyros_root = _build_zephyros()
	_map_holder.add_child(_zephyros_root)

	# Frame aprovado: selo, bússola e cartucho.
	var stamp := _map_chip("ZEPHYROS · CARTA ILUSTRADA")
	stamp.position = Vector2(8.5, 7.5)
	stamp.rotation_degrees = -2.0
	_map_holder.add_child(stamp)
	var compass := PanelContainer.new()
	var compass_style := StyleBoxFlat.new()
	compass_style.bg_color = Color(0.937, 0.882, 0.722, 0.9)
	compass_style.border_color = Color(0.286, 0.239, 0.188, 0.5)
	compass_style.set_border_width_all(1)
	compass_style.content_margin_left = 5.0
	compass_style.content_margin_right = 5.0
	compass_style.content_margin_top = 3.0
	compass_style.content_margin_bottom = 3.0
	compass.add_theme_stylebox_override("panel", compass_style)
	var compass_box := VBoxContainer.new()
	compass_box.alignment = BoxContainer.ALIGNMENT_CENTER
	compass.add_child(compass_box)
	var compass_n := Label.new()
	compass_n.text = "N"
	compass_n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if UiTheme.get_title_font() != null:
		compass_n.add_theme_font_override("font", UiTheme.get_title_font())
	compass_n.add_theme_font_size_override("font_size", 5)
	compass_n.add_theme_color_override("font_color", Color("463d30"))
	compass_box.add_child(compass_n)
	var needle := Label.new()
	needle.text = "▲"
	needle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	needle.add_theme_font_size_override("font_size", 12)
	needle.add_theme_color_override("font_color", Color("9d4d2c"))
	compass_box.add_child(needle)
	compass.anchor_left = 1.0
	compass.anchor_right = 1.0
	compass.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	compass.offset_left = -56.5
	compass.offset_right = -8.5
	compass.offset_top = 7.5
	_map_holder.add_child(compass)
	var cartridge := _map_chip("KIRIGAKURE")
	cartridge.anchor_top = 1.0
	cartridge.anchor_bottom = 1.0
	cartridge.grow_vertical = Control.GROW_DIRECTION_BEGIN
	cartridge.position = Vector2(17.0, -30.0)
	_map_holder.add_child(cartridge)

	# Dica dinâmica de alternância (G46 — binding_text).
	var scope_hint := HBoxContainer.new()
	scope_hint.alignment = BoxContainer.ALIGNMENT_CENTER
	scope_hint.add_theme_constant_override("separation", 4)
	box.add_child(scope_hint)
	scope_hint.add_child(_map_key_chip(GameSettings.binding_text(
			&"map_toggle_scope")))
	var scope_label := Label.new()
	scope_label.text = "ALTERNAR MAPA"
	scope_label.add_theme_font_override("font", UiTheme.get_button_font())
	scope_label.add_theme_font_size_override("font_size", 6)
	scope_label.add_theme_color_override("font_color", WHITE)
	scope_hint.add_child(scope_label)
	return map_area


## Visão de ZEPHYROS: grade dos 10 reinos (nomes oficiais) — reinos com
## mapa abrem ao clique; reinos sem mapa ficam SOB NÉVOA (desabilitados:
## clique, teclado e gamepad não contornam — a textura nem existe).
func _build_zephyros() -> Control:
	var root_panel := PanelContainer.new()
	root_panel.name = "Zephyros"
	var fog_style := StyleBoxFlat.new()
	fog_style.bg_color = Color(0.075, 0.071, 0.063, 0.94)
	fog_style.border_color = Color(0.863, 0.773, 0.616, 0.25)
	fog_style.set_border_width_all(1)
	fog_style.set_corner_radius_all(2)
	root_panel.add_theme_stylebox_override("panel", fog_style)
	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 4)
	root_panel.add_child(vbox)
	var title := Label.new()
	title.text = "ZEPHYROS — MAPA GERAL (PROVISÓRIO — layout oficial pendente)"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", UiTheme.get_button_font())
	title.add_theme_font_size_override("font_size", 6)
	title.add_theme_color_override("font_color", MUTED)
	vbox.add_child(title)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 4)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.add_child(grid)
	for kingdom: Dictionary in KingdomMaps.KINGDOMS:
		var owned: bool = _kingdom_objectives != null \
				and _kingdom_objectives.has_map(kingdom["id"])
		var button := Button.new()
		button.text = kingdom["name"] if owned \
				else "%s — bloqueado (mapa não comprado)" % kingdom["name"]
		button.disabled = not owned
		button.focus_mode = Control.FOCUS_ALL if owned \
				else Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(150, 0)
		button.add_theme_font_override("font", UiTheme.get_button_font())
		button.add_theme_font_size_override("font_size", 6)
		if owned:
			button.pressed.connect(func() -> void:
				_last_kingdom_id = kingdom["id"]
				_map_scope = 0
				_refresh_map_view())
		grid.add_child(button)
	return root_panel


## Chips de tecla do rodapé do mapa (dica dinâmica de alternância — G46).
func _map_key_chip(text: String) -> PanelContainer:
	var chip := PanelContainer.new()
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
	label.add_theme_font_override("font", UiTheme.get_button_font())
	label.add_theme_font_size_override("font_size", 6)
	label.add_theme_color_override("font_color", WHITE)
	chip.add_child(label)
	return chip


## Zoom (roda) e arrasto (botão esquerdo) — nunca contornam a névoa: só a
## visão do reino possuído chega aqui (Zephyros usa botões desabilitados).
func _on_map_gui_input(event: InputEvent) -> void:
	if _map_scope != 0:
		return
	if event is InputEventMouseButton and event.is_pressed():
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_map_zoom = minf(_map_zoom * 1.15, 4.0)
			_apply_map_transform()
			_map_holder.accept_event()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_map_zoom = maxf(_map_zoom / 1.15, 1.0)
			_apply_map_transform()
			_map_holder.accept_event()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			_map_dragging = true
	elif event is InputEventMouseButton \
			and not (event as InputEventMouseButton).is_pressed() \
			and (event as InputEventMouseButton).button_index \
					== MOUSE_BUTTON_LEFT:
		_map_dragging = false
	elif event is InputEventMouseMotion and _map_dragging:
		_map_offset += (event as InputEventMouseMotion).relative
		_apply_map_transform()


## Alternância reino ↔ Zephyros (C) — volta ao ÚLTIMO reino selecionado.
func _toggle_map_scope() -> void:
	_map_scope = 1 - _map_scope
	_refresh_map_view()


## Redesenha o estado visível do mapa (título, %, marcadores, escopo).
func _refresh_map_view() -> void:
	var kingdom_id := _last_kingdom_id
	var owned: bool = _kingdom_objectives != null \
			and _kingdom_objectives.has_map(kingdom_id)
	_map_view_root.visible = _map_scope == 0 and owned
	_zephyros_root.visible = _map_scope == 1 or not owned
	if _map_scope == 0 and owned:
		_map_kingdom_label.text = KingdomMaps.kingdom_name(kingdom_id)
		var percent: float = 0.0
		if _kingdom_objectives != null:
			percent = _kingdom_objectives.exploration_percent(kingdom_id)
		_map_explore_label.text = "Exploração: %d%%" % roundi(percent)
	else:
		_map_kingdom_label.text = "ZEPHYROS"
		_map_explore_label.text = ""
	_map_zoom = 1.0
	_map_offset = Vector2.ZERO
	_apply_map_transform()


## Transformação da superfície: encaixa o mapa-base no holder e aplica
## zoom/arrasto; marcadores ficam FORA da superfície (tamanho constante).
func _apply_map_transform() -> void:
	if _map_surface == null or _map_holder == null \
			or not _map_holder.is_inside_tree():
		return
	var holder_size := _map_holder.size
	if holder_size.x <= 0.0 or holder_size.y <= 0.0:
		return
	var fit: float = minf(holder_size.x, holder_size.y) \
			/ float(KingdomMaps.MAP_SIZE_PX)
	var scale_total := fit * _map_zoom
	var map_px := float(KingdomMaps.MAP_SIZE_PX) * scale_total
	var centered := (holder_size - Vector2(map_px, map_px)) / 2.0
	_map_surface.scale = Vector2(scale_total, scale_total)
	var margin := Vector2(map_px - holder_size.x,
			map_px - holder_size.y) / 2.0
	var offset := Vector2(
			centered.x + clampf(_map_offset.x, -maxf(margin.x, 0.0),
					maxf(margin.x, 0.0)),
			centered.y + clampf(_map_offset.y, -maxf(margin.y, 0.0),
					maxf(margin.y, 0.0)))
	_map_surface.position = offset
	_build_map_markers(offset, scale_total)


## Marcadores dinâmicos (tamanho constante em qualquer zoom): baús (ouro),
## minibosses (vermelho), chefe pendente (roxo) e descanso (marrom). Check
## pequeno AO LADO do ícone quando concluído — marcadores nunca somem.
func _build_map_markers(offset: Vector2 = Vector2.ZERO,
		scale_total: float = 1.0) -> void:
	if _map_marker_root == null:
		return
	for child in _map_marker_root.get_children():
		child.queue_free()
	if _map_scope != 0 or _kingdom_objectives == null:
		return
	for objective: Dictionary in _kingdom_objectives.objectives_for(
			_last_kingdom_id):
		var world_pos: Vector3 = _kingdom_objectives.objective_position(
				objective["id"])
		if world_pos == Vector3.ZERO:
			continue
		var marker := _make_objective_marker(objective["kind"],
				_kingdom_objectives.is_completed(objective["id"]))
		var px := KingdomMaps.world_to_map_px(world_pos)
		marker.position = offset + px * scale_total \
				- marker.custom_minimum_size / 2.0
		_map_marker_root.add_child(marker)
	# Pontos de descanso DESCOBERTOS (G25) — posições reais de REST_POINTS.
	for point: Dictionary in RestMenu.REST_POINTS:
		if not _unlocked_rest_points.has(point["id"]):
			continue
		var rest := _make_rest_marker()
		var px := KingdomMaps.world_to_map_px(point["position"])
		rest.position = offset + px * scale_total \
				- rest.custom_minimum_size / 2.0
		_map_marker_root.add_child(rest)
	# Neko: ponto laranja com a orientação REAL (facing) — G59 §1.5.
	var player: Player3D = _context_player
	if player != null:
		var neko := PanelContainer.new()
		neko.name = "NekoMarker"
		neko.custom_minimum_size = Vector2(9, 9)
		neko.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var neko_style := StyleBoxFlat.new()
		neko_style.bg_color = Color("ff941f")
		neko_style.border_color = Color("463d30")
		neko_style.set_border_width_all(1)
		neko_style.set_corner_radius_all(4)
		neko.add_theme_stylebox_override("panel", neko_style)
		var px := KingdomMaps.world_to_map_px(player.global_position)
		neko.position = offset + px * scale_total - Vector2(4.5, 4.5)
		_map_marker_root.add_child(neko)
		var facing := player.facing()
		if facing.length() > 0.001:
			var heading := ColorRect.new()
			heading.color = Color("463d30")
			heading.size = Vector2(2, 7)
			heading.rotation = atan2(facing.x, facing.z)
			heading.position = Vector2(3.5, 4.5)
			neko.add_child(heading)


## Ícone do objetivo (sem assets novos — formas da paleta da carta):
## baú = quadrado dourado; miniboss = círculo vermelho; chefe pendente =
## quadrado roxo. Check verde AO LADO quando concluído.
func _make_objective_marker(kind: String, completed: bool) -> Control:
	var marker := PanelContainer.new()
	marker.custom_minimum_size = Vector2(10, 9)
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	match kind:
		"miniboss":
			style.bg_color = Color("a9573e")
			style.set_corner_radius_all(4)
		"boss":
			style.bg_color = Color("6b4a8a")
		_:
			style.bg_color = Color("c99a4b")
	style.border_color = Color("463d30")
	style.set_border_width_all(1)
	style.set_corner_radius_all(2)
	marker.add_theme_stylebox_override("panel", style)
	if completed:
		var check := ColorRect.new()
		check.color = Color("2e7d4f")
		check.custom_minimum_size = Vector2(3, 6)
		check.rotation_degrees = 18.0
		check.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		check.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		marker.add_child(check)
	return marker


## Marcador de ponto de descanso (marrom arredondado — ídolo do escultor).
func _make_rest_marker() -> Control:
	var marker := PanelContainer.new()
	marker.custom_minimum_size = Vector2(8, 8)
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color("8a6f52")
	style.border_color = Color("463d30")
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	marker.add_theme_stylebox_override("panel", style)
	return marker


## Chip bege rotulado do mapa (stamp/cartucho — Cinzel, borda marrom).
func _map_chip(text: String) -> PanelContainer:
	var chip := PanelContainer.new()
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.937, 0.882, 0.722, 0.92)
	style.border_color = Color(0.286, 0.239, 0.188, 0.55)
	style.set_border_width_all(1)
	style.set_corner_radius_all(1)
	style.content_margin_left = 5.5
	style.content_margin_right = 5.5
	style.content_margin_top = 3.5
	style.content_margin_bottom = 3.5
	chip.add_theme_stylebox_override("panel", style)
	var label := Label.new()
	label.text = text
	if UiTheme.get_title_font() != null:
		label.add_theme_font_override("font", UiTheme.get_title_font())
	label.add_theme_font_size_override("font_size", 5)
	label.add_theme_color_override("font_color", Color("493d2d"))
	chip.add_child(label)
	return chip


# ------------------------------------------------------------ abrir/fechar
## Contexto do mapa (G59): registro de objetivos + pontos de descanso
## desbloqueados + player (marcador/orientação) — a arena fornece antes do
## toggle. Referências não são guardadas além da sessão aberta.
func set_map_context(registry: KingdomObjectives, rest_points: Array,
		player: Player3D = null) -> void:
	_kingdom_objectives = registry
	_unlocked_rest_points = rest_points
	_context_player = player


func open(player_inventory: Inventory, player: Player3D = null) -> void:
	inventory = player_inventory
	inventory.changed.connect(_refresh)
	visible = true
	get_tree().paused = true
	# G47 item 4: música abafada com o inventário aberto (como na pausa).
	GameSettings.set_music_muffled(true)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_selected = -1
	_refresh()


func close() -> void:
	visible = false
	if inventory != null:
		inventory.changed.disconnect(_refresh)
		inventory = null
	get_tree().paused = false
	GameSettings.set_music_muffled(false)
	closed.emit()


## Abre/fecha a partir do JOGADOR (o mapa da aba precisa segui-lo — G46).
func toggle(player: Player3D) -> void:
	if visible:
		close()
	else:
		open(player.inventory, player)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("open_inventory") or event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
		return
	# G59: C alterna mapa do reino ↔ Zephyros (e volta ao último reino).
	if _current_page == 1 and event.is_action_pressed("map_toggle_scope"):
		_toggle_map_scope()
		get_viewport().set_input_as_handled()
		return
	var delta := 0
	if event.is_action_pressed("move_right"):
		delta = 1
	elif event.is_action_pressed("move_left"):
		delta = -1
	elif event.is_action_pressed("move_down"):
		delta = GRID_COLUMNS
	elif event.is_action_pressed("move_up"):
		delta = -GRID_COLUMNS
	if delta != 0:
		_move_selection(delta)
		get_viewport().set_input_as_handled()


# ---------------------------------------------------------------- conteúdo
func _on_slot_input(event: InputEvent, index: int) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		_selected = index
		_refresh()


func _move_selection(delta: int) -> void:
	if _items.is_empty():
		return
	_selected = clampi((_selected if _selected >= 0 else 0) + delta, 0, _items.size() - 1)
	_refresh()


func _refresh() -> void:
	_items = inventory.get_items() if inventory != null else []
	for slot: PanelContainer in _slots:
		var index: int = slot.get_meta("index")
		var style := slot.get_theme_stylebox("panel") as StyleBoxFlat
		var texture := slot.find_children("*", "Icon", true, false)
		var tex_rect := texture[0] as TextureRect if not texture.is_empty() else null
		var swatches := slot.find_children("*", "Swatch", true, false)
		var swatch := swatches[0] as ColorRect if not swatches.is_empty() else null
		var counts := slot.find_children("*", "Count", true, false)
		var count := counts[0] as Label if not counts.is_empty() else null
		var selected: bool = index == _selected and index < _items.size()
		style.bg_color = Color(1.0, 0.580, 0.122, 0.10) if selected else SLOT_BG
		style.border_color = ORANGE if selected else BORDER_SLOT
		if index < _items.size():
			var item: Dictionary = _items[index]
			var icon: Dictionary = ITEM_ICONS.get(item["id"], {})
			var tex_path: String = icon.get("texture", "")
			if tex_path.is_empty() or not ResourceLoader.exists(tex_path):
				if tex_rect != null:
					tex_rect.visible = false
				if swatch != null:
					swatch.visible = true
					swatch.color = item.get("color", Color(0.6, 0.6, 0.6))
			else:
				if swatch != null:
					swatch.visible = false
				if tex_rect != null:
					tex_rect.visible = true
					tex_rect.texture = load(tex_path)
			if count != null:
				var n: int = item["count"]
				count.text = str(n) if n > 1 else ""
		else:
			if tex_rect != null:
				tex_rect.visible = false
			if swatch != null:
				swatch.visible = false
			if count != null:
				count.text = ""
	_set_detail()


func _set_detail_empty() -> void:
	_detail_icon_texture.visible = false
	_detail_icon_swatch.visible = false
	_detail_name.text = "Nenhum item"
	_detail_type.text = "—"
	_detail_description.text = "Os reinos guardam segredos — explore."
	_detail_quantity.text = "Quantidade: 0"


func _set_detail() -> void:
	if _selected < 0 or _selected >= _items.size():
		_set_detail_empty()
		return
	var item: Dictionary = _items[_selected]
	var icon: Dictionary = ITEM_ICONS.get(item["id"], {})
	var tex_path: String = icon.get("texture", "")
	if not tex_path.is_empty() and ResourceLoader.exists(tex_path):
		_detail_icon_texture.visible = true
		_detail_icon_texture.texture = load(tex_path)
		_detail_icon_swatch.visible = false
	else:
		_detail_icon_texture.visible = false
		_detail_icon_swatch.visible = true
		_detail_icon_swatch.color = item.get("color", Color(0.6, 0.6, 0.6))
	_detail_name.text = item["name"]
	_detail_type.text = icon.get("type", "Item")
	_detail_description.text = item["description"] if not str(item["description"]).is_empty() \
			else "Sem descrição registrada."
	_detail_quantity.text = "Quantidade: %d" % int(item["count"])


## G53: define o objetivo atual exibido na aba Missões.
func set_objective(text: String) -> void:
	var desc := _missions_page.find_children("*", "MissionDesc", true, false)
	if not desc.is_empty():
		(desc[0] as Label).text = text
