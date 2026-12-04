# scripts/world/vegetation_bake.gd
# Instancia em massa (MultiMesh) a vegetacao decorativa sem colisao.
# Deterministico: posicoes fixas (copiadas do tscn original), sem geracao aleatoria.

extends Node

## Entrada por tipo de mesh: nome, caminho do gltf e transforms locais.
var GROUPS := [
	{
		"name": "Bush_Common",
		"scene": load("res://assets/environment/nature/Bush_Common.gltf"),
		"transforms": [
			Transform3D(Basis(), Vector3(8.66, 0.0, 13.71)),
			Transform3D(Basis(), Vector3(-11.86, 0.0, 7.79)),
			Transform3D(Basis(), Vector3(16.33, 0.0, 5.75)),
			Transform3D(Basis(), Vector3(9.49, 0.0, 10.34)),
			Transform3D(Basis(), Vector3(-7.68, 0.0, -11.12))
		]
	},
	{
		"name": "Bush_Common_Flowers",
		"scene": load("res://assets/environment/nature/Bush_Common_Flowers.gltf"),
		"transforms": [
			Transform3D(Basis(), Vector3(-9.49, 0.0, 9.98)),
			Transform3D(Basis(), Vector3(2.63, 0.0, -22.41)),
			Transform3D(Basis(), Vector3(12.3, 0.0, -0.06)),
			Transform3D(Basis(), Vector3(-10.09, 0.0, -18.56)),
			Transform3D(Basis(), Vector3(2.39, 0.0, 20.76)),
			Transform3D(Basis(), Vector3(-10.79, 0.0, 17.69)),
			Transform3D(Basis(), Vector3(-4.28, 0.0, -14.55))
		]
	},
	{
		"name": "Grass_Wispy_Tall",
		"scene": load("res://assets/environment/nature/Grass_Wispy_Tall.gltf"),
		"transforms": [
			Transform3D(Basis(), Vector3(11.37, 0.0, 13.16)),
			Transform3D(Basis(), Vector3(-4.64, 0.0, -10.07)),
			Transform3D(Basis(), Vector3(7.95, 0.0, 15.84)),
			Transform3D(Basis(), Vector3(-1.6, 0.0, 23.48)),
			Transform3D(Basis(), Vector3(16.9, 0.0, -7.01))
		]
	},
	{
		"name": "Grass_Common_Tall",
		"scene": load("res://assets/environment/nature/Grass_Common_Tall.gltf"),
		"transforms": [
			Transform3D(Basis(), Vector3(3.65, 0.0, -8.93)),
			Transform3D(Basis(), Vector3(20.75, 0.0, 6.68)),
			Transform3D(Basis(), Vector3(10.09, 0.0, -13.83)),
			Transform3D(Basis(), Vector3(-9.99, 0.0, -21.54)),
			Transform3D(Basis(), Vector3(19.75, 0.0, 11.74)),
			Transform3D(Basis(), Vector3(20.84, 0.0, -8.25)),
			Transform3D(Basis(), Vector3(-7.56, 0.0, 6.37))
		]
	},
	{
		"name": "Grass_Common_Short",
		"scene": load("res://assets/environment/nature/Grass_Common_Short.gltf"),
		"transforms": [
			Transform3D(Basis(), Vector3(-20.1, 0.0, -9.13)),
			Transform3D(Basis(), Vector3(-11.54, 0.0, -1.29))
		]
	},
	{
		"name": "Pebble_Round_1",
		"scene": load("res://assets/environment/nature/Pebble_Round_1.gltf"),
		"transforms": [
			Transform3D(Basis(), Vector3(8.68, 0.0, 0.46)),
			Transform3D(Basis(), Vector3(-15.18, 0.0, 9.6))
		]
	},
	{
		"name": "Pebble_Round_3",
		"scene": load("res://assets/environment/nature/Pebble_Round_3.gltf"),
		"transforms": [
			Transform3D(Basis(), Vector3(-12.07, 0.0, 4.34)),
			Transform3D(Basis(), Vector3(10.97, 0.0, 15.57))
		]
	},
	{
		"name": "Pebble_Square_2",
		"scene": load("res://assets/environment/nature/Pebble_Square_2.gltf"),
		"transforms": [
			Transform3D(Basis(), Vector3(13.32, 0.0, 0.66)),
			Transform3D(Basis(), Vector3(8.69, 0.0, 7.69)),
			Transform3D(Basis(), Vector3(12.24, 0.0, -9.13)),
			Transform3D(Basis(), Vector3(4.03, 0.0, 10.42))
		]
	},
	{
		"name": "Mushroom_Common",
		"scene": load("res://assets/environment/nature/Mushroom_Common.gltf"),
		"transforms": [
			Transform3D(Basis(), Vector3(2.95, 0.0, 13.35))
		]
	},
	{
		"name": "Mushroom_Laetiporus",
		"scene": load("res://assets/environment/nature/Mushroom_Laetiporus.gltf"),
		"transforms": [
			Transform3D(Basis(), Vector3(-7.41, 0.0, 16.13)),
			Transform3D(Basis(), Vector3(11.34, 0.0, 6.97)),
			Transform3D(Basis(), Vector3(17.72, 0.0, 3.93))
		]
	},
	{
		"name": "Flower_4_Group",
		"scene": load("res://assets/environment/nature/Flower_4_Group.gltf"),
		"transforms": [
			Transform3D(Basis(), Vector3(-5.06, 0.0, 1.32)),
			Transform3D(Basis(), Vector3(11.19, 0.0, 2.0)),
			Transform3D(Basis(), Vector3(-6.77, 0.0, 6.72)),
			Transform3D(Basis(), Vector3(13.48, 0.0, -14.37)),
			Transform3D(Basis(), Vector3(-10.46, 0.0, 18.19))
		]
	},
	{
		"name": "Flower_3_Group",
		"scene": load("res://assets/environment/nature/Flower_3_Group.gltf"),
		"transforms": [
			Transform3D(Basis(), Vector3(7.1, 0.0, -9.47))
		]
	},
	{
		"name": "Fern_1",
		"scene": load("res://assets/environment/nature/Fern_1.gltf"),
		"transforms": [
			Transform3D(Basis(), Vector3(10.14, 0.0, -7.1)),
			Transform3D(Basis(), Vector3(-11.17, 0.0, -7.13)),
			Transform3D(Basis(), Vector3(-13.27, 0.0, 5.08)),
			Transform3D(Basis(), Vector3(-5.11, 0.0, -8.81)),
			Transform3D(Basis(), Vector3(7.32, 0.0, -8.72))
		]
	}
]

func bake(target: Node3D) -> void:
	for g in GROUPS:
		var instance = g["scene"].instantiate()
		var mesh = _find_first_mesh(instance)
		if mesh == null:
			continue
		var multi_mesh: MultiMesh = MultiMesh.new()
		multi_mesh.mesh = mesh
		multi_mesh.transform_format = MultiMesh.TRANSFORM_3D
		multi_mesh.instance_count = g["transforms"].size()
		for i in range(g["transforms"].size()):
			multi_mesh.set_instance_transform(i, g["transforms"][i])
		var mm: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mm.name = g["name"]
		mm.multimesh = multi_mesh
		target.add_child(mm)

func _find_first_mesh(node: Node) -> Mesh:
	if node is MeshInstance3D:
		return node.mesh
	for child in node.get_children():
		var found: Mesh = _find_first_mesh(child)
		if found != null:
			return found
	return null

