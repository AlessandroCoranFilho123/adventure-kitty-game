extends Node

## Persistência local (TECHNICAL_DESIGN.md 13 — versão 2).
## Slots em user://saves/slot_N.json, validação e versionamento.
## Autoload registrado em project.godot (primeiro autoload — ADR-009).

const SAVE_VERSION: int = 6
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

## Spec 10/11/2026 (3.1): o mundo que carregar primeiro toca o áudio de
## início (save aberto ou novo jogo) — nunca o menu/executável.
var pending_start_audio: bool = false

## Fase de abertura da campanha (criador, 15/11/2026): a casa de Sabu encerra
## com o jogador saindo pela porta para Kirigakure — mundo ampliado, SEM
## monstros e SEM espada até o baú da mata. Definida pela casa e consumida
## pela arena no primeiro load (padrão pending_start_audio).
var pending_intro_phase: bool = false

## Tempo de jogo da sessão atual, em segundos (contabilizado sempre que
## o jogo roda; consolidado no slot ao salvar).
var _session_seconds: float = 0.0
## Tempo já gravado no slot carregado (base para o acúmulo).
var _slot_base_seconds: float = 0.0


func _ready() -> void:
	# Sobrescrita por linha de comando (spec 6.7): godot … ++ --save-dir=user://outro
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--save-dir="):
			save_dir = arg.get_slice("=", 1)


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
		"world": data.get("world", {}),
	}
	_sanitize_finite(payload)
	DirAccess.make_dir_recursive_absolute(save_dir)
	# Escrita atômica (AK-030): grava em .tmp, valida relendo e só então
	# promove sobre o slot anterior (cópia de segurança em .bak).
	var final_path := _slot_path(slot)
	var tmp_path := final_path + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: falha ao abrir slot temporário %d (erro %d)"
				% [slot, FileAccess.get_open_error()])
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	var write_error := file.get_error()
	file.close()
	if write_error != OK or not _readable_slot_file(tmp_path):
		push_error("SaveManager: escrita do slot %d falhou na validação" % slot)
		DirAccess.remove_absolute(tmp_path)
		return false
	if FileAccess.file_exists(final_path):
		DirAccess.copy_absolute(final_path, final_path + ".bak")
	var err := DirAccess.rename_absolute(tmp_path, final_path)
	if err != OK:
		push_error("SaveManager: falha ao promover o slot %d (erro %d)" % [slot, err])
		return false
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
		_quarantine_corrupt(slot)
		return {}
	var data: Dictionary = parsed
	var version := int(data.get("save_version", -1))
	if version > SAVE_VERSION:
		push_warning("SaveManager: slot %d de versão mais nova (%d)" % [slot, version])
		return {}
	# AK-138: tipos inválidos no nível principal tratam o slot como corrompido.
	if typeof(data.get("meta", {})) != TYPE_DICTIONARY \
			or typeof(data.get("player", {})) != TYPE_DICTIONARY:
		_quarantine_corrupt(slot)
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
	# v2 → v3 (G36 — criador 16/11/2026): espada equipada e estado do
	# mundo (mapa desbloqueado, pontos de descanso na rede de fast travel).
	# Saves da era v2 sempre tinham a espada equipada e nada desbloqueado.
	# v4 → v5 (FASE 3 — 21/11/2026): cargas da cura, nível/pontos de
	# habilidade e ponto de respawn da morte — defaults coerentes com a
	# Fase 3 (cargas cheias, nível 1, sem ponto de descanso marcado).
	if version >= 4 and version < SAVE_VERSION:
		var player_v5: Dictionary = data.get("player", {})
		player_v5["cure_charges"] = 4
		player_v5["level"] = 1
		player_v5["skill_points"] = 0
		data["player"] = player_v5
	# v5 → v6 (G59 — sistema de mapas, criador 28/11/2026): registro de
	# objetivos de exploração (nada concluído em saves antigos — estados
	# nascem com os nós) e mapas possuídos (apenas Kirigakure, decisão
	# §1.3: reinos sem mapa comprado ficam sob névoa).
	if version >= 5 and version < SAVE_VERSION:
		var world_v6: Dictionary = data.get("world", {})
		if not world_v6.has("objectives"):
			world_v6["objectives"] = {"completed": [], "maps_owned": ["kirigakure"]}
		data["world"] = world_v6
	# v2 → v3 (G36): defaults da era v2 — SÓ para saves da v2 (o bug de
	# rodar para toda versão >= 2 recolocava map_unlocked/rest_points
	# falsos sobre saves reais v4/v5 — exposto pelo teste de migração do
	# G59 e corrigido em 28/11/2026).
	if version >= 2 and version < 3:
		var player_v3: Dictionary = data.get("player", {})
		if not player_v3.has("has_sword"):
			player_v3["has_sword"] = true
			data["player"] = player_v3
		var world_v3: Dictionary = data.get("world", {})
		world_v3["map_unlocked"] = false
		world_v3["rest_points"] = []
		data["world"] = world_v3
	return data


## Copia o arquivo ilegível para .corrupt (AK-033) — o original permanece
## até uma sobrescrita confirmada, e o .corrupt preserva o estado danificado.
func _quarantine_corrupt(slot: int) -> void:
	DirAccess.copy_absolute(_slot_path(slot), _slot_path(slot) + ".corrupt")
	push_warning("SaveManager: slot %d corrompido — cópia preservada em .corrupt" % slot)


## AK-137: um único valor não finito não pode inutilizar o slot inteiro.
func _sanitize_finite(node: Variant) -> void:
	if node is Dictionary:
		for key: Variant in node:
			node[key] = _sanitize_value(node[key])
	elif node is Array:
		for i in node.size():
			node[i] = _sanitize_value(node[i])


func _sanitize_value(value: Variant) -> Variant:
	if typeof(value) == TYPE_FLOAT and not is_finite(value):
		return 0.0
	if value is Dictionary or value is Array:
		_sanitize_finite(value)
	return value


func _readable_slot_file(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	return typeof(parsed) == TYPE_DICTIONARY and parsed.has("save_version")


func delete_slot(slot: int) -> void:
	if slot < 0 or slot >= SLOT_COUNT:
		return
	if FileAccess.file_exists(_slot_path(slot)):
		DirAccess.remove_absolute(_slot_path(slot))


func slot_info(slot: int) -> Dictionary:
	if not FileAccess.file_exists(_slot_path(slot)):
		return {"exists": false}
	var file := FileAccess.open(_slot_path(slot), FileAccess.READ)
	if file == null:
		return {"exists": true, "corrupted": true}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"exists": true, "corrupted": true}
	var data: Dictionary = parsed
	if int(data.get("save_version", -1)) > SAVE_VERSION:
		return {"exists": true, "corrupted": false, "character": "?",
			"location": "Versão mais nova", "progress": "", "playtime": "--:--",
			"saved_at": str(data.get("saved_at", "?"))}
	var meta: Dictionary = data.get("meta", {})
	if typeof(meta) != TYPE_DICTIONARY:
		return {"exists": true, "corrupted": true}
	var seconds := maxf(float(meta.get("playtime_seconds", 0.0)), 0.0)
	var minutes := floori(seconds / 60.0)
	var hours := minutes / 60
	return {
		"exists": true,
		"corrupted": false,
		"character": str(meta.get("character", "?")),
		"location": str(meta.get("location", "?")),
		"progress": str(meta.get("progress", "")),
		"playtime": "%02d:%02d" % [hours, minutes % 60],
		"saved_at": str(data.get("saved_at", "?")),
	}


func has_any_save() -> bool:
	for slot in SLOT_COUNT:
		var info := slot_info(slot)
		if info.get("exists", false) and not info.get("corrupted", false):
			return true
	return false


func most_recent_slot() -> int:
	var best := -1
	var best_time := ""
	for slot in SLOT_COUNT:
		var info := slot_info(slot)
		if info.get("exists", false) and not info.get("corrupted", false) \
				and (best == -1 or str(info["saved_at"]) > best_time):
			best = slot
			best_time = str(info["saved_at"])
	return best
