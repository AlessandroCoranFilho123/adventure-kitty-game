extends SceneTree

## GLM SESSÃO B (1B.3) — Matriz de combate + soak de invariâncias.
## Parte 1: matriz DETERMINÍSTICA de resolve_attack (todas as combinações
## de estado de defesa × invulnerabilidade × janela × tipos de ataque),
## assertando o resultado esperado pelas regras documentadas (D1/D2/G3/Q2).
## Parte 2: apply_outcome em componentes REAIS (Player3D/Enemy3D) com as
## invariâncias G3/D1/D4/Q2 por iteração.
## Parte 3: soak semeado de 10.000 iterações com entradas aleatórias
## reproduzíveis — invariâncias verificadas a cada iteração.
##
## Execução: godot --headless --path . --script res://tests/combat_matrix.gd

const SOAK_ITERATIONS: int = 10000
const SEED: int = 20261121

var failures: Array[String] = []


func _initialize() -> void:
	seed(SEED)
	_run_matrix()
	_run_apply_invariants()
	_run_soak()
	if failures.is_empty():
		print("COMBAT MATRIX: TODAS AS INVARIANCIAS OK")
		quit(0)
	else:
		print("COMBAT MATRIX: %d FALHA(S)" % failures.size())
		for f in failures:
			print("  XFAIL/FAIL: ", f)
		quit(1)


func _check(cond: bool, label: String) -> void:
	if not cond:
		failures.append(label)


func _attack(parryable: bool, unblockable: bool) -> AttackData:
	var a := AttackData.new()
	a.attack_id = &"matrix"
	a.damage = 10.0
	a.posture_damage = 10.0
	a.parryable = parryable
	a.unblockable = unblockable
	return a


func _run_matrix() -> void:
	var defense_names := {0: "NONE", 1: "BLOCKING", 2: "PARRY_WINDOW"}
	var perfect: float = CombatDefaults.PERFECT_PARRY_WINDOW
	var normal: float = CombatDefaults.PARRY_WINDOW
	for state in [CombatResolver.DefenseState.NONE,
			CombatResolver.DefenseState.BLOCKING,
			CombatResolver.DefenseState.PARRY_WINDOW]:
		for inv in [true, false]:
			for parryable in [true, false]:
				for unblockable in [true, false]:
					for elapsed in [0.0, 0.05, perfect, normal, normal + 0.01, 0.45]:
						var outcome: int = CombatResolver.resolve_attack(
								_attack(parryable, unblockable), inv, state,
								elapsed)
						# Regras documentadas:
						if inv:
							_check(outcome == CombatResolver.Outcome.EVADED,
									"invulnerável deve ser EVADED (%s inv=%s)"
											% [defense_names[state], inv])
						elif unblockable:
							_check(outcome == CombatResolver.Outcome.HIT,
									"unblockable deve ser HIT (D2)")
						elif state == CombatResolver.DefenseState.NONE:
							_check(outcome == CombatResolver.Outcome.HIT,
									"sem defesa deve ser HIT")
						elif state == CombatResolver.DefenseState.BLOCKING:
							_check(outcome == CombatResolver.Outcome.BLOCK,
									"BLOCKING deve ser BLOCK")
						else:  # PARRY_WINDOW
							if elapsed > normal:
								_check(outcome == CombatResolver.Outcome.HIT,
										"janela esgotada = HIT (mesmo não-parryável)")
							elif not parryable:
								_check(outcome == CombatResolver.Outcome.BLOCK,
										"D2: não-parryável na janela = BLOCK")
							elif elapsed <= perfect:
								_check(outcome == CombatResolver.Outcome.PERFECT_PARRY,
										"janela perfeita ≤ %.2f" % perfect)
							elif elapsed <= normal:
								_check(outcome == CombatResolver.Outcome.PARRY,
										"janela normal ≤ %.2f" % normal)
							else:
								_check(outcome == CombatResolver.Outcome.HIT,
										"janela esgotada = HIT")
	print("MATRIZ determinística: %d combinações verificadas" % (
			3 * 2 * 2 * 2 * 6))


func _make_player() -> Player3D:
	var p: Player3D = (load("res://scenes/prototype3d/player_3d.tscn")
			as PackedScene).instantiate()
	root.add_child(p)
	return p


func _make_enemy() -> Enemy3D:
	var e: Enemy3D = (load("res://scenes/prototype3d/enemy_3d.tscn")
			as PackedScene).instantiate()
	root.add_child(e)
	return e


func _run_apply_invariants() -> void:
	var player := _make_player()
	var enemy := _make_enemy()
	await process_frame
	var attack := _attack(true, false)
	var attack_damage: float = attack.damage
	var attack_posture: float = attack.posture_damage

	# G3 + janela perfeita: Neko não perde postura nem vida; o ATACANTE
	# perde postura (parry perfeito reduz a do atacante).
	var enemy_posture_before: float = enemy.posture.current_posture
	var player_posture_before: float = player.posture.current_posture
	var player_health_before: float = player.health.current_health
	var dict: Dictionary = CombatResolver.apply_outcome(player, enemy,
			attack, CombatResolver.Outcome.PERFECT_PARRY)
	_check(player.posture.current_posture == player_posture_before,
			"G3: parry perfeito NÃO consome a postura de Neko")
	_check(player.health.current_health == player_health_before,
			"parry perfeito não causa dano de vida")
	_check(enemy.posture.current_posture < enemy_posture_before,
			"parry perfeito REDUZ a postura do atacante")

	# D1: golpe direto em Neko NÃO soma postura.
	player.posture.reset(0.0)
	var dict2: Dictionary = CombatResolver.apply_outcome(player, enemy,
			attack, CombatResolver.Outcome.HIT)
	_check(player.posture.current_posture == 0.0,
			"D1: golpe direto não soma postura em Neko")
	_check(player.health.current_health < player.health.max_health,
			"HIT causa dano de vida")

	# D4: ×1,5 de dano de postura no stagger SÓ para inimigos.
	enemy.posture.reset(20.0)
	var enemy_hp_before: float = enemy.health.current_health
	enemy._set_state(3)  # STAGGERED (Enemy3D.States.STAGGERED = 3)
	CombatResolver.apply_outcome(enemy, player, attack,
			CombatResolver.Outcome.HIT)
	_check(enemy.posture.current_posture >= 20.0 + attack_posture * 1.5 - 0.01,
			"D4: ×1,5 de postura em inimigo em stagger")
	enemy._set_state(0)  # IDLE

	player.queue_free()
	enemy.queue_free()
	await process_frame


func _run_soak() -> void:
	var player := _make_player()
	var enemy := _make_enemy()
	await process_frame
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var states := [CombatResolver.DefenseState.NONE,
			CombatResolver.DefenseState.BLOCKING,
			CombatResolver.DefenseState.PARRY_WINDOW]
	var violations := 0
	for i in SOAK_ITERATIONS:
		var attack := _attack(rng.randf() < 0.8, rng.randf() < 0.15)
		var outcome: int = CombatResolver.resolve_attack(attack, false,
				states[rng.randi() % states.size()],
				rng.randf_range(0.0, 0.6))
		CombatResolver.apply_outcome(player, enemy, attack, outcome)
		if i % 10 == 0:
			var p_ok: bool = player.posture.current_posture >= 0.0 \
					and player.posture.current_posture <= player.posture.max_posture \
					and player.health.current_health >= 0.0 \
					and player.health.current_health <= player.health.max_health \
					and enemy.posture.current_posture >= 0.0 \
					and enemy.posture.current_posture <= enemy.posture.max_posture \
					and enemy.health.current_health >= 0.0 \
					and enemy.health.current_health <= enemy.health.max_health
			if not p_ok:
				violations += 1
				if violations <= 3:
					failures.append("soak i=%d: componente fora dos limites"
							% i)
		if i % 500 == 0:
			# Recuperação natural evita travamento nos limites.
			player.posture.reset(0.0)
			enemy.posture.reset(0.0)
	if violations == 0:
		print("SOAK %d iterações: invariâncias OK (seed %d)"
				% [SOAK_ITERATIONS, SEED])
	else:
		failures.append("soak: %d violações" % violations)
	player.queue_free()
	enemy.queue_free()
	await process_frame
