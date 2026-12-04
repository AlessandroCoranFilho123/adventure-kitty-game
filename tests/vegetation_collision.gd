extends Node

## Teste permanente da query física G49 (equivalente).
## Para cada instância de grama/flores (MultiMeshInstance3D em qualquer lugar
## sob Vegetation), posiciona um Area3D com esfera de raio 0,9 m na instância
## e verifica via get_overlapping_bodies() que NENHUMA toca um collider
## ilegítimo (qualquer collider que não seja o chão Floor nem seus filhos).
## Retorna quit(0) se nenhuma colisão ilegal, quit(1) caso contrário.

func _find_multimeshes(node: Node, out: Array[MultiMeshInstance3D]) -> void:
	for c in node.get_children():
		if c is MultiMeshInstance3D:
			out.append(c)
		_find_multimeshes(c, out)

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var arena = load("res://scenes/prototype3d/arena_3d.tscn").instantiate()
	get_tree().root.add_child(arena)
	for i in 15:
		await get_tree().physics_frame

	var environment = get_tree().get_root().get_node_or_null("Arena3D/Environment")
	if environment == null:
		print("FALHA: Environment não encontrado na arena")
		get_tree().quit(1)
	var vegetation = environment.get_node_or_null("Vegetation")
	if vegetation == null:
		print("FALHA: Vegetation não encontrado em Environment")
		get_tree().quit(1)

	# Collider legítimo: o chão (Floor). Quaisquer outro collider é ilegítimo.
	var floor = environment.get_node_or_null("Floor")
	if floor == null:
		print("FALHA: Floor não encontrado")
		get_tree().quit(1)

	var multi_meshes: Array[MultiMeshInstance3D] = []
	_find_multimeshes(vegetation, multi_meshes)
	print("G49: MultiMesh de vegetação encontrados: %d" % multi_meshes.size())

	# Área de consulta: esfera de raio 0,9 m.
	var area = Area3D.new()
	var cshape = CollisionShape3D.new()
	var sphere = SphereShape3D.new()
	sphere.radius = 0.9
	cshape.shape = sphere
	area.add_child(cshape)
	get_tree().root.add_child(area)

	var checked: int = 0
	var illegal: int = 0
	for mm in multi_meshes:
		var mesh = mm.multimesh
		if mesh == null:
			continue
		var count: int = mesh.instance_count
		for i in range(count):
			var t: Transform3D = mesh.get_instance_transform(i)
			var pos: Vector3 = t.origin
			area.position = pos
			var bodies: Array = area.get_overlapping_bodies()
			checked += 1
			for body in bodies:
				if body == floor or floor.is_ancestor_of(body):
					continue
				illegal += 1
				print("IGLEGÍTIMO: instância em %s colide com %s" % [pos, body.get_path()])

	print("G49: verificadas %d instâncias de grama/flores." % checked)
	print("G49: colisões com collider ilegítimo: %d" % illegal)
	if illegal > 0:
		print("G49 FALHOU: grama toca collider ilegítimo")
		get_tree().quit(1)
	else:
		print("G49 OK: nenhuma grama toca collider ilegítimo")
		get_tree().quit(0)
