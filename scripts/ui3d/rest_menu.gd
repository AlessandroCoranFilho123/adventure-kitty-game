class_name RestMenu
extends CanvasLayer

## Menu do banco de descanso (G36 — criador, 16/11/2026): ao sentar no
## banco ("ídolo do escultor" — banco de madeira), exibe as opções
## Descansar / Árvore de habilidades / Sair. Pausa o jogo enquanto aberto.
## Descansar segue G25 (vida/cargas restauradas, auto-save); a integração
## do fast travel ao menu ainda é pendência (PD-32).

signal rested
signal skill_tree_requested
signal closed

const PARCHMENT := "res://assets/sprites/ui_dialog_background.png"
const INK := Color(0.24, 0.12, 0.06, 1)

var _root: PanelContainer
var _tree_view: SkillTreeView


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
	_root.visible = true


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
	box.add_child(_make_option("Sair", func() -> void:
		_close_menu()
		closed.emit()))

	var hint := Label.new()
	hint.text = "ESC levanta do banco"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", Color(0.33, 0.2, 0.125, 1))
	box.add_child(hint)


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
		_close_menu()
		closed.emit()
		get_viewport().set_input_as_handled()
