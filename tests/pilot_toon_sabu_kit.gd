extends Node

## Prova visual do kit de Sabu (Fase 4): cajado-bengala + cinta com frasco,
## toon + outline (G39), manequim na escala de Sabu (~1,75 m — N33).
## Execução COM janela:
##   godot --path . --resolution 960x540 res://tests/pilot_toon_sabu_kit.tscn

const STAFF_OBJ := "res://assets/environment/props/sabu_staff.obj"
const SASH_OBJ := "res://assets/environment/props/sabu_sash.obj"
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

	var toon := ShaderMaterial.new()
	toon.shader = load("res://assets/shaders/toon.gdshader")
	toon.set_shader_parameter("shade_color", Color(0.62, 0.60, 0.58))
	var outline := ShaderMaterial.new()
	outline.shader = load("res://assets/shaders/outline.gdshader")
	outline.set_shader_parameter("outline_width", 0.006)
	toon.next_pass = outline

	for pair: Array in [["Staff", STAFF_OBJ, Vector3(-0.6, 0.0, 0.0)],
			["Sash", SASH_OBJ, Vector3(0.55, 0.0, 0.0)]]:
		var res: Resource = load(pair[1])
		if not (res is Mesh):
			printerr("PILOTO: %s ausente." % pair[0])
			get_tree().quit(1)
			return
		var mesh_inst := MeshInstance3D.new()
		mesh_inst.name = pair[0]
		mesh_inst.mesh = res
		mesh_inst.position = pair[2]
		mesh_inst.material_override = toon
		add_child(mesh_inst)

	# Manequim na escala de Sabu (~1,75 m — N33).
	var ref := MeshInstance3D.new()
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.78, 0.75, 0.70)
	var rbody := CapsuleMesh.new()
	rbody.radius = 0.22
	rbody.height = 1.40
	ref.mesh = rbody
	ref.material_override = rmat
	ref.position = Vector3(1.6, 0.0, 0.0)
	add_child(ref)

	var cam := Camera3D.new()
	cam.position = Vector3(0.4, 1.9, 2.6)
	cam.fov = 40.0
	add_child(cam)
	cam.look_at(Vector3(0.0, 0.6, 0.0))

	await tree.create_timer(0.6).timeout
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var img := get_viewport().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "04_sabu_kit_toon.png"))
	print("PILOTO KIT SABU: screenshot salvo (build/captures/pilot/04_sabu_kit_toon.png)")
	get_tree().quit(0)
