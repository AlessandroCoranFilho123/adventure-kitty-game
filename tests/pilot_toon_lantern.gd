extends Node

## Prova do guia de estilo (Fase 2 — piloto lanterna de pedra): carrega o
## .glb do piloto, aplica o shader toon (G39) com outline, posiciona câmera
## e sol de Kirigakure, salva screenshots em build/captures/pilot/.
## Execução COM janela:
##   godot --path . --resolution 960x540 res://tests/pilot_toon_lantern.tscn

const LANTERN_GLB := "res://assets/environment/props/stone_lantern.obj"
const OUT_DIR := "res://build/captures/pilot/"


func _ready() -> void:
	_run()


func _run() -> void:
	var tree := get_tree()
	await tree.process_frame
	# Ambiente Kirigakure (mesma luz do jogo — contexto real).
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

	# Chão de referência.
	var ground := MeshInstance3D.new()
	var gmesh := BoxMesh.new()
	gmesh.size = Vector3(8, 0.2, 8)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.80, 0.87, 0.72)
	gmesh.material = gmat
	ground.mesh = gmesh
	ground.position = Vector3(0, -0.1, 0)
	add_child(ground)

	# Lanterna (piloto) + material toon com outline.
	# glb importa como PackedScene; OBJ (fallback do 5.3) como Mesh.
	var lantern: Node3D
	var res: Resource = load(LANTERN_GLB)
	if res is PackedScene:
		lantern = (res as PackedScene).instantiate()
	elif res is Mesh:
		lantern = MeshInstance3D.new()
		(lantern as MeshInstance3D).mesh = res
	else:
		printerr("PILOTO: asset ausente — rode o script Blender primeiro.")
		get_tree().quit(1)
		return
	add_child(lantern)
	var toon := ShaderMaterial.new()
	toon.shader = load("res://assets/shaders/toon.gdshader")
	toon.set_shader_parameter("shade_color", Color(0.62, 0.60, 0.58))
	var outline := ShaderMaterial.new()
	outline.shader = load("res://assets/shaders/outline.gdshader")
	outline.set_shader_parameter("outline_width", 0.01)
	toon.set_shader_parameter("shade_color", Color(0.62, 0.60, 0.58))
	toon.next_pass = outline
	for mesh_node in lantern.find_children("*", "MeshInstance3D", true):
		(mesh_node as MeshInstance3D).material_override = toon

	# Manequim de escala 1,80 m (cinza neutro).
	var ref := MeshInstance3D.new()
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.78, 0.75, 0.70)
	var rbody := CapsuleMesh.new()
	rbody.radius = 0.22
	rbody.height = 1.45
	ref.mesh = rbody
	ref.material_override = rmat
	ref.position = Vector3(1.1, 0.72, -0.6)
	add_child(ref)

	var cam := Camera3D.new()
	cam.position = Vector3(2.2, 1.4, 2.6)
	cam.fov = 45.0
	add_child(cam)
	cam.look_at(Vector3(0, 0.7, 0))

	await tree.create_timer(0.6).timeout
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var img := get_viewport().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "01_piloto_toon.png"))
	print("PILOTO GODOT: screenshot salvo (build/captures/pilot/01_piloto_toon.png)")
	get_tree().quit(0)
