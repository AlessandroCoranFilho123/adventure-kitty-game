extends Node3D

## Tela inicial do Adventure Kitty: fundo 3D com o universo do jogo
## (torii, lanternas e Neko ao entardecer) sobreposto pela interface do
## menu. Botões todos funcionais; navegação por mouse e teclado.

const SAVE_SLOTS_SCENE := "res://scenes/ui3d/save_slots.tscn"
const SETTINGS_SCENE := "res://scenes/ui3d/settings_menu.tscn"
const CUTSCENE_SCENE := "res://scenes/cinematics3d/opening_cutscene_3d.tscn"
const ARENA_SCENE := "res://scenes/prototype3d/arena_3d.tscn"

var _ui: CanvasLayer


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = false
	_build_backdrop()
	_build_ui()


func _build_backdrop() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.09, 0.07, 0.12)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.4, 0.32, 0.34)
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.7, 0.5, 0)
	sun.light_color = Color(1.0, 0.62, 0.4)
	sun.light_energy = 0.9
	add_child(sun)
	# Palco: solo, torii, lanternas e Neko de costas olhando o horizonte.
	var ground := MeshInstance3D.new()
	var ground_mesh := BoxMesh.new()
	ground_mesh.size = Vector3(24, 1, 24)
	ground.mesh = ground_mesh
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.16, 0.13, 0.12)
	ground.material_override = ground_mat
	ground.position = Vector3(0, -0.5, 0)
	add_child(ground)
	var torii := Node3D.new()
	torii.position = Vector3(0, 0, -5)
	add_child(torii)
	for side in [-1.0, 1.0]:
		var pillar := MeshInstance3D.new()
		var pillar_mesh := CylinderMesh.new()
		pillar_mesh.top_radius = 0.16
		pillar_mesh.bottom_radius = 0.2
		pillar_mesh.height = 3.2
		pillar.mesh = pillar_mesh
		pillar.position = Vector3(side * 1.3, 1.6, 0)
		pillar.material_override = _mat(Color(0.55, 0.12, 0.1))
		torii.add_child(pillar)
	var kasagi := MeshInstance3D.new()
	var kasagi_mesh := BoxMesh.new()
	kasagi_mesh.size = Vector3(3.6, 0.28, 0.36)
	kasagi.mesh = kasagi_mesh
	kasagi.position = Vector3(0, 3.3, 0)
	kasagi.material_override = _mat(Color(0.55, 0.12, 0.1))
	torii.add_child(kasagi)
	for x in [-2.6, 2.6]:
		var lantern := MeshInstance3D.new()
		var lantern_mesh := BoxMesh.new()
		lantern_mesh.size = Vector3(0.24, 0.36, 0.24)
		lantern.mesh = lantern_mesh
		lantern.position = Vector3(x, 1.1, -1.2)
		lantern.material_override = _mat(Color(1.0, 0.78, 0.4), true)
		add_child(lantern)
		var glow := OmniLight3D.new()
		glow.light_color = Color(1.0, 0.7, 0.35)
		glow.light_energy = 0.8
		glow.omni_range = 3.5
		glow.position = lantern.position + Vector3(0, 0.1, 0.6)
		add_child(glow)
	# Neko de costas, parado diante do torii.
	var neko := Node3D.new()
	neko.position = Vector3(0, 0, 1.6)
	add_child(neko)
	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.28
	body_mesh.height = 0.9
	body.mesh = body_mesh
	body.position = Vector3(0, 0.62, 0)
	body.material_override = _mat(Color(0.85, 0.52, 0.16))
	neko.add_child(body)
	for side in [-1.0, 1.0]:
		var ear := MeshInstance3D.new()
		var ear_mesh := CylinderMesh.new()
		ear_mesh.top_radius = 0.0
		ear_mesh.bottom_radius = 0.07
		ear_mesh.height = 0.18
		ear.mesh = ear_mesh
		ear.position = Vector3(side * 0.12, 1.18, 0.02)
		ear.rotation.z = -side * 0.28
		ear.material_override = _mat(Color(0.85, 0.52, 0.16))
		neko.add_child(ear)
	var bob := neko.create_tween().set_loops()
	bob.tween_property(body, "position:y", 0.66, 1.6).set_trans(Tween.TRANS_SINE)
	bob.tween_property(body, "position:y", 0.62, 1.6).set_trans(Tween.TRANS_SINE)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 1.5, 4.6)
	camera.fov = 55.0
	add_child(camera)
	camera.look_at(Vector3(0, 1.0, -4))


func _mat(color: Color, unshaded: bool = false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	if unshaded:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return mat


func _build_ui() -> void:
	_ui = CanvasLayer.new()
	add_child(_ui)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = UiTheme.get_theme()
	_ui.add_child(root)

	var title := UiTheme.make_title("ADVENTURE KITTY", 46)
	title.set_anchors_preset(Control.PRESET_CENTER_TOP)
	title.anchor_left = 0.5
	title.anchor_right = 0.5
	title.offset_left = -300
	title.offset_right = 300
	title.offset_top = 42
	title.offset_bottom = 100
	root.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "uma aventura em Zephyros"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	subtitle.add_theme_font_size_override("font_size", 14)
	subtitle.set_anchors_preset(Control.PRESET_CENTER_TOP)
	subtitle.anchor_left = 0.5
	subtitle.anchor_right = 0.5
	subtitle.offset_left = -150
	subtitle.offset_right = 150
	subtitle.offset_top = 100
	subtitle.offset_bottom = 122
	root.add_child(subtitle)

	var buttons := VBoxContainer.new()
	buttons.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	buttons.anchor_left = 0.5
	buttons.anchor_right = 0.5
	buttons.anchor_top = 1.0
	buttons.anchor_bottom = 1.0
	buttons.offset_left = -110
	buttons.offset_right = 110
	buttons.offset_top = -236
	buttons.offset_bottom = -56
	buttons.add_theme_constant_override("separation", 10)
	root.add_child(buttons)

	_add_button(buttons, "Novo Jogo", _on_new_game)
	var continue_button := _add_button(buttons, "Continuar", _on_continue)
	continue_button.disabled = not SaveManager.has_any_save()
	_add_button(buttons, "Selecionar Jogo", _on_select_game)
	_add_button(buttons, "Configurações", _on_settings)
	_add_button(buttons, "Sair", _on_quit)

	var version := Label.new()
	version.text = "protótipo técnico · Godot 4.7.2"
	version.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	version.add_theme_font_size_override("font_size", 10)
	version.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	version.anchor_top = 1.0
	version.anchor_bottom = 1.0
	version.offset_left = 10
	version.offset_top = -24
	version.offset_right = 260
	version.offset_bottom = -8
	root.add_child(version)

	buttons.get_child(0).grab_focus()


func _add_button(parent: Container, text: String, handler: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.pressed.connect(handler)
	parent.add_child(button)
	return button


func _on_new_game() -> void:
	_open_slots(SaveSlotsUi.Mode.NEW)


func _on_continue() -> void:
	var slot := SaveManager.most_recent_slot()
	if slot == -1:
		return
	_load_slot(slot)


func _on_select_game() -> void:
	_open_slots(SaveSlotsUi.Mode.MANAGE)


func _on_settings() -> void:
	get_tree().change_scene_to_file(SETTINGS_SCENE)


func _on_quit() -> void:
	get_tree().quit()


func _open_slots(mode: int) -> void:
	var slots_ui: SaveSlotsUi = (load(SAVE_SLOTS_SCENE) as PackedScene).instantiate()
	slots_ui.mode = mode
	_ui.add_child(slots_ui)
	slots_ui.canceled.connect(_refresh_continue)
	slots_ui.slot_chosen.connect(_on_slot_chosen.bind(mode))


func _refresh_continue() -> void:
	get_tree().reload_current_scene()


func _on_slot_chosen(slot: int, mode: int) -> void:
	SaveManager.current_slot = slot
	match mode:
		SaveSlotsUi.Mode.NEW:
			SaveManager.start_session(0.0)
			SaveManager.pending_load = {}
			get_tree().change_scene_to_file(CUTSCENE_SCENE)
		SaveSlotsUi.Mode.LOAD, SaveSlotsUi.Mode.MANAGE:
			_load_slot(slot)


func _load_slot(slot: int) -> void:
	var data := SaveManager.load_slot(slot)
	if data.is_empty():
		return
	SaveManager.current_slot = slot
	var meta: Dictionary = data.get("meta", {})
	SaveManager.start_session(float(meta.get("playtime_seconds", 0.0)))
	SaveManager.pending_load = data
	get_tree().change_scene_to_file(ARENA_SCENE)
