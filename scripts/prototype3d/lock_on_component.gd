class_name LockOnComponent
extends Node

## Mira/lock-on do protótipo 3D (ADR-012). Adquire o inimigo vivo mais
## próximo; troca ciclando os candidatos pelo ângulo em torno de Neko;
## descarta alvos mortos ou fora de alcance (com histerese).
## Consumidores: Player3D (facing), CameraRig3D (enquadramento), HUD.

signal target_changed(target: Node3D)

@export var max_range: float = CombatDefaults.LOCKON_RANGE

var target: Node3D

var _player: Node3D


func _ready() -> void:
	_player = get_parent() as Node3D


func has_target() -> bool:
	return target != null and is_instance_valid(target)


func toggle() -> void:
	if has_target():
		_set_target(null)
	else:
		acquire()


func acquire() -> void:
	if _player == null:
		return
	var best: Node3D = null
	var best_dist_sq := max_range * max_range
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Node3D
		if enemy == null or not enemy.has_method("is_lockable") or not enemy.is_lockable():
			continue
		var dist_sq := _flat_dist_sq(enemy)
		if dist_sq < best_dist_sq:
			best_dist_sq = dist_sq
			best = enemy
	_set_target(best)


## Alterna para o alvo válido mais próximo no ângulo a partir do atual.
## direction = +1 cicla no sentido do ângulo positivo (próximo — D5/D6);
## direction = -1 cicla no sentido oposto (anterior — RB/LB em D6). A
## correspondência exata da roda do mouse segue OPEN (O34).
func switch_target(direction: int = 1) -> void:
	if not has_target():
		acquire()
		return
	var candidates := _candidates()
	if candidates.size() < 2:
		return
	# Cicla pelo ângulo assinado em torno de Neko a partir do alvo atual.
	var current_dir := target.global_position - _player.global_position
	current_dir.y = 0.0
	var best: Node3D = null
	if direction >= 0:
		var best_angle := INF
		for candidate in candidates:
			if candidate == target:
				continue
			var offset := candidate.global_position - _player.global_position
			offset.y = 0.0
			if offset.length_squared() < 0.0001:
				continue
			var angle := current_dir.signed_angle_to(offset, Vector3.UP)
			var wrapped := angle if angle > 0.0 else angle + TAU
			if wrapped < best_angle:
				best_angle = wrapped
				best = candidate
	else:
		var best_angle := -INF
		for candidate in candidates:
			if candidate == target:
				continue
			var offset := candidate.global_position - _player.global_position
			offset.y = 0.0
			if offset.length_squared() < 0.0001:
				continue
			var angle := current_dir.signed_angle_to(offset, Vector3.UP)
			var wrapped := angle if angle < 0.0 else angle - TAU
			if wrapped > best_angle:
				best_angle = wrapped
				best = candidate
	if best != null:
		_set_target(best)


func clear() -> void:
	_set_target(null)


func _physics_process(_delta: float) -> void:
	if not has_target():
		return
	if not (target as Node3D).is_lockable() \
			or _flat_dist_sq(target) > pow(max_range * CombatDefaults.LOCKON_BREAK_FACTOR, 2.0):
		_set_target(null)


func _candidates() -> Array[Node3D]:
	var result: Array[Node3D] = []
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Node3D
		if enemy != null and enemy.has_method("is_lockable") and enemy.is_lockable() \
				and _flat_dist_sq(enemy) <= max_range * max_range:
			result.append(enemy)
	return result


func _flat_dist_sq(node: Node3D) -> float:
	var offset := node.global_position - _player.global_position
	offset.y = 0.0
	return offset.length_squared()


func _set_target(new_target: Node3D) -> void:
	if target == new_target:
		return
	target = new_target
	target_changed.emit(target)
