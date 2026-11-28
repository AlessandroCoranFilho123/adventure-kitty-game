class_name Sanctuary
extends Node3D

## Santuário ao norte de Kirigakure (G38 — criador, 16/11/2026): o boss
## (Ignis — D21) aguarda ao fundo (a sala está pronta; o boss em si é
## entrega futura). Progressão em 2 fases com portas trancadas: entrar na
## estrutura FECHA a entrada e spawna 3 inimigos; derrotando libera o baú
## com a CHAVE (abre a porta 2); na sala 2 um MINIBOSS guarda o baú com a
## CHAVE ESPECIAL (abre a porta do boss). Se o jogador morrer, tudo volta.

signal boss_door_opened
signal chest_opened(chest: Chest)   # G59: arena mapeia reward_id → objetivo
signal miniboss_died()              # G59: miniboss do santuário derrotado

const ENEMY_SCENE := "res://scenes/prototype3d/enemy_3d.tscn"
const CHEST_SCENE := "res://scenes/prototype3d/chest.tscn"

const SPAWNS_PHASE1: Array[Vector3] = [
	Vector3(-4.0, 0.75, -93.0), Vector3(0.0, 0.75, -95.0), Vector3(4.0, 0.75, -93.0),
]
const CHEST1_POSITION := Vector3(0.0, 0.67, -99.5)
const SPAWN_MINIBOSS := Vector3(0.0, 0.75, -101.0)
const CHEST2_POSITION := Vector3(0.0, 0.67, -103.5)

enum State { CLOSED, PHASE1, PHASE2, DONE }

var player: Player3D
var hud: CanvasLayer
var armed: bool = false
var state: State = State.CLOSED
var _alive: int = 0
var _spawned: Array[Node] = []
var _player_at_door2: bool = false

var entrance_door: Node3D
var door2: Node3D
var door3: Node3D
var entrance_trigger: Area3D
var door2_area: Area3D
var door2_prompt: Label3D


func setup(p: Player3D, hud_ref: CanvasLayer) -> void:
	player = p
	hud = hud_ref
	_build_structure()
	entrance_trigger.body_entered.connect(_on_entrance_entered)
	door2_area.body_entered.connect(_on_door2_entered)
	door2_area.body_exited.connect(_on_door2_exited)


## As portas/gatilhos são construídos por código (o nó do santuário é
## criado pela arena via .new() — nada de cena para editar aqui).
func _build_structure() -> void:
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.45, 0.44, 0.42)
	# Porta de entrada: aparece FECHADA quando o jogador entra (G38).
	entrance_door = _make_door("EntranceDoor", Vector3(0.0, 1.55, -86.5), stone)
	# Porta 2: trancada até a CHAVE (fase 1).
	door2 = _make_door("Door2", Vector3(0.0, 1.55, -96.0), stone)
	door2_area = Area3D.new()
	door2_area.name = "InteractArea"
	door2_area.collision_layer = 0
	door2_area.collision_mask = 2
	var d2_shape := CollisionShape3D.new()
	var d2_box := BoxShape3D.new()
	d2_box.size = Vector3(3.5, 2.5, 1.6)
	d2_shape.shape = d2_box
	d2_shape.position = Vector3(0, 1.0, 0)
	door2_area.add_child(d2_shape)
	door2.add_child(door2_area)
	door2_prompt = Label3D.new()
	door2_prompt.name = "Prompt"
	door2_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	door2_prompt.font_size = 26
	door2_prompt.pixel_size = 0.01
	door2_prompt.modulate = Color(1, 0.84, 0.3, 1)
	door2_prompt.text = "Trancada"
	door2_prompt.position = Vector3(0, 2.3, -0.4)
	door2.add_child(door2_prompt)
	# Porta do boss: abre com a CHAVE ESPECIAL.
	door3 = _make_door("Door3", Vector3(0.0, 1.55, -104.0), stone)

	# Gatilho de entrada: entrar na estrutura tranca a porta atrás (G38).
	entrance_trigger = Area3D.new()
	entrance_trigger.name = "EntranceTrigger"
	entrance_trigger.collision_layer = 0
	entrance_trigger.collision_mask = 2
	var trigger_shape := CollisionShape3D.new()
	var trigger_box := BoxShape3D.new()
	trigger_box.size = Vector3(6, 2.5, 2.0)
	trigger_shape.shape = trigger_box
	trigger_shape.position = Vector3(0, 1.2, -87.5)
	entrance_trigger.add_child(trigger_shape)
	add_child(entrance_trigger)


func _make_door(door_name: String, pos: Vector3, mat: StandardMaterial3D) -> Node3D:
	var door := Node3D.new()
	door.name = door_name
	door.position = pos
	add_child(door)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(2.2, 3.0, 0.5)
	mesh.mesh = box
	mesh.material_override = mat
	door.add_child(mesh)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var col := BoxShape3D.new()
	col.size = Vector3(2.2, 3.0, 0.5)
	shape.shape = col
	body.add_child(shape)
	door.add_child(body)
	return door


func reset() -> void:
	for node in _spawned:
		if is_instance_valid(node):
			node.queue_free()
	_spawned.clear()
	_alive = 0
	state = State.CLOSED
	_set_entrance(false)
	_set_door(door2, false)
	_set_door(door3, false)
	_player_at_door2 = false


func _set_entrance(closed: bool) -> void:
	entrance_door.visible = closed
	var shape := entrance_door.get_node_or_null("Shape") as CollisionShape3D
	if shape != null:
		shape.set_deferred("disabled", not closed)


func _set_door(door: Node3D, closed: bool) -> void:
	door.visible = not closed
	var shape := door.get_node_or_null("Shape") as CollisionShape3D
	if shape != null:
		shape.set_deferred("disabled", not closed)
	if closed:
		door.position.y = 1.55


func _open_door(door: Node3D) -> void:
	var shape := door.get_node_or_null("Shape") as CollisionShape3D
	if shape != null:
		shape.set_deferred("disabled", true)
	var tween := create_tween()
	tween.tween_property(door, "position:y", door.position.y - 2.9, 0.9) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _on_entrance_entered(body: Node3D) -> void:
	if not armed or state != State.CLOSED or not (body is Player3D):
		return
	state = State.PHASE1
	_set_entrance(true)
	_spawn_wave(SPAWNS_PHASE1)
	if hud != null:
		hud.show_message("A porta se fechou atrás de você...")


func _spawn_wave(spawns: Array[Vector3]) -> void:
	var scene: PackedScene = load(ENEMY_SCENE)
	for pos in spawns:
		var enemy: Enemy3D = scene.instantiate()
		enemy.position = pos
		add_child(enemy)
		enemy.set_player(player)
		enemy.combat_message.connect(hud.show_message)
		enemy.enemy_died.connect(_on_enemy_died.bind(enemy))
		_spawned.append(enemy)
	_alive = spawns.size()


## G59: posição REAL do spawn do miniboss do santuário (mundo→mapa).
func miniboss_position() -> Vector3:
	return SPAWN_MINIBOSS


func _spawn_miniboss() -> void:
	var enemy: Enemy3D = (load(ENEMY_SCENE) as PackedScene).instantiate()
	enemy.position = SPAWN_MINIBOSS
	add_child(enemy)
	enemy.set_miniboss()
	enemy.set_player(player)
	enemy.combat_message.connect(hud.show_message)
	enemy.enemy_died.connect(_on_enemy_died.bind(enemy))
	enemy.enemy_died.connect(func() -> void: miniboss_died.emit())
	_spawned.append(enemy)
	_alive = 1


func _spawn_chest(pos: Vector3, reward_id: String, reward_name: String,
		reward_desc: String, color: Color) -> Chest:
	var chest: Chest = (load(CHEST_SCENE) as PackedScene).instantiate()
	chest.position = pos
	chest.reward_id = reward_id
	chest.reward_name = reward_name
	chest.reward_desc = reward_desc
	chest.reward_color = color
	add_child(chest)
	_spawned.append(chest)
	chest.opened.connect(_on_sanctuary_chest_opened.bind(reward_id))
	chest.opened.connect(func(_n: String) -> void: chest_opened.emit(chest))
	return chest


func _on_enemy_died(enemy: Node) -> void:
	_alive = maxi(_alive - 1, 0)
	if _spawned.has(enemy):
		_spawned.erase(enemy)
	match state:
		State.PHASE1:
			if _alive == 0:
				_spawn_chest(CHEST1_POSITION, "key_kirigakure", "Chave",
						"Abre uma porta do santuário.", Color(0.9, 0.85, 0.5))
				if hud != null:
					hud.show_message("Um baú apareceu no fundo do santuário")
		State.PHASE2:
			if _alive == 0:
				_spawn_chest(CHEST2_POSITION, "key_kirigakure_special",
						"Chave Especial", "Abre a porta da sala do boss.",
						Color(0.85, 0.6, 0.9))
				if hud != null:
					hud.show_message("A CHAVE ESPECIAL apareceu!")


func _on_sanctuary_chest_opened(_reward_name: String, reward_id: String) -> void:
	if reward_id == "key_kirigakure_special" and state == State.PHASE2:
		state = State.DONE
		_open_door(door3)
		boss_door_opened.emit()
		if hud != null:
			hud.show_message("A porta da sala do boss se abriu")


func _on_door2_entered(body: Node3D) -> void:
	if state != State.PHASE1 or not (body is Player3D):
		return
	_player_at_door2 = true
	if body.inventory.get_item_count("key_kirigakure") > 0:
		door2_prompt.text = "E Abrir"
	else:
		door2_prompt.text = "Trancada"
	door2_prompt.visible = true


func _on_door2_exited(body: Node3D) -> void:
	_player_at_door2 = false
	door2_prompt.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if state != State.PHASE1 or not _player_at_door2:
		return
	if event.is_action_pressed("interact") and player != null \
			and player.inventory.get_item_count("key_kirigakure") > 0:
		state = State.PHASE2
		_player_at_door2 = false
		_open_door(door2)
		door2_prompt.visible = false
		# PD-35 (21/11/2026): a Chave É CONSUMIDA ao abrir a porta 2
		# (decisão do criador — estilo Zelda).
		player.inventory.remove_item("key_kirigakure", 1)
		_spawn_miniboss()
		get_viewport().set_input_as_handled()
