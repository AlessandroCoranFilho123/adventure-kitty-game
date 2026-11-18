extends Node

## Prova visual da Espada Comum reconstruída (Fase 4): carrega o .obj,
## aplica o shader toon + outline (G39) e salva screenshot.
## Execução COM janela:
##   godot --path . --resolution 960x540 res://tests/pilot_toon_sword.tscn

const SWORD_OBJ := "res://assets/environment/props/common_sword.obj"
const OUT_DIR := "res://build/captures/pilot/"


func _ready() -> void:
	_run()


func _run() -> void:
	var tree := get_tree()
	await tree.process_frame
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var skymat := ProceduralSkyMaterial.new()
	skymat.sky_top_color = Color(0.30, 0.55, 0.80)
	skymat.sky_horizon_color = Color(0.74, 0.80, 0.84)
	sky.sky_material = skymat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.56, 0.54, 0.52)
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.95, -0.35, 0)
	sun.light_color = Color(1.0, 0.92, 0.78)
	sun.light_energy = 1.05
	sun.shadow_enabled = true
	add_child(sun)

	# Espada: a lâmina aponta −Z (montagem do WeaponPivot) — em pé de perfil.
	var res: Resource = load(SWORD_OBJ)
	var sword: MeshInstance3D = MeshInstance3D.new()
	if res is Mesh:
		sword.mesh = res
	else:
		printerr("PILOTO: espada ausente.")
		get_tree().quit(1)
		return
	sword.rotation = Vector3(1.5707963, 0.0, 0.0)  # lâmina −Z → +Y: perfil
	add_child(sword)

	var toon := ShaderMaterial.new()
	toon.shader = load("res://assets/shaders/toon.gdshader")
	toon.set_shader_parameter("shade_color", Color(0.62, 0.60, 0.58))
	var outline := ShaderMaterial.new()
	outline.shader = load("res://assets/shaders/outline.gdshader")
	outline.set_shader_parameter("outline_width", 0.006)
	toon.next_pass = outline
	sword.material_override = toon

	var cam := Camera3D.new()
	cam.position = Vector3(0.0, 0.55, 1.35)
	cam.fov = 40.0
	add_child(cam)
	cam.look_at(Vector3(0.0, 0.42, -0.35))

	await tree.create_timer(0.6).timeout
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var img := get_viewport().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "02_espada_toon.png"))
	print("PILOTO ESPADA: screenshot salvo (build/captures/pilot/02_espada_toon.png)")
	get_tree().quit(0)
