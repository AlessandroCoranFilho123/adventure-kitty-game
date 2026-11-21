extends Node

## Captura da vila de Kirigakure com as 10 casas novas (Fase 4).
## Execução COM janela:
##   godot --path . --resolution 1280x720 res://tests/capture_village.tscn

const WORLD := "res://scenes/world/kirigakure_environment.tscn"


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
	env.fog_enabled = true
	env.fog_density = 0.0045
	env.fog_light_color = Color(0.72, 0.78, 0.83)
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
	var world: Node3D = (load(WORLD) as PackedScene).instantiate()
	add_child(world)
	var cam := Camera3D.new()
	cam.position = Vector3(6, 11, 62)
	cam.fov = 55.0
	add_child(cam)
	cam.look_at(Vector3(10, 1, 10))
	await tree.create_timer(0.7).timeout
	DirAccess.make_dir_recursive_absolute(
			ProjectSettings.globalize_path("res://build/captures/pilot/"))
	var img := get_viewport().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(
			"res://build/captures/pilot/05_vila_casas.png"))
	print("VILA: screenshot salvo (build/captures/pilot/05_vila_casas.png)")
	get_tree().quit(0)
