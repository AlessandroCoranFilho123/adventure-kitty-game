class_name RestMenu
extends CanvasLayer

## Menu do banco de descanso (G36 — criador, 16/11/2026): ao sentar no
## banco ("ídolo do escultor" — banco de madeira), exibe as opções
## Descansar / Árvore de habilidades / Sair. Pausa o jogo enquanto aberto.
## Descansar segue G25 (vida/cargas restauradas, auto-save); a integração
## do fast travel ao menu ainda é pendência (PD-32).

signal rested
signal skill_tree_requested
signal travel_requested(point: Dictionary)
signal closed

const PARCHMENT := "res://assets/sprites/ui_dialog_background.png"
const INK := Color(0.24, 0.12, 0.06, 1)

## Pontos de descanso do mundo (G36 — criador 16/11/2026): região à
## esquerda, pontos à direita (ref. Sekiro — ídolos do escultor). Novos
## bancos entram aqui; só pontos DESBLOQUEADOS aparecem na lista, e o
## ponto atual fica bloqueado (não se viaja para onde já se está).
const REST_POINTS: Array = [
	{"region": "Kirigakure", "id": "kirigakure_forest", "name": "Floresta de Kirigakure",
		"position": Vector3(57.0, 0.02, -33.0)},
]

## IDs desbloqueados (persistidos no save — world.rest_points) e o ponto
## onde o jogador está agora. Definidos pela arena antes de open().
var unlocked_points: Array = []
var current_point_id: String = ""

var _root: PanelContainer
var _tree_view: SkillTreeView
var _travel_root: PanelContainer
var _regions_box: VBoxContainer
var _points_box: VBoxContainer
var _selected_region: String = ""


func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()


func open() -> void:
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if _tree_view != null:
		_tree_view.visible = false
	if _travel_root != null:
		_travel_root.visible = false
	_root.visible = true


func set_travel_state(unlocked: Array, current: String) -> void:
	unlocked_points = unlocked
	current_point_id = current


func _build_ui() -> void:
	visible = false
	var dim := ColorRect.new()
	dim.name = "Dim"
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.45)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	_root = PanelContainer.new()
	_root.name = "Options"
	var style := StyleBoxTexture.new()
	style.texture = load(PARCHMENT)
	style.content_margin_left = 40.0
	style.content_margin_top = 26.0
	style.content_margin_right = 40.0
	style.content_margin_bottom = 22.0
	_root.add_theme_stylebox_override("panel", style)
	_root.anchor_left = 0.5
	_root.anchor_right = 0.5
	_root.anchor_top = 0.5
	_root.anchor_bottom = 0.5
	_root.offset_left = -170.0
	_root.offset_right = 170.0
	_root.offset_top = -140.0
	_root.offset_bottom = 140.0
	add_child(_root)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	_root.add_child(box)

	var title := UiTheme.make_title("Ponto de Descanso", 22)
	title.add_theme_color_override("font_color", INK)
	box.add_child(title)

	box.add_child(_make_option("Descansar", func() -> void:
		_close_menu()
		rested.emit()))
	box.add_child(_make_option("Árvore de habilidades", func() -> void:
		_root.visible = false
		_open_skill_tree()))
	box.add_child(_make_option("Viajar", func() -> void:
		_root.visible = false
		_open_travel_panel()))

	box.add_child(_make_option("Sair", func() -> void:
		_close_menu()
		closed.emit()))

	var hint := Label.new()
	hint.text = "ESC levanta do banco"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", Color(0.33, 0.2, 0.125, 1))
	box.add_child(hint)


## Painel de viagem rápida (ref. Sekiro — ídolos do escultor): regiões à
## esquerda, pontos desbloqueados da região à direita; o ponto atual fica
## bloqueado. Viajar levanta Neko direto no ponto de destino.
func _open_travel_panel() -> void:
	if _travel_root == null:
		_build_travel_panel()
	_selected_region = ""
	_refresh_travel_lists()
	_travel_root.visible = true


func _build_travel_panel() -> void:
	_travel_root = PanelContainer.new()
	_travel_root.name = "TravelPanel"
	var style := StyleBoxTexture.new()
	style.texture = load(PARCHMENT)
	style.content_margin_left = 26.0
	style.content_margin_top = 18.0
	style.content_margin_right = 26.0
	style.content_margin_bottom = 16.0
	_travel_root.add_theme_stylebox_override("panel", style)
	_travel_root.anchor_left = 0.5
	_travel_root.anchor_right = 0.5
	_travel_root.anchor_top = 0.5
	_travel_root.anchor_bottom = 0.5
	_travel_root.offset_left = -280.0
	_travel_root.offset_right = 280.0
	_travel_root.offset_top = -170.0
	_travel_root.offset_bottom = 170.0
	add_child(_travel_root)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	_travel_root.add_child(box)

	var title := UiTheme.make_title("Viajar", 24)
	title.add_theme_color_override("font_color", INK)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	box.add_child(title)

	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 12)
	box.add_child(columns)

	_regions_box = VBoxContainer.new()
	_regions_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_regions_box.add_theme_constant_override("separation", 6)
	columns.add_child(_regions_box)

	_points_box = VBoxContainer.new()
	_points_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_points_box.add_theme_constant_override("separation", 6)
	columns.add_child(_points_box)

	var hint := Label.new()
	hint.text = "ESC volta ao banco"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.add_theme_color_override("font_color", Color(0.33, 0.2, 0.125, 1))
	box.add_child(hint)


## Regiões = união das regiões dos pontos DESBLOQUEADOS (pontos bloqueados
## não aparecem na lista — G36).
func _refresh_travel_lists() -> void:
	for child in _regions_box.get_children():
		child.queue_free()
	for child in _points_box.get_children():
		child.queue_free()

	var regions: Array = []
	for point: Dictionary in REST_POINTS:
		if point["id"] in unlocked_points and not (point["region"] in regions):
			regions.append(point["region"])
	if _selected_region == "" or not (_selected_region in regions):
		_selected_region = regions[0] if not regions.is_empty() else ""

	for region: String in regions:
		var region_button := _make_option(region, func() -> void:
			_selected_region = region
			_refresh_travel_lists())
		region_button.add_theme_color_override("font_color",
				Color(0.91, 0.53, 0.18) if region == _selected_region else INK)
		_regions_box.add_child(region_button)

	for point: Dictionary in REST_POINTS:
		if point["region"] != _selected_region:
			continue
		var is_current: bool = point["id"] == current_point_id
		var point_button := _make_option(
				point["name"] + (" (atual)" if is_current else ""),
				func() -> void:
					_close_menu()
					travel_requested.emit(point))
		point_button.disabled = is_current
		_points_box.add_child(point_button)


func _close_travel_panel() -> void:
	_travel_root.visible = false
	_root.visible = true


func _make_option(text: String, handler: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.pressed.connect(handler)
	return button


func _open_skill_tree() -> void:
	if _tree_view == null:
		_tree_view = SkillTreeView.new()
		_tree_view.name = "SkillTreeView"
		add_child(_tree_view)
		_tree_view.closed.connect(func() -> void:
			_tree_view.visible = false
			_root.visible = true)
	_tree_view.open()


func _close_menu() -> void:
	visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		if _travel_root != null and _travel_root.visible:
			# ESC no painel de viagem volta ao banco (ref. Sekiro).
			_close_travel_panel()
		else:
			_close_menu()
			closed.emit()
		get_viewport().set_input_as_handled()


## Encerra o menu SEM o sinal `closed` — usado pela viagem rápida, em que
## a arena levanta Neko direto no ponto de destino.
func close_for_travel() -> void:
	visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
