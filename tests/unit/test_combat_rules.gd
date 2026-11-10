extends RefCounted

## Testes das regras de resolução de combate (TEST_PLAN.md 3.2).
## Cobre o invariante do projeto (SKILL.md 3.2) via CombatResolver.

const CombatResolverScript := preload("res://scripts/core/combat_resolver.gd")


class MockDefender extends Node:
	var health: HealthComponent
	var posture: PostureComponent
	var defense_state: int = CombatResolverScript.DefenseState.NONE
	var invulnerable: bool = false
	var parry_elapsed: float = 0.0
	var hits_taken: int = 0

	func _init() -> void:
		health = HealthComponent.new()
		posture = PostureComponent.new()
		add_child(health)
		add_child(posture)
		health.max_health = 100.0
		health.current_health = 100.0
		posture.max_posture = 100.0
		posture.current_posture = 0.0

	func is_invulnerable() -> bool:
		return invulnerable

	func get_defense_state() -> int:
		return defense_state

	func get_parry_window_elapsed() -> float:
		return parry_elapsed

	func on_hit_taken(_attack: AttackData, _attacker: Node) -> void:
		hits_taken += 1


static func run() -> Array[String]:
	var failures: Array[String] = []
	_test_perfect_parry_window(failures)
	_test_normal_parry_window(failures)
	_test_block_and_evade(failures)
	_test_unblockable_and_unparryable(failures)
	_test_perfect_parry_application(failures)
	_test_parry_block_hit_application(failures)
	return failures


static func _check(failures: Array[String], test_name: String, condition: bool) -> void:
	if not condition:
		failures.append("test_combat_rules: %s" % test_name)


static func _make_attack(damage: float, posture_damage: float) -> AttackData:
	var attack := AttackData.new()
	attack.damage = damage
	attack.posture_damage = posture_damage
	return attack


static func _make_defender() -> MockDefender:
	return MockDefender.new()


static func _test_perfect_parry_window(failures: Array[String]) -> void:
	var attack := _make_attack(10.0, 10.0)
	var r1 := CombatResolverScript.resolve_attack(attack, false, CombatResolverScript.DefenseState.PARRY_WINDOW, 0.0)
	_check(failures, "início da janela = parry perfeito", r1 == CombatResolverScript.Outcome.PERFECT_PARRY)
	var r2 := CombatResolverScript.resolve_attack(attack, false, CombatResolverScript.DefenseState.PARRY_WINDOW, CombatDefaults.PERFECT_PARRY_WINDOW)
	_check(failures, "limite exato da janela perfeita = parry perfeito", r2 == CombatResolverScript.Outcome.PERFECT_PARRY)
	var r3 := CombatResolverScript.resolve_attack(attack, false, CombatResolverScript.DefenseState.PARRY_WINDOW, CombatDefaults.PERFECT_PARRY_WINDOW + 0.01)
	_check(failures, "após a janela perfeita = parry normal", r3 == CombatResolverScript.Outcome.PARRY)
	var r4 := CombatResolverScript.resolve_attack(attack, false, CombatResolverScript.DefenseState.PARRY_WINDOW, CombatDefaults.PARRY_WINDOW + 0.01)
	_check(failures, "após a janela total não é mais parry", r4 != CombatResolverScript.Outcome.PARRY)


static func _test_normal_parry_window(failures: Array[String]) -> void:
	var attack := _make_attack(10.0, 10.0)
	var outcome := CombatResolverScript.resolve_attack(attack, false, CombatResolverScript.DefenseState.PARRY_WINDOW, 0.2)
	_check(failures, "janela normal (0,2 s) = parry", outcome == CombatResolverScript.Outcome.PARRY)


static func _test_block_and_evade(failures: Array[String]) -> void:
	var attack := _make_attack(10.0, 10.0)
	var r_block := CombatResolverScript.resolve_attack(attack, false, CombatResolverScript.DefenseState.BLOCKING, 0.0)
	_check(failures, "bloqueio = BLOCK", r_block == CombatResolverScript.Outcome.BLOCK)
	var r_evade := CombatResolverScript.resolve_attack(attack, true, CombatResolverScript.DefenseState.NONE, 0.0)
	_check(failures, "i-frames = EVADED", r_evade == CombatResolverScript.Outcome.EVADED)


static func _test_unblockable_and_unparryable(failures: Array[String]) -> void:
	var unblockable := _make_attack(10.0, 10.0)
	unblockable.unblockable = true
	var r1 := CombatResolverScript.resolve_attack(unblockable, false, CombatResolverScript.DefenseState.BLOCKING, 0.0)
	_check(failures, "ataque não bloqueável atravessa bloqueio", r1 == CombatResolverScript.Outcome.HIT)
	var r2 := CombatResolverScript.resolve_attack(unblockable, false, CombatResolverScript.DefenseState.PARRY_WINDOW, 0.0)
	_check(failures, "ataque não bloqueável atravessa parry", r2 == CombatResolverScript.Outcome.HIT)
	var unparryable := _make_attack(10.0, 10.0)
	unparryable.parryable = false
	var r3 := CombatResolverScript.resolve_attack(unparryable, false, CombatResolverScript.DefenseState.PARRY_WINDOW, 0.0)
	_check(failures, "ataque não parryável, mas bloqueável, vira BLOCK na janela (D2)",
			r3 == CombatResolverScript.Outcome.BLOCK)


static func _test_perfect_parry_application(failures: Array[String]) -> void:
	var attack := _make_attack(12.0, 15.0)
	var defender := _make_defender()
	var attacker := _make_defender()
	var outcome := CombatResolverScript.resolve_attack(attack, defender.invulnerable, CombatResolverScript.DefenseState.PARRY_WINDOW, 0.0)
	var result := CombatResolverScript.apply_outcome(defender, attacker, attack, outcome)
	_check(failures, "parry perfeito: resultado correto", int(result["outcome"]) == CombatResolverScript.Outcome.PERFECT_PARRY)
	_check(failures, "parry perfeito: sem dano de vida", is_equal_approx(defender.health.current_health, 100.0))
	_check(failures, "parry perfeito: postura do defensor intacta (regra G3)", is_equal_approx(defender.posture.current_posture, 0.0))
	_check(failures, "parry perfeito: reduz postura do atacante", is_equal_approx(attacker.posture.current_posture, CombatDefaults.PERFECT_PARRY_ENEMY_POSTURE_DAMAGE))
	_check(failures, "parry perfeito: registra dano de postura no resultado", is_equal_approx(float(result["posture_damage_dealt"]), CombatDefaults.PERFECT_PARRY_ENEMY_POSTURE_DAMAGE))
	defender.free()
	attacker.free()


static func _test_parry_block_hit_application(failures: Array[String]) -> void:
	var attack := _make_attack(12.0, 15.0)

	var parrier := _make_defender()
	var attacker := _make_defender()
	CombatResolverScript.apply_outcome(parrier, attacker, attack, CombatResolverScript.Outcome.PARRY)
	_check(failures, "parry: sem dano de vida", is_equal_approx(parrier.health.current_health, 100.0))
	_check(failures, "parry: pequeno custo de postura (pressão acumulada)", is_equal_approx(parrier.posture.current_posture, CombatDefaults.PARRY_POSTURE_COST))
	_check(failures, "parry: atacante intacto", is_equal_approx(attacker.posture.current_posture, 0.0))
	parrier.free()
	attacker.free()

	var blocker := _make_defender()
	CombatResolverScript.apply_outcome(blocker, null, attack, CombatResolverScript.Outcome.BLOCK)
	_check(failures, "bloqueio: sem dano de vida", is_equal_approx(blocker.health.current_health, 100.0))
	_check(failures, "bloqueio: custo fixo de postura (O5)", is_equal_approx(blocker.posture.current_posture, CombatDefaults.BLOCK_POSTURE_COST))
	blocker.free()

	var victim := _make_defender()
	var hit_result := CombatResolverScript.apply_outcome(victim, null, attack, CombatResolverScript.Outcome.HIT)
	_check(failures, "hit: dano de vida aplicado", is_equal_approx(victim.health.current_health, 100.0 - attack.damage))
	_check(failures, "hit: on_hit_taken chamado uma vez", victim.hits_taken == 1)
	_check(failures, "hit: aplica posture_damage ao defensor (AK-001)",
			is_equal_approx(victim.posture.current_posture, attack.posture_damage))
	_check(failures, "hit: registra dano de postura no resultado (AK-001)",
			is_equal_approx(float(hit_result["posture_damage_dealt"]), attack.posture_damage))
	victim.free()

	# D1: golpes diretos recebidos por Neko não geram postura — o ataque
	# inimigo carrega posture_damage = 0 e o resolver aplica o que o ataque
	# traz; Neko recebe 0 por construção do ataque inimigo.
	var d1_attack := _make_attack(8.0, 0.0)
	var neko := _make_defender()
	CombatResolverScript.apply_outcome(neko, null, d1_attack, CombatResolverScript.Outcome.HIT)
	_check(failures, "D1: golpe direto sem posture_damage não gera postura",
			is_equal_approx(neko.posture.current_posture, 0.0))
	neko.free()

	var dodger := _make_defender()
	CombatResolverScript.apply_outcome(dodger, null, attack, CombatResolverScript.Outcome.EVADED)
	_check(failures, "esquiva: sem dano de vida", is_equal_approx(dodger.health.current_health, 100.0))
	_check(failures, "esquiva: sem dano de postura", is_equal_approx(dodger.posture.current_posture, 0.0))
	dodger.free()
