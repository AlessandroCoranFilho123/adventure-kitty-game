class_name CombatDebugHud
extends CanvasLayer

## Overlay de debug de combate (G57 — TOOLBOX "overlay de debug de frames"):
## estado do player (FSM), postura, vida, cooldown/janela do parry e estado
## do inimigo mais próximo, atualizados por frame de física. Ativado APENAS
## pela variável de ambiente AK_DEBUG=1 (a arena instancia condicionalmente);
## no headless, o replay_runner escreve o mesmo dado em CSV (--trace).
## Ferramenta de ajuste de sensação — nunca visível em produção.

const LABEL_OFFSET := Vector2(12.0, 12.0)
const LINE_TEMPLATE := "Neko: %s | postura %.1f | vida %.1f\nparry: janela %.2f s restante | cooldown %.2f s\n%s: %s | postura %.1f (%.1f m)"

var _label: Label
var _player: Player3D


func _init(player: Player3D) -> void:
	_player = player
	layer = 90
	_label = Label.new()
	_label.position = LABEL_OFFSET
	_label.add_theme_font_size_override("font_size", 10)
	_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.92))
	_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_label.add_theme_constant_override("shadow_offset_y", 1)
	add_child(_label)


func _physics_process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		return
	var nearest := _nearest_enemy()
	var enemy_state := "—"
	var enemy_posture := -1.0
	var enemy_dist := -1.0
	if nearest != null:
		enemy_state = _state_name(nearest)
		enemy_posture = nearest.posture.current_posture
		enemy_dist = nearest.global_position.distance_to(
				_player.global_position)
	_label.text = LINE_TEMPLATE % [
		_state_name(_player),
		_player.posture.current_posture,
		_player.health.current_health,
		maxf(CombatDefaults.PARRY_WINDOW - _player._parry_window_elapsed,
				0.0) if _player.state == Player3D.State.PARRY_WINDOW else 0.0,
		_player._parry_cooldown_left,
		"Neko" if nearest == null else nearest.name,
		enemy_state,
		enemy_posture,
		enemy_dist,
	]


func _nearest_enemy() -> Enemy3D:
	var best: Enemy3D = null
	var best_dist := INF
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy3D
		if enemy == null or enemy.state == Enemy3D.State.DEAD:
			continue
		var dist: float = enemy.global_position.distance_to(
				_player.global_position)
		if dist < best_dist:
			best_dist = dist
			best = enemy
	return best


func _state_name(node: Node) -> String:
	var constants: Dictionary = node.get_script() \
			.get_script_constant_map().get("State", {})
	return str(constants.find_key(node.get("state")))
