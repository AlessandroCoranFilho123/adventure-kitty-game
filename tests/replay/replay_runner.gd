extends SceneTree

## Input replay determinístico (G57 — TOOLBOX prioridade máxima do criador).
## Reproduz uma sequência de entradas em frames EXATOS de física e valida o
## estado do combate contra expectativas gravadas no JSON — transformando o
## "mesmo parry em frames exatos antes e depois de uma mudança" em teste de
## regressão (COMBAT_GATE contínuo, sem playtest manual).
##
## Formato do replay (tests/replays/*.json):
##   meta:      {name, scene, total_frames, created, note}
##   setup:     {"teleport": [{"subject": "enemy1", "position": [x, y, z]}]}
##   events:    [{"frame": N, "action": "block", "pressed": true}]
##   expectations: [{"frame": N, "subject": "player", "prop": "posture",
##                   "op": "==", "value": 0.0, "label": "..."}]
## Sujeitos: "player" e "enemyN" (inimigos ordenados por nome). Props:
## state (nome do enum), posture, health, pos_x, pos_z.
##
## Uso:
##   godot --headless --path . --script res://tests/replay/replay_runner.gd -- \
##       res://tests/replays/parry_perfeito_basico.json [--trace=build/trace.csv]
## O CSV de trace serve de calibração de frames e de verificação de
## determinismo (dois runs → diff dos CSVs deve ser vazio).

var _failures: Array[String] = []
var _events: Array = []
var _event_idx: int = 0
var _expectations: Array = []
var _exp_idx: int = 0
var _subjects: Dictionary = {}       # nome -> Node
var _subject_order: Array[String] = []
var _trace: FileAccess = null
var _frame := -1


func _initialize() -> void:
	var replay_path := ""
	var trace_path := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--trace="):
			trace_path = arg.substr(8)
		elif not arg.begins_with("--"):
			replay_path = arg
	if replay_path.is_empty():
		print("uso: replay_runner.gd -- <replay.json> [--trace=caminho.csv]")
		quit(2)
		return
	_run(replay_path, trace_path)


func _run(replay_path: String, trace_path: String) -> void:
	var data: Variant = JSON.parse_string(
			FileAccess.get_file_as_string(replay_path))
	if typeof(data) != TYPE_DICTIONARY:
		print("REPLAY FAIL: JSON inválido (%s)" % replay_path)
		quit(2)
		return
	var meta: Dictionary = data.get("meta", {})
	var scene: PackedScene = load(meta.get("scene",
			"res://scenes/prototype3d/arena_3d.tscn"))
	if scene == null:
		print("REPLAY FAIL: cena não carregou")
		quit(2)
		return
	var arena: Node = scene.instantiate()
	root.add_child(arena)
	await physics_frame

	_setup(data.get("setup", {}))
	_build_subjects()
	if trace_path != "":
		_trace = FileAccess.open(trace_path, FileAccess.WRITE)
		_trace.store_line("frame," + _trace_header())

	_events = data.get("events", [])
	_expectations = data.get("expectations", [])
	var total_frames: int = int(meta.get("total_frames", 600))

	for frame in range(total_frames):
		_frame = frame
		while _event_idx < _events.size() \
				and int(_events[_event_idx].get("frame", -1)) == frame:
			var ev: Dictionary = _events[_event_idx]
			if bool(ev.get("pressed", true)):
				Input.action_press(ev.get("action"))
			else:
				Input.action_release(ev.get("action"))
			_event_idx += 1
		await physics_frame
		_write_trace()
		while _exp_idx < _expectations.size() \
				and int(_expectations[_exp_idx].get("frame", -1)) == frame:
			_check_expectation(_expectations[_exp_idx])
			_exp_idx += 1

	if _trace != null:
		_trace.close()
	if not _exp_idx >= _expectations.size():
		for i in range(_exp_idx, _expectations.size()):
			_failures.append("expectativa nunca alcançada: "
					+ str(_expectations[i]))
	if _failures.is_empty():
		print("REPLAY OK: %s (%d frames, %d entradas, %d expectativas)"
				% [meta.get("name", replay_path.get_file()), total_frames,
				_events.size(), _expectations.size()])
		quit(0)
	else:
		print("REPLAY FAIL: %s — %d falha(s)" %
				[meta.get("name", replay_path.get_file()), _failures.size()])
		for f in _failures:
			print("  X ", f)
		quit(1)


func _setup(setup: Dictionary) -> void:
	for t in setup.get("teleport", []):
		var node: Node3D = _resolve(str(t.get("subject")))
		if node != null:
			var pos: Array = t.get("position", [0, 0, 0])
			node.global_position = Vector3(float(pos[0]), float(pos[1]),
					float(pos[2]))


func _build_subjects() -> void:
	var arena := root.get_child(root.get_child_count() - 1)
	_subjects["player"] = arena.get_node_or_null("Player")
	if _subjects["player"] == null:
		_subjects["player"] = arena.find_child("Player", true, false)
	var enemies: Array = get_nodes_in_group("enemies")
	var names: Array[String] = []
	for e in enemies:
		names.append(e.name)
	names.sort()
	for i in names.size():
		_subjects["enemy%d" % i] = enemies.filter(
				func(e: Node) -> bool: return e.name == names[i])[0]
	_subject_order.assign(_subjects.keys())
	_subject_order.sort()
	print("sujeitos: player=%s | %s" % [
			(_subjects["player"] as Node).name,
			", ".join(_subject_order.filter(
					func(s: String) -> bool: return s != "player"))])


func _trace_header() -> String:
	var cols: Array[String] = []
	for subject in _subject_order:
		for prop in _subject_props(subject):
			cols.append("%s_%s" % [subject, prop])
	return ",".join(cols)


func _subject_props(subject: String) -> Array[String]:
	if subject == "player":
		return ["state", "posture", "health", "pos_x", "pos_z"]
	return ["state", "posture", "health"]


func _write_trace() -> void:
	if _trace == null:
		return
	var row: Array[String] = [str(_frame)]
	for subject in _subject_order:
		var snap := _snapshot(subject)
		for prop in _subject_props(subject):
			var v: Variant = snap.get(prop, "")
			row.append(str(v) if typeof(v) != TYPE_FLOAT
					else "%.4f" % v)
	_trace.store_line(",".join(row))


func _snapshot(subject: String) -> Dictionary:
	var node: Node = _resolve(subject)
	if node == null:
		return {}
	var out := {}
	out["posture"] = node.posture.current_posture
	out["health"] = node.health.current_health
	if node is Node3D:
		out["pos_x"] = node.global_position.x
		out["pos_z"] = node.global_position.z
	var constants: Dictionary = node.get_script() \
			.get_script_constant_map().get("State", {})
	out["state"] = str(constants.find_key(node.get("state")))
	return out


func _resolve(subject: String) -> Node:
	return _subjects.get(subject)


func _check_expectation(exp: Dictionary) -> void:
	var subject := str(exp.get("subject"))
	var prop := str(exp.get("prop"))
	var snap := _snapshot(subject)
	var actual: Variant = snap.get(prop)
	if actual == null:
		_failures.append("frame %d: sujeito '%s' inexistente"
				% [exp.get("frame"), subject])
		return
	var expected: Variant = exp.get("value")
	var op := str(exp.get("op", "=="))
	var ok := false
	match op:
		"==":
			ok = absf(float(actual) - float(expected)) < 0.001 \
					if typeof(actual) == TYPE_FLOAT \
					else actual == expected
		"!=":
			ok = absf(float(actual) - float(expected)) >= 0.001 \
					if typeof(actual) == TYPE_FLOAT \
					else actual != expected
		">":
			ok = float(actual) > float(expected)
		"<":
			ok = float(actual) < float(expected)
		">=":
			ok = float(actual) >= float(expected)
		"<=":
			ok = float(actual) <= float(expected)
		"in":
			ok = (expected as Array).has(actual)
		_:
			_failures.append("op desconhecido: %s" % op)
			return
	if not ok:
		_failures.append("frame %d: %s.%s = %s %s %s — %s" % [
				exp.get("frame"), subject, prop, actual, op, expected,
				exp.get("label", "")])
