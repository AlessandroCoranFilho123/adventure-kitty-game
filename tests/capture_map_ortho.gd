extends SceneTree

## Captura ORTOGRÁFICA do terreno de Kirigakure (G59 — Fase 2 do sistema de
## mapas). A geometria do mapa nasce da CENA REAL — nada reconstruído à mão.
##
## Transformação mundo→mapa documentada (fonte da Fase 3):
##   - Câmera ortográfica em (0, 150, 0) com pitch −90° (olha para baixo);
##     "up" da câmera aponta para −Z (NORTE no topo da imagem).
##   - Viewport quadrado 2048²; camera.size = 220 m = extensão do mundo
##     (muros em ±110). Escala: 2048 / 220 ≈ 9,3 px/m.
##   - Pixel: x_px = 1024 + x_m × s ; y_px = 1024 + z_m × s (y da imagem
##     cresce para BAIXO = +Z/sul; o eixo Z do mundo vira o Y da imagem,
##     sem inversão adicional — norte fica no topo).
##   - Prova: teste unitário reconstrói a mesma fórmula para um objeto de
##     posição conhecida (scripts/core/kingdom_maps.gd).
##
## Execução (COM JANELA — renderiza de verdade):
##   godot --path . --script res://tests/capture_map_ortho.gd
## Saída: build/captures/map_raw_kirigakure.png (bruto, pré-estilização).

const MAP_SIZE_PX := 2048
const WORLD_METERS := 220.0        # muros em ±110 (G38/D9)
const CAMERA_HEIGHT := 150.0
const OCEAN_BG := Color("6eb9b5")  # água da carta ilustrada (map.html)


func _initialize() -> void:
	_run()


func _run() -> void:
	# A ARENA (não o kirigakure_environment isolado) porque a luz do sol e
	# o WorldEnvironment vivem nela — o mundo é filho da arena. Mesma
	# geometria, luz real do jogo.
	var scene: PackedScene = load("res://scenes/prototype3d/arena_3d.tscn")
	if scene == null:
		printerr("CAPTURA FALHOU: arena_3d.tscn não carregou")
		quit(1)
		return
	var arena: Node = scene.instantiate()
	root.add_child(arena)
	for i in range(5):
		await physics_frame

	# Só GEOGRAFIA na captura: entidades dinâmicas e interface fora.
	for node in iter_all_nodes(root):
		if node is CanvasLayer or node is Label3D:
			(node as Node).visible = false
	for enemy in get_nodes_in_group("enemies"):
		(enemy as Node3D).visible = false
	var player: Node3D = arena.find_child("Player", true, false)
	if player != null:
		player.visible = false
	for chest in ["Environment/PropsMisc/Parkour/ParkEnd/ChestParkour",
			"Environment/PropsMisc/ChestHouse", "Environment/PropsMisc/ChestWest"]:
		var chest_node: Node3D = arena.get_node_or_null(NodePath(chest))
		if chest_node != null:
			chest_node.visible = false
	RenderingServer.set_default_clear_color(OCEAN_BG)

	# Sol cartográfico: de cima, o toon shading colapsa na banda clara
	# (tudo ~220,214,199 — sem relevo). Para o MAPA, inclinar o sol cria
	# bandas distintas por encosta (leste/sul iluminado, norte/oeste em
	# sombra) — escolha de PRESENTAÇÃO da captura, não altera a geometria.
	var sun: DirectionalLight3D = null
	for node in iter_all_nodes(root):
		if node is DirectionalLight3D:
			sun = node
			break
	if sun != null:
		sun.rotation_degrees = Vector3(-52.0, 155.0, 0.0)

	# Caminho do Movie Maker (prova de render no Compatibility): janela raiz
	# 2048² + câmera ortográfica corrente do viewport principal.
	DisplayServer.window_set_size(Vector2i(MAP_SIZE_PX, MAP_SIZE_PX))
	await physics_frame
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = WORLD_METERS
	camera.position = Vector3(0.0, CAMERA_HEIGHT, 0.0)
	camera.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	root.add_child(camera)
	camera.make_current()
	await physics_frame
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw

	var image := root.get_texture().get_image()
	var dir := "build/captures"
	DirAccess.make_dir_recursive_absolute(dir)
	var out := "%s/map_raw_kirigakure.png" % dir
	var err := image.save_png(out)
	print("CAPTURA %s: %s (%d×%d)" % ["OK" if err == OK else "FALHOU",
			out, image.get_width(), image.get_height()])
	quit(0 if err == OK else 1)


func iter_all_nodes(node: Node) -> Array:
	var result: Array = [node]
	for child in node.get_children():
		result.append_array(iter_all_nodes(child))
	return result
