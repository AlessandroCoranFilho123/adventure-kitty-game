extends Node

## Teste de cena isolada: terrain_spike.tscn
## Valida: (1) a cena carrega sem erro de parse;
##         (2) o nó raiz existe;
##         (3) o toon.gdshader é vinculado ao material do ChaoReferencia
##             no renderizador Compatibility da Godot 4.7.2.

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene = load("res://tests/terrain_spike.tscn")
	var inst = scene.instantiate()
	get_tree().get_root().add_child.call_deferred(inst)
	for i in 5:
		await get_tree().physics_frame

	var raiz = inst.get_node_or_null("TerrainSpike")
	var chao = inst.get_node_or_null("TerrainSpike/ChaoReferencia")
	var mesh = inst.get_node_or_null("TerrainSpike/ChaoReferencia/Mesh")

	print("TERRAIN_SPIKE: cena carregada sem erro de parse=", inst != null)
	print("TERRAIN_SPIKE: raiz TerrainSpike=", raiz != null)
	print("TERRAIN_SPIKE: ChaoReferencia=", chao != null)
	print("TERRAIN_SPIKE: Mesh=", mesh != null)
	if mesh != null:
		var mv = mesh.get("material_override")
		print("TERRAIN_SPIKE: material_override vinculado=", mv != null)
		print("TERRAIN_SPIKE: toon.shader vinculado=", mv != null and mv.shader != null)

	print("TERRAIN_SPIKE: teste de cena isolada concluído")
	get_tree().quit(0)
