extends Node

## FASE 5 — as 3 variações de Neko lado a lado (toon + outline, G39) para
## o criador ESCOLHER a proporção. Manequins 1,80 m entre elas.
## Execução COM janela:
##   godot --path . --resolution 1280x720 res://tests/pilot_neko_variants.tscn

const VARIANTS := [
	"res://assets/environment/props/neko_a_windwaker.obj",
	"res://assets/environment/props/neko_b_esbelto.obj",
	"res://assets/environment/props/neko_c_robusto.obj",
]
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
	outline.set_shader_parameter("outline_width", 0.008)
	toon.next_pass = outline

	# 3 variantes lado a lado (frente −Z), manequins 1,80 m entre elas.
	var xs := [-2.6, 0.0, 2.6]
	for i in VARIANTS.size():
		var res: Resource = load(VARIANTS[i])
		if not (res is Mesh):
			printerr("PILOTO: variante %d ausente." % i)
			get_tree().quit(1)
			return
		var inst := MeshInstance3D.new()
		inst.mesh = res
		inst.position = Vector3(xs[i], 0.0, 0.0)
		inst.material_override = toon
		add_child(inst)
		var ref := MeshInstance3D.new()
		var rmat := StandardMaterial3D.new()
		rmat.albedo_color = Color(0.78, 0.75, 0.70)
		var rbody := CapsuleMesh.new()
		rbody.radius = 0.22
		rbody.height = 1.40
		ref.mesh = rbody
		ref.material_override = rmat
		ref.position = Vector3(xs[i] + 1.3, 0.72, 0.0)
		add_child(ref)

	var cam := Camera3D.new()
	cam.position = Vector3(0.0, 1.5, 6.2)
	cam.fov = 45.0
	add_child(cam)
	cam.look_at(Vector3(0.0, 0.85, 0.0))

	await tree.create_timer(0.6).timeout
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var img := get_viewport().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "06_neko_variantes.png"))
	print("FASE 5: screenshot das 3 variações salvo (06_neko_variantes.png)")
	get_tree().quit(0)
