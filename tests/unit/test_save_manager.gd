extends RefCounted

## Testes unitários do SaveManager (L4 — TEST_PLAN 3.5): escrita atômica
## (AK-030), trato de slots corrompidos (AK-033), sanitização de valores
## não finitos (AK-137), campos do ponto único de serialização (AK-031)
## e metadados. Instancia o script diretamente (hermético — não depende do
## autoload) e usa user://test_saves (AK-036): o save real fica intacto.

const TEST_DIR := "user://test_saves"


static func run() -> Array[String]:
	var failures: Array[String] = []
	_test_roundtrip_fields(failures)
	_test_atomic_write(failures)
	_test_corrupted_slot(failures)
	_test_nan_sanitized(failures)
	_test_v5_to_v6_migration(failures)
	return failures


static func _check(failures: Array[String], test_name: String, condition: bool) -> void:
	if not condition:
		failures.append("test_save_manager: %s" % test_name)


static func _make_manager() -> Node:
	var manager: Node = (load("res://scripts/save/save_manager.gd") as GDScript).new()
	manager.save_dir = TEST_DIR
	for slot in manager.SLOT_COUNT:
		manager.delete_slot(slot)
		for suffix in [".tmp", ".bak", ".corrupt"]:
			_remove_if_exists("%s/slot_%d.json%s" % [TEST_DIR, slot, suffix])
	return manager


static func _remove_if_exists(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


static func _test_v5_to_v6_migration(failures: Array[String]) -> void:
	# G59: um save v5 REAL (sem world.objectives) migra na carga — nada
	# concluído e apenas Kirigakure possuído (decisão §1.3).
	var m := _make_manager()
	var v5_path := "%s/slot_2.json" % TEST_DIR
	_remove_if_exists(v5_path)
	var v5_payload := {
		"save_version": 5,
		"meta": {"character": "Neko", "location": "Teste v5",
			"progress": "", "playtime_seconds": 0.0},
		"player": {"pos": [0.0, 0.4, 8.0], "health": 10.0, "xp": 0.0},
		"world": {"enemies_defeated": 2, "map_unlocked": false,
			"rest_points": ["camp"],
			"objectives_missing": "campo do futuro ignorado"},
	}
	var file := FileAccess.open(v5_path, FileAccess.WRITE)
	file.store_string(JSON.stringify(v5_payload))
	file.close()
	var loaded: Dictionary = m.load_slot(2)
	_remove_if_exists(v5_path)
	_check(failures, "save v5 carrega (não é tratado como corrompido)",
			not loaded.is_empty())
	if loaded.is_empty():
		m.free()
		return
	var world: Dictionary = loaded.get("world", {})
	var objectives: Dictionary = world.get("objectives", {})
	_check(failures, "migração cria objectives.completed vazio",
			typeof(objectives.get("completed", null)) == TYPE_ARRAY
			and (objectives.get("completed", []) as Array).is_empty())
	_check(failures, "migração concede apenas Kirigakure",
			objectives.get("maps_owned", []) == ["kirigakure"])
	_check(failures, "campos v5 anteriores preservados",
			int(world.get("enemies_defeated", -1)) == 2
			and (world.get("rest_points", []) as Array) == ["camp"])
	m.free()


static func _test_roundtrip_fields(failures: Array[String]) -> void:
	var m := _make_manager()
	var payload := {
		"meta": {"character": "Neko", "location": "Teste",
			"progress": "1 inimigo derrotado", "playtime_seconds": 12.0},
		"player": {"pos": [1.0, 0.5, 2.0], "health": 8.0, "max_health": 12.0,
			"xp": 1500.0, "crunchies": 1000.0, "inventory": {"item_x": {"count": 2}}},
		"world": {"enemies_defeated": 1},
	}
	_check(failures, "save_slot succeeded", m.save_slot(0, payload))
	var loaded: Dictionary = m.load_slot(0)
	_check(failures, "loaded slot is not empty", not loaded.is_empty())
	if not loaded.is_empty():
		var player_data: Dictionary = loaded.get("player", {})
		_check(failures, "crunchies persisted under the historical save key (AK-031/D14)",
				float(player_data.get("crunchies", -1.0)) == 1000.0)
		var inventory_data: Dictionary = player_data.get("inventory", {})
		var item: Dictionary = inventory_data.get("item_x", {})
		_check(failures, "inventory persisted (AK-031)", int(item.get("count", 0)) == 2)
		_check(failures, "world persisted (AK-031)",
				int(loaded.get("world", {}).get("enemies_defeated", -1)) == 1)
		_check(failures, "max_health persisted",
				float(player_data.get("max_health", 0.0)) == 12.0)
	m.free()


static func _test_atomic_write(failures: Array[String]) -> void:
	var m := _make_manager()
	var bak_path := "%s/slot_0.json.bak" % TEST_DIR
	m.save_slot(0, {"meta": {"progress": "A"}, "player": {"xp": 1.0}})
	_check(failures, ".bak absent before the second save", not FileAccess.file_exists(bak_path))
	_check(failures, "second save succeeded", m.save_slot(0, {"meta": {"progress": "B"}, "player": {"xp": 2.0}}))
	_check(failures, ".bak created by the second save (AK-030)", FileAccess.file_exists(bak_path))
	var file := FileAccess.open(bak_path, FileAccess.READ)
	var bak_data: Variant = JSON.parse_string(file.get_as_text()) if file != null else null
	if file != null:
		file.close()
	if typeof(bak_data) == TYPE_DICTIONARY:
		var bak_player: Dictionary = (bak_data as Dictionary).get("player", {})
		_check(failures, ".bak holds the pre-save content (xp 1.0)",
				float(bak_player.get("xp", 0.0)) == 1.0)
	else:
		_check(failures, ".bak is valid JSON", false)
	# .tmp abandonado por uma queda não sobrevive nem corrompe o slot.
	var tmp_path := "%s/slot_1.json.tmp" % TEST_DIR
	var junk := FileAccess.open(tmp_path, FileAccess.WRITE)
	junk.store_string("lixo de uma queda no meio da escrita")
	junk.close()
	_check(failures, "save over stale .tmp succeeded",
			m.save_slot(1, {"meta": {}, "player": {"xp": 3.0}}))
	_check(failures, ".tmp consumed by the save (AK-030)", not FileAccess.file_exists(tmp_path))
	_check(failures, "final slot valid after stale .tmp", not m.load_slot(1).is_empty())
	m.free()


static func _test_corrupted_slot(failures: Array[String]) -> void:
	var m := _make_manager()
	var corrupt := FileAccess.open("%s/slot_2.json" % TEST_DIR, FileAccess.WRITE)
	corrupt.store_string("{\"save_version\": 2, \"player\": ")  # JSON truncado
	corrupt.close()
	var info: Dictionary = m.slot_info(2)
	_check(failures, "corrupt slot identified as existing", info.get("exists", false))
	_check(failures, "corrupt slot marked as corrupted (AK-033)", info.get("corrupted", false))
	_check(failures, "has_any_save ignores corrupt-only (AK-033)", not m.has_any_save())
	_check(failures, "most_recent_slot ignores corrupt (AK-033)", m.most_recent_slot() == -1)
	m.load_slot(2)
	_check(failures, "load quarantined a .corrupt copy (AK-033)",
			FileAccess.file_exists("%s/slot_2.json.corrupt" % TEST_DIR))
	_check(failures, "overwriting a corrupt slot succeeds",
			m.save_slot(2, {"meta": {}, "player": {"xp": 9.0}}))
	_check(failures, "slot valid after overwrite", not m.load_slot(2).is_empty())
	m.free()


static func _test_nan_sanitized(failures: Array[String]) -> void:
	var m := _make_manager()
	var payload := {
		"meta": {"playtime_seconds": NAN},
		"player": {"pos": [NAN, 0.5, INF], "health": NAN, "max_health": 12.0,
			"xp": 10.0, "crunchies": 5.0},
	}
	_check(failures, "save with NaN/inf succeeded", m.save_slot(0, payload))
	var loaded: Dictionary = m.load_slot(0)
	_check(failures, "slot with NaN is readable (AK-137)", not loaded.is_empty())
	if not loaded.is_empty():
		var player_data: Dictionary = loaded.get("player", {})
		var pos: Array = player_data.get("pos", [])
		_check(failures, "position with NaN/inf sanitized",
				pos.size() == 3 and is_finite(float(pos[0])) and is_finite(float(pos[2])))
		_check(failures, "health sanitized", is_finite(float(player_data.get("health", 0.0))))
	m.free()
