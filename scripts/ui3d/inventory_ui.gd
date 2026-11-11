class_name InventoryUi
extends CanvasLayer

## Interface de inventário (tecla I). Pausa o jogo enquanto aberta.
## Grade de slots com estado vazio legível; seleção por teclado e mouse;
## painel de descrição do item selecionado. Sem botões de uso/equipamento:
## o gameplay ainda não concede essas ações.

signal closed

const GRID_COLUMNS: int = 4
const GRID_ROWS: int = 3

var inventory: Inventory

var _root: Control
var _grid: GridContainer
var _description: Label
var _selected: int = -1
var _items: Array[Dictionary] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.theme = UiTheme.get_theme()
	add_child(_root)
	UiTheme.make_dim(_root)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	# AK-103: painel <= 340 px de altura para caber no viewport.
	panel.offset_left = -260
	panel.offset_right = 260
	panel.offset_top = -165
	panel.offset_bottom = 165
	_root.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)
	vbox.add_child(UiTheme.make_title("Inventário", 24, true))

	_grid = GridContainer.new()
	_grid.columns = GRID_COLUMNS
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 8)
	_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.add_child(_grid)

	for i in GRID_COLUMNS * GRID_ROWS:
		var slot := PanelContainer.new()
		# AK-105: casa menor (Hotbar derivado) — grade mais compacta.
		slot.custom_minimum_size = Vector2(48, 48)
		# Spec §3.1/§4.3: a moldura é ui_hotbar_primary, uma instância por
		# slot, escala uniforme 0,5 (96→48) com filtro nearest; o ícone do
		# item permanece elemento independente da moldura.
		slot.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		var frame := TextureRect.new()
		frame.texture = load(UiTheme.TEX_HOTBAR_PRIMARY)
		frame.set_anchors_preset(Control.PRESET_FULL_RECT)
		frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame.stretch_mode = TextureRect.STRETCH_SCALE
		frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(frame)
		var center := CenterContainer.new()
		slot.add_child(center)
		var swatch := ColorRect.new()
		swatch.custom_minimum_size = Vector2(24, 24)
		swatch.color = Color(0.12, 0.12, 0.15)
		swatch.visible = false
		center.add_child(swatch)
		var count := Label.new()
		count.add_theme_font_size_override("font_size", 11)
		count.add_theme_color_override("font_color", UiTheme.WOOD_TEXT)
		center.add_child(count)
		# AK-041: um overlay de selecao POR slot (o unico overlay
		# compartilhado fazia a selecao nunca aparecer).
		var overlay := TextureRect.new()
		overlay.texture = load(UiTheme.TEX_SELECTED)
		overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		overlay.stretch_mode = TextureRect.STRETCH_SCALE
		overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.visible = false
		slot.add_child(overlay)
		slot.set_meta("swatch", swatch)
		slot.set_meta("count", count)
		slot.set_meta("selected", overlay)
		slot.mouse_filter = Control.MOUSE_FILTER_STOP
		slot.gui_input.connect(_on_slot_input.bind(i))
		_grid.add_child(slot)

	var description_panel := PanelContainer.new()
	description_panel.custom_minimum_size = Vector2(0, 64)
	description_panel.add_theme_stylebox_override("panel",
			UiTheme._wood_texture(UiTheme.TEX_MENU_BUTTON2, 30.0, 20.0, 30.0, 26.0))
	vbox.add_child(description_panel)
	var desc_box := VBoxContainer.new()
	description_panel.add_child(desc_box)
	_description = Label.new()
	_description.text = "Nenhum item."
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_description.add_theme_font_size_override("font_size", 12)
	_description.add_theme_color_override("font_color", UiTheme.WOOD_TEXT)
	desc_box.add_child(_description)

	var hint := Label.new()
	hint.text = "R / ESC: fechar · setas ou clique: selecionar"
	hint.add_theme_color_override("font_color", UiTheme.WOOD_TEXT_DIM)
	hint.add_theme_font_size_override("font_size", 11)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(hint)


func open(player_inventory: Inventory) -> void:
	inventory = player_inventory
	inventory.changed.connect(_refresh)
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_selected = -1
	_refresh()


func close() -> void:
	visible = false
	if inventory != null:
		inventory.changed.disconnect(_refresh)
		inventory = null
	get_tree().paused = false
	closed.emit()


func toggle(player_inventory: Inventory) -> void:
	if visible:
		close()
	else:
		open(player_inventory)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("open_inventory") or event.is_action_pressed("ui_cancel"):
		close()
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


func _on_slot_input(event: InputEvent, index: int) -> void:
	if event is InputEventMouseButton and event.is_pressed() and index < _items.size():
		_selected = index
		_refresh()


func _move_selection(delta: int) -> void:
	if _items.is_empty():
		return
	_selected = clampi((_selected if _selected >= 0 else 0) + delta, 0, _items.size() - 1)
	_refresh()


func _refresh() -> void:
	_items = inventory.get_items() if inventory != null else []
	var slots := _grid.get_children()
	for i in slots.size():
		var slot := slots[i] as PanelContainer
		var swatch: ColorRect = slot.get_meta("swatch")
		var count: Label = slot.get_meta("count")
		if i < _items.size():
			var item: Dictionary = _items[i]
			swatch.visible = true
			swatch.color = item["color"]
			var n: int = item["count"]
			count.text = str(n) if n > 1 else ""
		else:
			swatch.visible = false
			count.text = ""
		var overlay: TextureRect = slot.get_meta("selected")
		if overlay != null:
			overlay.visible = i == _selected
	if _selected >= 0 and _selected < _items.size():
		var item: Dictionary = _items[_selected]
		_description.text = "%s ×%d\n%s" % [item["name"], item["count"], item["description"]]
	elif _items.is_empty():
		_description.text = "Nenhum item. Os reinos guardam segredos — explore."
	else:
		_description.text = "—"
