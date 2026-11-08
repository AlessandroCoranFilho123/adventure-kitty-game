extends Node

## Persistência local (TECHNICAL_DESIGN.md 13 — versão 2).
## Slots em user://saves/slot_N.json, validação e versionamento.
## Autoload registrado em project.godot (primeiro autoload — ADR-009).

const SAVE_VERSION: int = 2
const SLOT_COUNT: int = 3
const DEFAULT_SAVE_DIR: String = "user://saves"

## Diretório dos slots em uso. Injetável para testes (AK-036/L0): as
## suítes apontam para user://test_saves e o save real fica intacto.
var save_dir: String = DEFAULT_SAVE_DIR

const CHARACTER_NAME: String = "Neko"

## Slot em uso na sessão atual (-1 = nenhum; definido por novo jogo/carga).
var current_slot: int = -1

## Dados de um carregamento pendente (menu → cena de mundo).
var pending_load: Dictionary = {}

## Tempo de jogo da sessão atual, em segundos (contabilizado sempre que
## o jogo roda; consolidado no slot ao salvar).
var _session_seconds: float = 0.0
## Tempo já gravado no slot carregado (base para o acúmulo).
var _slot_base_seconds: float = 0.0


func _process(delta: float) -> void:
	_session_seconds += delta


## Reinicia a contagem de sessão (novo jogo) ou parte do tempo gravado
## (continuar). Chamado pelo fluxo de menu.
func start_session(base_seconds: float = 0.0) -> void:
	_slot_base_seconds = maxf(base_seconds, 0.0)
	_session_seconds = 0.0


func get_total_playtime() -> float:
	return _slot_base_seconds + _session_seconds


func _slot_path(slot: int) -> String:
	return "%s/slot_%d.json" % [save_dir, slot]


func save_slot(slot: int, data: Dictionary) -> bool:
	if slot < 0 or slot >= SLOT_COUNT:
		return false
	var payload := {
		"save_version": SAVE_VERSION,
		"saved_at": Time.get_datetime_string_from_system(false, true),
		"meta": {
			"character": str(data.get("meta", {}).get("character", CHARACTER_NAME)),
			"location": str(data.get("meta", {}).get("location", "Desconhecido")),
			"progress": str(data.get("meta", {}).get("progress", "")),
			"playtime_seconds": float(data.get("meta", {}).get("playtime_seconds", get_total_playtime())),
		},
		"player": data.get("player", {}),
	}
	DirAccess.make_dir_recursive_absolute(save_dir)
	var file := FileAccess.open(_slot_path(slot), FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: falha ao abrir slot %d para escrita" % slot)
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()
	return true


func load_slot(slot: int) -> Dictionary:
	if slot < 0 or slot >= SLOT_COUNT or not FileAccess.file_exists(_slot_path(slot)):
		return {}
	var file := FileAccess.open(_slot_path(slot), FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("SaveManager: slot %d corrompido ou inválido" % slot)
		return {}
	var data: Dictionary = parsed
	var version := int(data.get("save_version", -1))
	if version > SAVE_VERSION:
		push_warning("SaveManager: slot %d de versão mais nova (%d)" % [slot, version])
		return {}
	# v1 → v2: normaliza campos ausentes com padrões seguros.
	if not data.has("meta"):
		var player_v1: Dictionary = data.get("player", {})
		data["meta"] = {
			"character": CHARACTER_NAME,
			"location": str(data.get("location", "Desconhecido")),
			"progress": "",
			"playtime_seconds": 0.0,
		}
		var health_v1: float = float(player_v1.get("health", 10.0))
		player_v1["health"] = health_v1
		player_v1["max_health"] = health_v1
		player_v1["xp"] = 0.0
		player_v1["pos"] = [float(player_v1.get("x", 0.0)), 0.4, float(player_v1.get("y", 8.0))]
		data["player"] = player_v1
	return data


func delete_slot(slot: int) -> void:
	if slot < 0 or slot >= SLOT_COUNT:
		return
	if FileAccess.file_exists(_slot_path(slot)):
		DirAccess.remove_absolute(_slot_path(slot))


func slot_info(slot: int) -> Dictionary:
	var data := load_slot(slot)
	if data.is_empty():
		return {"exists": false}
	var meta: Dictionary = data.get("meta", {})
	var seconds := float(meta.get("playtime_seconds", 0.0))
	var minutes := int(seconds) / 60
	var hours := minutes / 60
	return {
		"exists": true,
		"character": str(meta.get("character", "?")),
		"location": str(meta.get("location", "?")),
		"progress": str(meta.get("progress", "")),
		"playtime": "%02d:%02d" % [hours, minutes % 60],
		"saved_at": str(data.get("saved_at", "?")),
	}


func has_any_save() -> bool:
	for slot in SLOT_COUNT:
		if FileAccess.file_exists(_slot_path(slot)):
			return true
	return false


func most_recent_slot() -> int:
	var best := -1
	var best_time := ""
	for slot in SLOT_COUNT:
		var info := slot_info(slot)
		if info.get("exists", false) and (best == -1 or str(info["saved_at"]) > best_time):
			best = slot
			best_time = str(info["saved_at"])
	return best
