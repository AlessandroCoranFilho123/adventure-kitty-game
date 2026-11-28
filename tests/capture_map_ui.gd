extends SceneTree

## Evidência visual do sistema de mapas (G59 — Fase 3): abre o inventário
## na aba Mapa com objetivos pré-marcados, captura a visão do reino e a
## visão de Zephyros (provisória). Janela REAL (renderiza de verdade).
## Execução: godot --path . --script res://tests/capture_map_ui.gd

func _initialize() -> void:
	_run()


func _run() -> void:
	var scene: PackedScene = load("res://scenes/prototype3d/arena_3d.tscn")
	var arena: Node = scene.instantiate()
	root.add_child(arena)
	for i in range(8):
		await physics_frame
	var player: Player3D = arena.get_node("Player")
	var inventory: CanvasLayer = arena.inventory_ui
	inventory.set_map_context(arena.kingdom_objectives,
			arena._unlocked_rest_points, player)
	# Estado pré-marcado para a evidência: 3 baús + miniboss oeste (40%).
	arena.kingdom_objectives.mark_completed("chest_kirigakure_01")
	arena.kingdom_objectives.mark_completed("chest_kirigakure_02")
	arena.kingdom_objectives.mark_completed("chest_kirigakure_03")
	arena.kingdom_objectives.mark_completed("miniboss_kirigakure_01")
	inventory.open(player.inventory, player)
	inventory._set_tab(1)
	await _wait_and_save("build/captures/map_ui_reino.png")
	inventory._toggle_map_scope()
	await _wait_and_save("build/captures/map_ui_zephyros.png")
	quit(0)


func _wait_and_save(path: String) -> void:
	for i in range(12):
		await physics_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute("build/captures")
	var err := image.save_png(path)
	print("CAPTURA %s: %s" % ["OK" if err == OK else "FALHOU", path])
