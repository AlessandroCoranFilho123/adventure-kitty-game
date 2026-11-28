extends RefCounted

## Testes do registro de objetivos/mapas (G59 — Fase 1C do sistema de mapas).
## Suíte estática do harness nativo (ADR-007); sem autoloads, sem I/O real.

const KingdomObjectivesScript := preload(
		"res://scripts/core/kingdom_objectives.gd")


static func run() -> Array[String]:
	var failures: Array[String] = []
	_test_definitions(failures)
	_test_mark_completed_idempotent(failures)
	_test_exploration(failures)
	_test_maps_owned(failures)
	_test_save_roundtrip(failures)
	_test_reward_mapping(failures)
	_test_pending_boss_seam(failures)
	return failures


static func _check(failures: Array[String], test_name: String,
		condition: bool) -> void:
	if not condition:
		failures.append("test_kingdom_objectives: %s" % test_name)


static func _new() -> KingdomObjectives:
	var reg: KingdomObjectives = KingdomObjectivesScript.new()
	return reg


static func _test_definitions(failures: Array[String]) -> void:
	var reg := _new()
	var objectives: Array = reg.objectives_for("kirigakure")
	# G38: 7 baús; Q18: 2 minibosses; Ignis pendente (1B-d) já no registro.
	_check(failures, "Kirigakure tem 10 objetivos (7 baús + 2 minibosses + boss)",
			objectives.size() == 10)
	var chests := 0
	var minibosses := 0
	var bosses := 0
	for objective: Dictionary in objectives:
		match objective["kind"]:
			"chest": chests += 1
			"miniboss": minibosses += 1
			"boss": bosses += 1
	_check(failures, "7 baús registrados", chests == 7)
	_check(failures, "2 minibosses registrados", minibosses == 2)
	_check(failures, "1 chefe registrado (Ignis, pendente)", bosses == 1)
	_check(failures, "reino desconhecido → lista vazia (guarda)",
			reg.objectives_for("reino_inexistente").is_empty())


static func _test_mark_completed_idempotent(failures: Array[String]) -> void:
	var reg := _new()
	var signal_count := [0]
	reg.objective_completed.connect(
			func(_id: String) -> void: signal_count[0] += 1)
	reg.mark_completed("chest_kirigakure_01")
	reg.mark_completed("chest_kirigakure_01")   # duplicado — não re-emite
	reg.mark_completed("id_inexistente")        # desconhecido — ignora
	_check(failures, "marcação idempotente (1 sinal apenas)",
			signal_count[0] == 1)
	_check(failures, "objetivo concluído consultável",
			reg.is_completed("chest_kirigakure_01"))
	_check(failures, "id desconhecido não vira concluído",
			not reg.is_completed("id_inexistente"))


static func _test_exploration(failures: Array[String]) -> void:
	var reg := _new()
	_check(failures, "0% no início", reg.exploration_percent("kirigakure") == 0.0)
	reg.mark_completed("chest_kirigakure_01")
	reg.mark_completed("chest_kirigakure_02")
	reg.mark_completed("chest_kirigakure_03")
	# 3 de 10 = 30% (com o boss pendente no registro)
	_check(failures, "30% com 3 de 10 concluídos",
			absf(reg.exploration_percent("kirigakure") - 30.0) < 0.001)
	# Guarda de divisão por zero: reino sem objetivos.
	_check(failures, "reino sem objetivos → 0% (sem divisão por zero)",
			reg.exploration_percent("reino_vazio") == 0.0)
	# Clamp: marcar todos não pode passar de 100.
	for objective: Dictionary in reg.objectives_for("kirigakure"):
		reg.mark_completed(objective["id"])
	_check(failures, "clamp 0–100 (100% com tudo concluído)",
			reg.exploration_percent("kirigakure") == 100.0)


static func _test_maps_owned(failures: Array[String]) -> void:
	var reg := _new()
	# Decisão §1.3: Kirigakure liberado desde o início; demais bloqueados.
	_check(failures, "Kirigakure possui mapa por padrão", reg.has_map("kirigakure"))
	_check(failures, "outros reinos sem mapa",
			not reg.has_map("ourobor"))
	reg.grant_map("ourobor")
	reg.grant_map("ourobor")   # idempotente
	_check(failures, "concessão habilita o reino", reg.has_map("ourobor"))
	_check(failures, "owned_maps lista apenas os possuídos (ordenado)",
			reg.owned_maps() == ["kirigakure", "ourobor"])


static func _test_save_roundtrip(failures: Array[String]) -> void:
	var reg := _new()
	reg.mark_completed("chest_kirigakure_05")
	reg.grant_map("zuleida")
	var data := reg.to_save_data()
	var restored := _new()
	restored.from_save_data(data)
	_check(failures, "concluído sobrevive ao round-trip",
			restored.is_completed("chest_kirigakure_05"))
	_check(failures, "mapa concedido sobrevive ao round-trip",
			restored.has_map("zuleida"))
	_check(failures, "kirigakure segue possuído após load",
			restored.has_map("kirigakure"))
	# IDs desconhecidos no save (save de versão futura) são descartados.
	var hostile := _new()
	hostile.from_save_data({"completed": ["id_do_futuro", "chest_kirigakure_05"],
			"maps_owned": ["kirigakure"]})
	_check(failures, "id desconhecido do save é descartado",
			not hostile.is_completed("id_do_futuro")
					and hostile.is_completed("chest_kirigakure_05"))
	# Save sem mapas (corrompido parcial) → Kirigakure por padrão.
	var fallback := _new()
	fallback.from_save_data({"completed": []})
	_check(failures, "maps_owned ausente → Kirigakure por padrão",
			fallback.has_map("kirigakure"))


static func _test_reward_mapping(failures: Array[String]) -> void:
	# reward_ids do código do santuário mapeiam para os 2 baús de chave.
	var reg := _new()
	_check(failures, "key_kirigakure → chest_06",
			str(KingdomObjectives.REWARD_ID_TO_OBJECTIVE.get(
			"key_kirigakure", "")) == "chest_kirigakure_06")
	_check(failures, "key_kirigakure_special → chest_07",
			str(KingdomObjectives.REWARD_ID_TO_OBJECTIVE.get(
			"key_kirigakure_special", "")) == "chest_kirigakure_07")
	_check(failures, "mapping cobre só os 2 baús de chave",
			KingdomObjectives.REWARD_ID_TO_OBJECTIVE.size() == 2)
	_check(failures, "registry instância usa o mesmo mapa",
			str(KingdomObjectives.REWARD_ID_TO_OBJECTIVE.get(
			"key_kirigakure", "")) == "chest_kirigakure_06")
	_check(failures, "posição injetada consultável",
			reg.objective_position("chest_kirigakure_01") == Vector3.ZERO)
	reg.set_objective_position("chest_kirigakure_01", Vector3(1, 2, 3))
	_check(failures, "posição injetada retorna o vetor real",
			reg.objective_position("chest_kirigakure_01") == Vector3(1, 2, 3))


static func _test_pending_boss_seam(failures: Array[String]) -> void:
	var reg := _new()
	var before := reg.objectives_for("kirigakure").size()
	reg.exclude_pending_boss()
	_check(failures, "excluir boss pendente reduz o registro em 1",
			reg.objectives_for("kirigakure").size() == before - 1)
	# % muda de denominador sem quebrar (3 concluídos de 9 = 33,33%).
	reg.mark_completed("chest_kirigakure_01")
	reg.mark_completed("chest_kirigakure_02")
	reg.mark_completed("chest_kirigakure_03")
	_check(failures, "exploração recalcula com o denominador novo",
			absf(reg.exploration_percent("kirigakure")
			- 100.0 * 3.0 / 9.0) < 0.001)
