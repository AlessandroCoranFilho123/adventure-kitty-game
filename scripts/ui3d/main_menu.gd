extends Node3D

## Tela inicial do Adventure Kitty: fundo 3D com o universo do jogo
## (torii, lanternas e Neko ao entardecer) sobreposto pela interface do
## menu. Botões todos funcionais; navegação por mouse e teclado.

const SAVE_SLOTS_SCENE := "res://scenes/ui3d/save_slots.tscn"
const SETTINGS_SCENE := "res://scenes/ui3d/settings_menu.tscn"
const CUTSCENE_SCENE := "res://scenes/cinematics3d/opening_cutscene_3d.tscn"
const ARENA_SCENE := "res://scenes/prototype3d/arena_3d.tscn"
const MENU_THEME := "res://assets/audio/music/main_menu_theme.mp3"

var _ui: CanvasLayer
## AK-100: guarda contra abertura dupla da tela de slots.
var _slots_open: bool = false
## AK-100: raiz da UI do menu, escondida enquanto os slots estao abertos.
var _ui_root: Control
## AK-204: guarda da tela de configurações (overlay).
var _settings_open: bool = false
var _continue_button: Button
var _settings_button: Button


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = false
	_build_backdrop()
	_build_ui()
	_setup_menu_theme()


## Tema do menu (asset do criador, 15/11/2026): toca em loop enquanto o
## menu está aberto. A troca de cena para o mundo (novo jogo/continuar)
## libera este nó e encerra o áudio — sem stop manual; ao sair do jogo idem.
func _setup_menu_theme() -> void:
	var stream: AudioStreamMP3 = load(MENU_THEME)
	if stream == null:
		push_warning("main_menu: tema do menu ausente (%s)" % MENU_THEME)
		return
	stream.loop = true
	var player := AudioStreamPlayer.new()
	player.name = "MenuTheme"
	player.stream = stream
	add_child(player)
	player.play()


func _build_backdrop() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.09, 0.11, 0.19)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.50, 0.44, 0.44)
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.62, 0.65, 0)
	sun.light_color = Color(1.0, 0.68, 0.45)
	sun.light_energy = 1.35
	add_child(sun)
	# Palco: composição em terços — torii e lanternas ao fundo à esquerda,
	# Neko em 3/4 à direita, caminho ligando os planos.
	var ground := MeshInstance3D.new()
	var ground_mesh := BoxMesh.new()
	ground_mesh.size = Vector3(26, 1, 26)
	ground.mesh = ground_mesh
	ground.material_override = _mat(Color(0.16, 0.13, 0.11))
	ground.position = Vector3(0, -0.5, 0)
	add_child(ground)
	var path_mesh_inst := MeshInstance3D.new()
	var path_mesh := BoxMesh.new()
	path_mesh.size = Vector3(1.8, 0.05, 14)
	path_mesh_inst.mesh = path_mesh
	path_mesh_inst.material_override = _mat(Color(0.43, 0.33, 0.23))
	path_mesh_inst.position = Vector3(1.2, 0.02, -2)
	add_child(path_mesh_inst)
	var torii := Node3D.new()
	torii.position = Vector3(-1.8, 0, -5.5)
	add_child(torii)
	for side in [-1.0, 1.0]:
		var pillar := MeshInstance3D.new()
		var pillar_mesh := CylinderMesh.new()
		pillar_mesh.top_radius = 0.14
		pillar_mesh.bottom_radius = 0.18
		pillar_mesh.height = 3.0
		pillar.mesh = pillar_mesh
		pillar.position = Vector3(side * 1.2, 1.5, 0)
		pillar.material_override = _mat(Color(0.5, 0.11, 0.09))
		torii.add_child(pillar)
	var kasagi := MeshInstance3D.new()
	var kasagi_mesh := BoxMesh.new()
	kasagi_mesh.size = Vector3(3.3, 0.26, 0.34)
	kasagi.mesh = kasagi_mesh
	kasagi.position = Vector3(0, 3.1, 0)
	kasagi.material_override = _mat(Color(0.5, 0.11, 0.09))
	torii.add_child(kasagi)
	var nuki := MeshInstance3D.new()
	var nuki_mesh := BoxMesh.new()
	nuki_mesh.size = Vector3(2.6, 0.18, 0.26)
	nuki.mesh = nuki_mesh
	nuki.position = Vector3(0, 2.4, 0)
	nuki.material_override = _mat(Color(0.5, 0.11, 0.09))
	torii.add_child(nuki)
	# Lanternas em postes (não flutuantes), ladeando o caminho.
	for x in [-0.6, 5.6]:
		var post := Node3D.new()
		post.position = Vector3(x, 0, -1.4)
		add_child(post)
		var pole := MeshInstance3D.new()
		var pole_mesh := CylinderMesh.new()
		pole_mesh.top_radius = 0.05
		pole_mesh.bottom_radius = 0.07
		pole_mesh.height = 1.5
		pole.mesh = pole_mesh
		pole.position = Vector3(0, 0.75, 0)
		pole.material_override = _mat(Color(0.2, 0.16, 0.14))
		post.add_child(pole)
		var lamp := MeshInstance3D.new()
		var lamp_mesh := BoxMesh.new()
		lamp_mesh.size = Vector3(0.22, 0.26, 0.22)
		lamp.mesh = lamp_mesh
		lamp.position = Vector3(0, 1.6, 0)
		lamp.material_override = _mat(Color(1.0, 0.78, 0.4), true)
		post.add_child(lamp)
		var glow := OmniLight3D.new()
		glow.light_color = Color(1.0, 0.7, 0.35)
		glow.light_energy = 0.9
		glow.omni_range = 3.2
		glow.position = lamp.position + Vector3(0, 0.05, 0.2)
		post.add_child(glow)
	# Neko em 3/4, parado no caminho olhando o torii.
	var neko := Node3D.new()
	neko.position = Vector3(2.55, 0, 1.05)
	neko.rotation.y = -2.2
	add_child(neko)
	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.24
	body_mesh.height = 0.82
	body.mesh = body_mesh
	body.position = Vector3(0, 0.58, 0)
	body.material_override = _mat(Color(0.85, 0.52, 0.16))
	neko.add_child(body)
	for side in [-1.0, 1.0]:
		var ear := MeshInstance3D.new()
		var ear_mesh := CylinderMesh.new()
		ear_mesh.top_radius = 0.0
		ear_mesh.bottom_radius = 0.06
		ear_mesh.height = 0.16
		ear.mesh = ear_mesh
		ear.position = Vector3(side * 0.1, 1.1, 0.02)
		ear.rotation.z = -side * 0.28
		ear.material_override = _mat(Color(0.85, 0.52, 0.16))
		neko.add_child(ear)
	var bob := neko.create_tween().set_loops()
	bob.tween_property(body, "position:y", 0.61, 1.6).set_trans(Tween.TRANS_SINE)
	bob.tween_property(body, "position:y", 0.58, 1.6).set_trans(Tween.TRANS_SINE)
	var camera := Camera3D.new()
	camera.position = Vector3(-0.6, 1.5, 4.1)
	camera.fov = 50.0
	add_child(camera)
	camera.look_at(Vector3(1.7, 0.85, -3.0))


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
	_ui_root = root

	# Título no topo-esquerda, alinhado à composição dos botões.
	var title := UiTheme.make_title("ADVENTURE KITTY", 40)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.set_anchors_preset(Control.PRESET_TOP_LEFT)
	title.offset_left = 56
	title.offset_right = 560
	title.offset_top = 40
	title.offset_bottom = 96
	root.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "uma aventura em Zephyros"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	subtitle.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	subtitle.add_theme_font_size_override("font_size", 14)
	subtitle.set_anchors_preset(Control.PRESET_TOP_LEFT)
	subtitle.offset_left = 58
	subtitle.offset_right = 400
	subtitle.offset_top = 96
	subtitle.offset_bottom = 118
	root.add_child(subtitle)

	# Coluna de botões à esquerda, abaixo do título — o cenário respira à direita.
	var buttons := VBoxContainer.new()
	buttons.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	buttons.anchor_top = 1.0
	buttons.anchor_bottom = 1.0
	buttons.offset_left = 56
	buttons.offset_right = 300
	buttons.offset_top = -262  # AK-102: 5 botoes (230 px) nao cabem em 208
	buttons.offset_bottom = -28
	buttons.add_theme_constant_override("separation", 10)
	root.add_child(buttons)

	_add_button(buttons, "Novo Jogo", _on_new_game)
	_continue_button = _add_button(buttons, "Continuar", _on_continue)
	_continue_button.disabled = not SaveManager.has_any_save()
	_add_button(buttons, "Selecionar Jogo", _on_select_game)
	_settings_button = _add_button(buttons, "Configurações", _on_settings)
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
	# AK-204: configurações abre como overlay (sem trocar de cena).
	if _slots_open or _settings_open:
		return
	_settings_open = true
	var settings: Control = (load(SETTINGS_SCENE) as PackedScene).instantiate()
	_ui.add_child(settings)
	_ui_root.visible = false
	settings.closed.connect(_on_settings_closed)


func _on_settings_closed() -> void:
	_settings_open = false
	_ui_root.visible = true
	if _settings_button != null:
		_settings_button.grab_focus()


func _on_quit() -> void:
	get_tree().quit()


func _open_slots(mode: int) -> void:
	# AK-100: a tela de slots ganha layer propria (acima do menu), o menu
	# e escondido/bloqueado por baixo e abertura dupla e guardada.
	if _slots_open:
		return
	_slots_open = true
	var slots_ui: SaveSlotsUi = (load(SAVE_SLOTS_SCENE) as PackedScene).instantiate()
	slots_ui.mode = mode
	slots_ui.layer = 10
	_ui.add_child(slots_ui)
	_ui_root.visible = false
	slots_ui.canceled.connect(_on_slots_canceled.bind(slots_ui))
	slots_ui.slot_chosen.connect(_on_slot_chosen.bind(mode))


## Correção do criador (15/11/2026): "Voltar"/Esc na tela de slots apenas
## emitiam `canceled` — ninguém fechava o overlay, que permanecia sobre o
## menu (com _ui_root oculto). Fechar é responsabilidade do menu, que é
## quem instanciou o overlay.
func _on_slots_canceled(slots_ui: SaveSlotsUi) -> void:
	if not _slots_open or slots_ui == null or not is_instance_valid(slots_ui):
		return
	_slots_open = false
	slots_ui.queue_free()
	_ui_root.visible = true
	_refresh_continue()
	if _continue_button != null:
		_continue_button.grab_focus()


func _refresh_continue() -> void:
	# AK-204/AK-145: atualiza o estado do botão no lugar — sem recarregar
	# a cena inteira (flash e perda de foco).
	_slots_open = false
	_ui_root.visible = true
	if _continue_button != null:
		_continue_button.disabled = not SaveManager.has_any_save()


func _on_slot_chosen(slot: int, mode: int) -> void:
	SaveManager.pending_start_audio = true
	SaveManager.current_slot = slot
	match mode:
		SaveSlotsUi.Mode.NEW:
			SaveManager.start_session(0.0)
			SaveManager.pending_load = {}
			get_tree().change_scene_to_file(CUTSCENE_SCENE)
		SaveSlotsUi.Mode.LOAD, SaveSlotsUi.Mode.MANAGE:
			_load_slot(slot)


func _load_slot(slot: int) -> void:
	SaveManager.pending_start_audio = true
	var data := SaveManager.load_slot(slot)
	if data.is_empty():
		return
	SaveManager.current_slot = slot
	var meta: Dictionary = data.get("meta", {})
	SaveManager.start_session(float(meta.get("playtime_seconds", 0.0)))
	SaveManager.pending_load = data
	get_tree().change_scene_to_file(ARENA_SCENE)
