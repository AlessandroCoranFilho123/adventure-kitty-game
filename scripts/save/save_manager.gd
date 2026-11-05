extends Node

## Persistência local do protótipo (TECHNICAL_DESIGN.md 13 — versão mínima).
## Slots em user://saves/slot_N.json, com validação e versionamento.
## Autoload registrado em project.godot (primeiro autoload do projeto — ver
## ADR-009 para a justificativa da exceção).

const SAVE_VERSION: int = 1
const SLOT_COUNT: int = 3
const SAVE_DIR: String = "user://saves"

## Dados de um carregamento pendente (menu → cena de mundo).
var pending_load: Dictionary = {}


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)


func _slot_path(slot: int) -> String:
	return "%s/slot_%d.json" % [SAVE_DIR, slot]


func save_slot(slot: int, data: Dictionary) -> bool:
	if slot < 0 or slot >= SLOT_COUNT:
		return false
	var payload := {
		"save_version": SAVE_VERSION,
		"saved_at": Time.get_datetime_string_from_system(false, true),
		"location": str(data.get("location", "Desconhecido")),
		"player": data.get("player", {}),
	}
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
	if int(data.get("save_version", -1)) != SAVE_VERSION:
		push_warning("SaveManager: slot %d com versão incompatível" % slot)
		return {}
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
	return {
		"exists": true,
		"saved_at": str(data.get("saved_at", "?")),
		"location": str(data.get("location", "?")),
	}
